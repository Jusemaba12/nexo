import 'package:nexo/features/loans/domain/entities/loan.dart';
import 'package:nexo/features/loans/domain/entities/loan_draft.dart';
import 'package:nexo/features/loans/domain/failures/loan_failures.dart';
import 'package:nexo/features/loans/domain/repositories/loans_repository.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/features/transactions/infrastructure/repositories/in_memory_finance_repository.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';

/// Préstamos en memoria, para el modo local y los tests. Sigue las reglas
/// de `20261117100000_loans` (la referencia, probada en
/// `supabase/tests/loans_test.sql`) y mueve el saldo con los movimientos
/// del repositorio de finanzas en memoria.
class InMemoryLoansRepository implements LoansRepository {
  InMemoryLoansRepository({required this._finance, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final InMemoryFinanceRepository _finance;
  final DateTime Function() _clock;
  final List<_Loan> _loans = <_Loan>[];
  final Map<String, String> _keys = <String, String>{};
  int _ids = 0;

  static const Ok<void> _ok = Ok<void>(null);

  DateTime get _today {
    final DateTime now = _clock();
    return DateTime(now.year, now.month, now.day);
  }

  String _id(String prefix) => '$prefix-${++_ids}';

  _Loan? _loan(String id) => _loans.where((_Loan l) => l.id == id).firstOrNull;

  @override
  Future<Result<LoansOverview>> overview() async {
    final DateTime today = _today;
    final List<Loan> loans = <Loan>[
      for (final _Loan l in _loans) l.toLoan(today: today),
    ]..sort((Loan a, Loan b) => _rank(a.status).compareTo(_rank(b.status)));
    Money sum(Iterable<Money> values) => values.fold(
      const Money.zero(currency: Currency.cop),
      (Money total, Money m) => total + m,
    );
    final List<Loan> notCancelled = <Loan>[
      for (final Loan l in loans)
        if (l.status != LoanStatus.cancelled) l,
    ];
    final List<Loan> overdue = <Loan>[
      for (final Loan l in loans)
        if (l.status == LoanStatus.overdue) l,
    ];
    return Ok<LoansOverview>(
      LoansOverview(
        today: today,
        summary: LoansSummary(
          lent: sum(notCancelled.map((Loan l) => l.principal)),
          recovered: sum(notCancelled.map((Loan l) => l.recovered)),
          pending: sum(<Money>[
            for (final Loan l in loans)
              if (l.status.isOpen) l.pending,
          ]),
          overdue: sum(overdue.map((Loan l) => l.pending)),
          activeCount: loans.where((Loan l) => l.status.isOpen).length,
          overdueCount: overdue.length,
        ),
        loans: loans,
      ),
    );
  }

  static int _rank(LoanStatus s) => switch (s) {
    LoanStatus.overdue => 0,
    LoanStatus.partial || LoanStatus.active => 1,
    LoanStatus.repaid => 2,
    LoanStatus.cancelled => 3,
  };

  /// Toma un movimiento existente como lo hace `take_loan_source_transaction`.
  Result<Transaction> _take({
    required String transactionId,
    required TransactionType type,
    required String accountId,
    required Money amount,
  }) {
    final Transaction? tx = _finance.transactionById(transactionId);
    if (tx == null) return const Err<Transaction>(TransactionNotFoundFailure());
    if (tx.status != TransactionStatus.posted ||
        tx.type != type ||
        tx.accountId != accountId ||
        tx.amount != amount) {
      return const Err<Transaction>(NotConvertibleFailure());
    }
    _finance.markReversed(transactionId);
    return Ok<Transaction>(tx);
  }

  @override
  Future<Result<String>> create({
    required LoanDraft draft,
    required String idempotencyKey,
  }) async {
    if (_keys[idempotencyKey] case final String existing?) {
      return Ok<String>(existing);
    }
    if (!_finance.hasAccount(draft.sourceAccountId)) {
      return const Err<String>(AccountNotFoundFailure());
    }
    DateTime lentOn = draft.lentOn;
    String description = draft.description.trim();
    if (draft.fromTransactionId case final String txId?) {
      switch (_take(
        transactionId: txId,
        type: TransactionType.expense,
        accountId: draft.sourceAccountId,
        amount: draft.amount,
      )) {
        case Ok<Transaction>(:final Transaction value):
          lentOn = value.occurredOn;
          if (description.isEmpty) description = value.description;
        case Err<Transaction>(:final Failure failure):
          return Err<String>(failure);
      }
    }
    if (lentOn.isAfter(_today)) return const Err<String>(InvalidDateFailure());
    if (draft.dueOn != null && draft.dueOn!.isBefore(lentOn)) {
      return const Err<String>(InvalidDueDateFailure());
    }
    final String txId = _finance.addLoanMovement(
      accountId: draft.sourceAccountId,
      amount: draft.amount,
      incoming: false,
      occurredOn: lentOn,
      description: description.isEmpty
          ? 'Préstamo a ${draft.borrower.trim()}'
          : description,
    );
    final _Loan loan = _Loan(
      id: _id('loan'),
      borrower: draft.borrower.trim(),
      principal: draft.amount,
      sourceAccountId: draft.sourceAccountId,
      sourceAccountName: _finance.accountName(draft.sourceAccountId),
      lentOn: lentOn,
      dueOn: draft.dueOn,
      description: description,
      notes: draft.notes.trim(),
      disbursementTransactionId: txId,
    );
    loan.events
      ..add(
        _Event(id: _id('ev'), kind: LoanEventKind.created, occurredOn: lentOn),
      )
      ..add(
        _Event(
          id: _id('ev'),
          kind: LoanEventKind.disbursed,
          occurredOn: lentOn,
          amount: draft.amount,
          accountId: draft.sourceAccountId,
          transactionId: txId,
        ),
      );
    _loans.add(loan);
    _keys[idempotencyKey] = loan.id;
    return Ok<String>(loan.id);
  }

  @override
  Future<Result<void>> recordRepayment({
    required RepaymentDraft draft,
    required String idempotencyKey,
  }) async {
    final _Loan? loan = _loan(draft.loanId);
    if (loan == null) return const Err<void>(LoanNotFoundFailure());
    if (_keys.containsKey('repay:$idempotencyKey')) return _ok;
    if (loan.status != _Stored.active) {
      return const Err<void>(LoanNotActiveFailure());
    }
    if (!draft.amount.isPositive) {
      return const Err<void>(InvalidAmountFailure());
    }
    if (draft.amount > loan.pending) {
      return const Err<void>(OverPendingFailure());
    }
    if (!_finance.hasAccount(draft.accountId)) {
      return const Err<void>(AccountNotFoundFailure());
    }
    if (draft.fromTransactionId == null &&
        draft.accountId != loan.sourceAccountId) {
      return const Err<void>(NotSourceAccountFailure());
    }
    DateTime receivedOn = draft.receivedOn;
    String description = draft.description.trim();
    if (draft.fromTransactionId case final String txId?) {
      switch (_take(
        transactionId: txId,
        type: TransactionType.income,
        accountId: draft.accountId,
        amount: draft.amount,
      )) {
        case Ok<Transaction>(:final Transaction value):
          receivedOn = value.occurredOn;
          if (description.isEmpty) description = value.description;
        case Err<Transaction>(:final Failure failure):
          return Err<void>(failure);
      }
    }
    if (receivedOn.isAfter(_today) || receivedOn.isBefore(loan.lentOn)) {
      return const Err<void>(InvalidDateFailure());
    }
    final String txId = _finance.addLoanMovement(
      accountId: draft.accountId,
      amount: draft.amount,
      incoming: true,
      occurredOn: receivedOn,
      description: description.isEmpty
          ? 'Abono de ${loan.borrower}'
          : description,
    );
    loan.events.add(
      _Event(
        id: _id('ev'),
        kind: LoanEventKind.repayment,
        occurredOn: receivedOn,
        amount: draft.amount,
        accountId: draft.accountId,
        transactionId: txId,
        description: description,
      ),
    );
    if (loan.pending.isZero) loan.status = _Stored.repaid;
    _keys['repay:$idempotencyKey'] = txId;
    return _ok;
  }

  @override
  Future<Result<void>> recordRepaymentsFromIncome({
    required String transactionId,
    required List<RepaymentShare> shares,
    required String idempotencyKey,
  }) async {
    if (_keys.containsKey('split:$idempotencyKey')) return _ok;
    final Transaction? income = _finance.transactionById(transactionId);
    if (income == null) return const Err<void>(TransactionNotFoundFailure());
    if (income.status != TransactionStatus.posted ||
        income.type != TransactionType.income) {
      return const Err<void>(NotConvertibleFailure());
    }
    if (shares.isEmpty ||
        shares.map((RepaymentShare s) => s.loanId).toSet().length !=
            shares.length) {
      return const Err<void>(NotConvertibleFailure());
    }
    Money total = const Money.zero(currency: Currency.cop);
    for (final RepaymentShare s in shares) {
      if (!s.amount.isPositive) return const Err<void>(InvalidAmountFailure());
      total = total + s.amount;
    }
    if (total != income.amount) {
      return const Err<void>(AmountMismatchFailure());
    }
    // Se valida todo antes de tocar nada (en el servidor lo hace la
    // transacción).
    for (final RepaymentShare s in shares) {
      final _Loan? loan = _loan(s.loanId);
      if (loan == null) return const Err<void>(LoanNotFoundFailure());
      if (loan.status != _Stored.active) {
        return const Err<void>(LoanNotActiveFailure());
      }
      if (s.amount > loan.pending) {
        return const Err<void>(OverPendingFailure());
      }
      if (income.occurredOn.isBefore(loan.lentOn)) {
        return const Err<void>(InvalidDateFailure());
      }
    }
    _finance.markReversed(transactionId);
    int n = 0;
    for (final RepaymentShare s in shares) {
      final _Loan loan = _loan(s.loanId)!;
      await recordRepayment(
        draft: RepaymentDraft(
          loanId: loan.id,
          amount: s.amount,
          accountId: loan.sourceAccountId,
          receivedOn: income.occurredOn,
          description: income.description,
        ),
        idempotencyKey: '$idempotencyKey:${++n}',
      );
    }
    _keys['split:$idempotencyKey'] = transactionId;
    return _ok;
  }

  @override
  Future<Result<void>> reverseRepayment({required String eventId}) async {
    for (final _Loan loan in _loans) {
      final _Event? event = loan.events
          .where((_Event e) => e.id == eventId)
          .firstOrNull;
      if (event == null) continue;
      if (event.kind != LoanEventKind.repayment || event.reversed) {
        return const Err<void>(NotReversibleFailure());
      }
      event.reversed = true;
      if (event.transactionId case final String txId?) {
        _finance.markReversed(txId);
      }
      if (loan.status == _Stored.repaid) loan.status = _Stored.active;
      loan.events.add(
        _Event(
          id: _id('ev'),
          kind: LoanEventKind.repaymentReversed,
          occurredOn: _today,
          amount: event.amount,
          accountId: event.accountId,
          transactionId: event.transactionId,
        ),
      );
      return _ok;
    }
    return const Err<void>(NotReversibleFailure());
  }

  @override
  Future<Result<void>> update({
    required String loanId,
    required String borrower,
    required DateTime? dueOn,
    required String description,
    required String notes,
    required String sourceAccountId,
  }) async {
    final _Loan? loan = _loan(loanId);
    if (loan == null) return const Err<void>(LoanNotFoundFailure());
    if (loan.status == _Stored.cancelled) {
      return const Err<void>(LoanNotActiveFailure());
    }
    if (dueOn != null && dueOn.isBefore(loan.lentOn)) {
      return const Err<void>(InvalidDueDateFailure());
    }
    if (sourceAccountId != loan.sourceAccountId) {
      if (!_finance.hasAccount(sourceAccountId)) {
        return const Err<void>(AccountNotFoundFailure());
      }
      _finance.moveLoanMovement(
        transactionId: loan.disbursementTransactionId,
        accountId: sourceAccountId,
      );
      loan
        ..sourceAccountId = sourceAccountId
        ..sourceAccountName = _finance.accountName(sourceAccountId);
      for (final _Event e in loan.events) {
        if (e.kind == LoanEventKind.disbursed) e.accountId = sourceAccountId;
      }
    }
    loan
      ..borrower = borrower.trim()
      ..dueOn = dueOn
      ..description = description.trim()
      ..notes = notes.trim()
      ..events.add(
        _Event(id: _id('ev'), kind: LoanEventKind.updated, occurredOn: _today),
      );
    return _ok;
  }

  @override
  Future<Result<void>> cancel({required String loanId}) async {
    final _Loan? loan = _loan(loanId);
    if (loan == null) return const Err<void>(LoanNotFoundFailure());
    if (loan.status != _Stored.active) {
      return const Err<void>(LoanNotActiveFailure());
    }
    if (loan.events.any(
      (_Event e) => e.kind == LoanEventKind.repayment && !e.reversed,
    )) {
      return const Err<void>(HasRepaymentsFailure());
    }
    _finance.markReversed(loan.disbursementTransactionId);
    loan
      ..status = _Stored.cancelled
      ..events.add(
        _Event(
          id: _id('ev'),
          kind: LoanEventKind.cancelled,
          occurredOn: _today,
          amount: loan.principal,
          transactionId: loan.disbursementTransactionId,
        ),
      );
    return _ok;
  }
}

/// Estado guardado, como `loan_status` en el servidor.
enum _Stored { active, repaid, cancelled }

class _Event {
  _Event({
    required this.id,
    required this.kind,
    required this.occurredOn,
    this.amount,
    this.accountId,
    this.transactionId,
    this.description = '',
  });

  final String id;
  final LoanEventKind kind;
  final DateTime occurredOn;
  final Money? amount;
  String? accountId;
  final String? transactionId;
  final String description;
  bool reversed = false;
}

class _Loan {
  _Loan({
    required this.id,
    required this.borrower,
    required this.principal,
    required this.sourceAccountId,
    required this.sourceAccountName,
    required this.lentOn,
    required this.dueOn,
    required this.description,
    required this.notes,
    required this.disbursementTransactionId,
  });

  final String id;
  String borrower;
  final Money principal;
  String sourceAccountId;
  String sourceAccountName;
  final DateTime lentOn;
  DateTime? dueOn;
  String description;
  String notes;
  final String disbursementTransactionId;
  _Stored status = _Stored.active;
  final List<_Event> events = <_Event>[];

  Money get recovered => events
      .where((_Event e) => e.kind == LoanEventKind.repayment && !e.reversed)
      .fold(
        const Money.zero(currency: Currency.cop),
        (Money total, _Event e) => total + e.amount!,
      );

  Money get pending => principal - recovered;

  Loan toLoan({required DateTime today}) {
    final bool cancelled = status == _Stored.cancelled;
    final LoanStatus shown = switch (status) {
      _Stored.cancelled => LoanStatus.cancelled,
      _Stored.repaid => LoanStatus.repaid,
      _Stored.active when dueOn != null && dueOn!.isBefore(today) =>
        LoanStatus.overdue,
      _Stored.active when recovered.isPositive => LoanStatus.partial,
      _Stored.active => LoanStatus.active,
    };
    return Loan(
      id: id,
      borrower: borrower,
      principal: principal,
      recovered: recovered,
      pending: cancelled ? principal - principal : pending,
      sourceAccountId: sourceAccountId,
      sourceAccountName: sourceAccountName,
      lentOn: lentOn,
      dueOn: dueOn,
      description: description,
      notes: notes,
      status: shown,
      disbursementTransactionId: disbursementTransactionId,
      events: <LoanEvent>[
        for (final _Event e in events)
          LoanEvent(
            id: e.id,
            kind: e.kind,
            occurredOn: e.occurredOn,
            amount: e.amount,
            accountId: e.accountId,
            transactionId: e.transactionId,
            description: e.description,
            reversed: e.reversed,
          ),
      ],
    );
  }
}
