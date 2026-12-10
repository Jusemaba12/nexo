import 'package:nexo/features/transactions/domain/entities/account_share.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/domain/entities/manual_transaction_draft.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/features/transactions/domain/repositories/finance_repository.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';

/// Finanzas en memoria, para el modo local y los tests. Sigue las mismas
/// reglas que `financial_snapshot` (saldo confirmado más lo registrado
/// después, gasto menos devoluciones) en versión sencilla; la referencia es
/// la del servidor, probada en `supabase/tests/transactions_test.sql`. No
/// clasifica por palabras: solo aprende lo que el hogar corrige.
class InMemoryFinanceRepository implements FinanceRepository {
  InMemoryFinanceRepository({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final List<_Account> _accounts = <_Account>[];

  /// Del más antiguo al más reciente (se devuelven al revés).
  final List<Transaction> _transactions = <Transaction>[];
  final Map<String, String> _keys = <String, String>{};
  final Map<String, TransactionCategory> _rules =
      <String, TransactionCategory>{};

  /// Orden en que se registró cada movimiento. Con el reloj fijo de los
  /// tests dos registros pueden tener la misma hora; el servidor usa
  /// `clock_timestamp()`, que siempre avanza.
  final Map<String, int> _order = <String, int>{};
  int _ids = 0;

  /// Eliminados (ADR-026): siguen guardados y anulados, pero no se listan.
  final Set<String> _deleted = <String>{};

  static const Money _zero = Money.zero(currency: Currency.cop);

  DateTime get _today {
    final DateTime now = _clock();
    return DateTime(now.year, now.month, now.day);
  }

  String _id(String prefix) => '$prefix-${++_ids}';

  @override
  Future<Result<FinancialSnapshot>> snapshot() async {
    final DateTime today = _today;
    final DateTime monthStart = DateTime(today.year, today.month);
    final DateTime previousStart = DateTime(today.year, today.month - 1);
    final List<Transaction> posted = <Transaction>[
      for (final Transaction t in _transactions)
        if (t.status == TransactionStatus.posted) t,
    ];
    final List<FinancialAccount> accounts = <FinancialAccount>[
      for (final _Account a in _accounts) _withBalance(a, posted: posted),
    ];
    Money sum(Iterable<Money> amounts) =>
        amounts.fold(_zero, (Money total, Money m) => total + m);
    bool inMonth(Transaction t, DateTime start, DateTime end) =>
        !t.occurredOn.isBefore(start) && t.occurredOn.isBefore(end);
    Money spent(DateTime start, DateTime end) => sum(<Money>[
      for (final Transaction t in posted)
        if (inMonth(t, start, end) && t.type == TransactionType.expense)
          t.amount
        else if (inMonth(t, start, end) && t.type == TransactionType.refund)
          -t.amount,
    ]);
    Money earned(DateTime start, DateTime end) => sum(<Money>[
      for (final Transaction t in posted)
        if (inMonth(t, start, end) && t.type == TransactionType.income)
          t.amount,
    ]);
    final DateTime nextMonth = DateTime(today.year, today.month + 1);
    final Map<TransactionCategory, Money> byCategory =
        <TransactionCategory, Money>{};
    for (final Transaction t in posted) {
      if (!inMonth(t, monthStart, nextMonth)) continue;
      if (t.type != TransactionType.expense) continue;
      final TransactionCategory category =
          t.category ?? TransactionCategory.otherExpense;
      byCategory[category] = (byCategory[category] ?? _zero) + t.amount;
    }
    final List<CategorySpend> spend = <CategorySpend>[
      for (final MapEntry<TransactionCategory, Money> e in byCategory.entries)
        (category: e.key, amount: e.value),
    ]..sort((CategorySpend a, CategorySpend b) => b.amount.compareTo(a.amount));
    return Ok<FinancialSnapshot>(
      FinancialSnapshot(
        today: today,
        monthStart: monthStart,
        accounts: accounts,
        total: sum(accounts.map((FinancialAccount a) => a.balance)),
        available: sum(<Money>[
          for (final FinancialAccount a in accounts)
            if (!a.isCreditCard) a.balance,
        ]),
        creditDebt: sum(<Money>[
          for (final FinancialAccount a in accounts)
            if (a.isCreditCard) a.debt,
        ]),
        income: earned(monthStart, nextMonth),
        expense: spent(monthStart, nextMonth),
        previousIncome: earned(previousStart, monthStart),
        previousExpense: spent(previousStart, monthStart),
        expenseByCategory: spend,
      ),
    );
  }

  FinancialAccount _withBalance(
    _Account account, {
    required List<Transaction> posted,
  }) {
    final DateTime confirmedDay = DateTime(
      account.confirmedAt.year,
      account.confirmedAt.month,
      account.confirmedAt.day,
    );
    Money balance = account.confirmed;
    for (final Transaction t in posted) {
      if (t.accountId != account.id) continue;
      final bool after =
          t.occurredOn.isAfter(confirmedDay) ||
          (t.occurredOn == confirmedDay &&
              (_order[t.id] ?? 0) > account.confirmedOrder);
      if (after) balance += t.signedAmount;
    }
    return FinancialAccount(
      id: account.id,
      name: account.name,
      institution: account.institution,
      kind: account.kind,
      balance: balance,
      confirmedBalance: account.confirmed,
      confirmedAt: account.confirmedAt,
      creditLimit: account.creditLimit,
      matchDigits: List<String>.unmodifiable(account.matchDigits),
      gmfExempt: account.gmfExempt,
      category: account.category,
      categoryLabel: account.categoryLabel,
    );
  }

  @override
  Future<Result<List<Transaction>>> transactions() async =>
      Ok<List<Transaction>>(<Transaction>[
        for (final Transaction t in _transactions.reversed)
          if (!_deleted.contains(t.id) && !(t.isSplit && t.isReversed)) t,
      ]);

  @override
  Future<Result<void>> createAccount({
    required String name,
    required String institution,
    required AccountKind kind,
    required Money balance,
    required AccountCategory category,
    required String categoryLabel,
    Money? creditLimit,
  }) async {
    if (creditLimit != null && kind != AccountKind.creditCard) {
      return const Err<void>(InvalidAccountNameFailure());
    }
    _accounts.add(
      _Account(
        id: _id('account'),
        name: name,
        institution: institution,
        kind: kind,
        confirmed: balance,
        confirmedAt: _clock(),
        confirmedOrder: ++_ids,
        creditLimit: creditLimit,
        category: category,
        categoryLabel: categoryLabel,
      ),
    );
    return ok;
  }

  @override
  Future<Result<void>> updateAccount({
    required String accountId,
    required String name,
    required String institution,
    required AccountCategory category,
    required String categoryLabel,
  }) async {
    final _Account? account = _account(accountId);
    if (account == null) return const Err<void>(AccountNotFoundFailure());
    account
      ..name = name
      ..institution = institution
      ..category = category
      ..categoryLabel = categoryLabel;
    return ok;
  }

  _Account? _account(String id) =>
      _accounts.where((_Account a) => a.id == id).firstOrNull;

  @override
  Future<Result<void>> setCreditLimit({
    required String accountId,
    required Money? limit,
  }) async {
    final _Account? account = _account(accountId);
    if (account == null) return const Err<void>(AccountNotFoundFailure());
    account.creditLimit = limit;
    return ok;
  }

  @override
  Future<Result<void>> createTransfer({
    required String fromAccountId,
    required String toAccountId,
    required Money amount,
    required DateTime occurredOn,
    required String description,
    required String note,
    required String idempotencyKey,
  }) async {
    if (_keys.containsKey('transfer:$idempotencyKey')) return ok;
    if (_account(fromAccountId) == null || _account(toAccountId) == null) {
      return const Err<void>(AccountNotFoundFailure());
    }
    if (fromAccountId == toAccountId) {
      return const Err<void>(SameAccountFailure());
    }
    final String transferId = _id('transfer');
    _keys['transfer:$idempotencyKey'] = transferId;
    for (final (String accountId, TransactionDirection direction)
        in <(String, TransactionDirection)>[
          (fromAccountId, TransactionDirection.outgoing),
          (toAccountId, TransactionDirection.incoming),
        ]) {
      final String id = _id('tx');
      _order[id] = _ids;
      _transactions.add(
        Transaction(
          id: id,
          accountId: accountId,
          source: TransactionSource.manual,
          description: description.trim(),
          merchant: description.trim().toLowerCase(),
          amount: amount,
          type: TransactionType.transfer,
          direction: direction,
          occurredOn: occurredOn,
          status: TransactionStatus.posted,
          category: null,
          classification: Classification.user,
          note: note.trim(),
          createdAt: _clock(),
          transferId: transferId,
        ),
      );
    }
    return ok;
  }

  @override
  Future<Result<void>> setAccountDigits({
    required String accountId,
    required List<String> digits,
  }) async {
    final _Account? account = _account(accountId);
    if (account == null) return const Err<void>(AccountNotFoundFailure());
    final List<String> clean = digits.toSet().toList()..sort();
    if (clean.length > 10 ||
        clean.any((String d) => !RegExp(r'^\d{4}$').hasMatch(d))) {
      return const Err<void>(InvalidDigitsFailure());
    }
    final bool inUse = _accounts.any(
      (_Account a) => a.id != accountId && a.matchDigits.any(clean.contains),
    );
    if (inUse) return const Err<void>(DigitsInUseFailure());
    account.matchDigits = clean;
    return ok;
  }

  @override
  Future<Result<void>> setGmfExempt({
    required String accountId,
    required bool exempt,
  }) async {
    final _Account? account = _account(accountId);
    if (account == null) return const Err<void>(AccountNotFoundFailure());
    account.gmfExempt = exempt;
    return ok;
  }

  @override
  Future<Result<void>> convertToTransfer({
    required String transactionId,
    required String otherAccountId,
  }) async {
    final int index = _transactions.indexWhere(
      (Transaction t) => t.id == transactionId,
    );
    if (index < 0) return const Err<void>(TransactionNotFoundFailure());
    final Transaction tx = _transactions[index];
    if (_account(otherAccountId) == null) {
      return const Err<void>(AccountNotFoundFailure());
    }
    if (tx.status != TransactionStatus.posted ||
        (tx.type != TransactionType.income &&
            tx.type != TransactionType.expense)) {
      return const Err<void>(NotConvertibleFailure());
    }
    if (tx.accountId == otherAccountId) {
      return const Err<void>(SameAccountFailure());
    }
    _transactions[index] = _copy(tx, status: TransactionStatus.reversed);
    final String transferId = _id('transfer');
    final bool incoming = tx.direction == TransactionDirection.incoming;
    for (final (String accountId, TransactionDirection direction)
        in <(String, TransactionDirection)>[
          (tx.accountId, tx.direction),
          (
            otherAccountId,
            incoming
                ? TransactionDirection.outgoing
                : TransactionDirection.incoming,
          ),
        ]) {
      final String id = _id('tx');
      _order[id] = _order[tx.id] ?? _ids;
      _transactions.add(
        Transaction(
          id: id,
          accountId: accountId,
          source: TransactionSource.manual,
          description: tx.description,
          merchant: tx.merchant,
          amount: tx.amount,
          type: TransactionType.transfer,
          direction: direction,
          occurredOn: tx.occurredOn,
          status: TransactionStatus.posted,
          category: null,
          classification: Classification.user,
          note: '',
          createdAt: _clock(),
          transferId: transferId,
        ),
      );
    }
    return ok;
  }

  @override
  Future<Result<void>> recordBalance({
    required String accountId,
    required Money balance,
    DateTime? asOf,
  }) async {
    final _Account? account = _account(accountId);
    if (account == null) return const Err<void>(AccountNotFoundFailure());
    final DateTime today = _today;
    final DateTime? day = asOf == null
        ? null
        : DateTime(asOf.year, asOf.month, asOf.day);
    if (day != null && day.isAfter(today)) {
      return const Err<void>(InvalidDateFailure());
    }
    // Como `record_balance`: con una fecha anterior el saldo queda al
    // empezar ese día (cuentan los movimientos de ese día en adelante) y
    // reemplaza al confirmado que hubiera después.
    account.confirmed = balance;
    if (day != null && day.isBefore(today)) {
      account
        ..confirmedAt = day
        ..confirmedOrder = -1;
    } else {
      account
        ..confirmedAt = _clock()
        ..confirmedOrder = ++_ids;
    }
    return ok;
  }

  @override
  Future<Result<String>> createManual({
    required ManualTransactionDraft draft,
    required String idempotencyKey,
  }) async {
    if (_keys[idempotencyKey] case final String existing) {
      return Ok<String>(existing);
    }
    if (!_accounts.any((_Account a) => a.id == draft.accountId)) {
      return const Err<String>(AccountNotFoundFailure());
    }
    final String merchant = draft.description.trim().toLowerCase();
    final TransactionCategory? learned = _rules[merchant];
    final String id = _id('tx');
    _keys[idempotencyKey] = id;
    _order[id] = _ids;
    _transactions.add(
      Transaction(
        id: id,
        accountId: draft.accountId,
        source: TransactionSource.manual,
        description: draft.description.trim(),
        merchant: merchant,
        amount: draft.amount,
        type: draft.isIncome ? TransactionType.income : TransactionType.expense,
        direction: draft.isIncome
            ? TransactionDirection.incoming
            : TransactionDirection.outgoing,
        occurredOn: draft.occurredOn,
        status: TransactionStatus.posted,
        category: draft.category ?? learned,
        classification: draft.category != null
            ? Classification.user
            : (learned != null
                  ? Classification.history
                  : Classification.unclassified),
        note: draft.note.trim(),
        createdAt: _clock(),
      ),
    );
    return Ok<String>(id);
  }

  @override
  Future<Result<void>> annotate({
    required String transactionId,
    required TransactionCategory? category,
    required String note,
  }) async {
    final int index = _transactions.indexWhere(
      (Transaction t) => t.id == transactionId,
    );
    if (index < 0) return const Err<void>(TransactionNotFoundFailure());
    final Transaction tx = _transactions[index];
    if (tx.isTransfer && category != null) {
      return const Err<void>(InvalidCategoryFailure());
    }
    _transactions[index] = _copy(
      tx,
      category: category,
      classification: category == null
          ? Classification.unclassified
          : Classification.user,
      note: note.trim(),
    );
    if (category != null && tx.merchant.isNotEmpty) {
      _rules[tx.merchant] = category;
      for (int i = 0; i < _transactions.length; i++) {
        final Transaction other = _transactions[i];
        if (i != index &&
            other.merchant == tx.merchant &&
            other.classification != Classification.user) {
          _transactions[i] = _copy(
            other,
            category: category,
            classification: Classification.history,
          );
        }
      }
    }
    return ok;
  }

  @override
  Future<Result<void>> editTransaction({
    required String transactionId,
    required String accountId,
    required Money amount,
    required DateTime occurredOn,
    required String description,
  }) async {
    final int index = _transactions.indexWhere(
      (Transaction t) => t.id == transactionId,
    );
    if (index < 0) return const Err<void>(TransactionNotFoundFailure());
    final Transaction tx = _transactions[index];
    if (!tx.canEdit) return const Err<void>(NotEditableFailure());
    if (_account(accountId) == null) {
      return const Err<void>(AccountNotFoundFailure());
    }
    final bool manual = tx.source == TransactionSource.manual;
    if (!manual && (amount != tx.amount || occurredOn != tx.occurredOn)) {
      return const Err<void>(ImportedLockedFailure());
    }
    if (!amount.isPositive) return const Err<void>(InvalidAmountFailure());
    if (occurredOn.isAfter(_today)) {
      return const Err<void>(InvalidDateFailure());
    }
    final String text = manual ? description.trim() : tx.description;
    _transactions[index] = Transaction(
      id: tx.id,
      accountId: accountId,
      source: tx.source,
      description: text,
      merchant: text == tx.description ? tx.merchant : text.toLowerCase(),
      amount: amount,
      type: tx.type,
      direction: tx.direction,
      occurredOn: occurredOn,
      status: tx.status,
      category: tx.category,
      classification: tx.classification,
      note: tx.note,
      createdAt: tx.createdAt,
      transferId: tx.transferId,
      occurredAt: tx.occurredAt,
    );
    return ok;
  }

  @override
  Future<Result<void>> reverse(String transactionId) async {
    final int index = _transactions.indexWhere(
      (Transaction t) => t.id == transactionId,
    );
    if (index < 0) return const Err<void>(TransactionNotFoundFailure());
    final Transaction tx = _transactions[index];
    if (!tx.canReverse) return const Err<void>(NotReversibleFailure());
    for (int i = 0; i < _transactions.length; i++) {
      final Transaction other = _transactions[i];
      final bool sameTransfer =
          tx.transferId != null && other.transferId == tx.transferId;
      if (i == index || sameTransfer) {
        _transactions[i] = _copy(other, status: TransactionStatus.reversed);
      }
    }
    return ok;
  }

  @override
  Future<Result<void>> delete(String transactionId) async {
    final Transaction? tx = transactionById(transactionId);
    if (tx == null) return const Err<void>(TransactionNotFoundFailure());
    if (_deleted.contains(tx.id)) return ok;
    if (tx.isLoan) return const Err<void>(LoanMovementFailure());
    for (int i = 0; i < _transactions.length; i++) {
      final Transaction other = _transactions[i];
      final bool group =
          other.id == tx.id ||
          (tx.transferId != null && other.transferId == tx.transferId) ||
          (tx.splitId != null && other.splitId == tx.splitId);
      if (!group || _deleted.contains(other.id)) continue;
      _deleted.add(other.id);
      _transactions[i] = _copy(other, status: TransactionStatus.reversed);
    }
    return ok;
  }

  @override
  Future<Result<void>> split({
    required String transactionId,
    required List<AccountShare> shares,
    required String idempotencyKey,
  }) async {
    if (_keys.containsKey('split:$idempotencyKey')) return ok;
    final Set<String> accounts = <String>{
      for (final AccountShare s in shares) s.accountId,
    };
    if (shares.length < 2 ||
        shares.length > 10 ||
        accounts.length != shares.length) {
      return const Err<void>(InvalidPartsFailure());
    }
    if (shares.any((AccountShare s) => !s.amount.isPositive)) {
      return const Err<void>(InvalidAmountFailure());
    }
    if (accounts.any((String id) => _account(id) == null)) {
      return const Err<void>(AccountNotFoundFailure());
    }
    final Transaction? tx = transactionById(transactionId);
    if (tx == null || _deleted.contains(tx.id)) {
      return const Err<void>(TransactionNotFoundFailure());
    }
    if (!tx.canSplit) return const Err<void>(NotSplittableFailure());
    // El original da el valor y los datos; si ya estaba dividido, sus
    // partes de ahora se reemplazan.
    final String? splitId = tx.splitId;
    final Transaction original = splitId == null
        ? tx
        : _transactions.firstWhere(
            (Transaction t) => t.splitId == splitId && !_partIds.contains(t.id),
          );
    final Money total = shares.fold(
      _zero,
      (Money sum, AccountShare s) => sum + s.amount,
    );
    if (total != original.amount) {
      return const Err<void>(SplitMismatchFailure());
    }
    final String sid = splitId ?? _id('split');
    _keys['split:$idempotencyKey'] = sid;
    for (int i = 0; i < _transactions.length; i++) {
      final Transaction t = _transactions[i];
      if (t.id == original.id || (t.splitId == sid && !t.isReversed)) {
        _transactions[i] = _copy(
          t,
          status: TransactionStatus.reversed,
          splitId: sid,
        );
      }
    }
    for (final AccountShare share in shares) {
      final String id = _id('tx');
      _order[id] = _order[original.id] ?? _ids;
      _partIds.add(id);
      _transactions.add(
        Transaction(
          id: id,
          accountId: share.accountId,
          source: TransactionSource.manual,
          description: original.description,
          merchant: original.merchant,
          amount: share.amount,
          type: original.type,
          direction: original.direction,
          occurredOn: original.occurredOn,
          status: TransactionStatus.posted,
          category: original.category,
          classification: original.classification,
          note: original.note,
          createdAt: original.createdAt,
          occurredAt: original.occurredAt,
          splitId: sid,
        ),
      );
    }
    return ok;
  }

  /// Partes creadas al dividir (para encontrar el original de un grupo).
  final Set<String> _partIds = <String>{};

  @override
  Future<Result<void>> createTransferFromMany({
    required List<AccountShare> sources,
    required String toAccountId,
    required DateTime occurredOn,
    required String description,
    required String note,
    required String idempotencyKey,
  }) async {
    if (_keys.containsKey('transfer:$idempotencyKey')) return ok;
    final Set<String> accounts = <String>{
      for (final AccountShare s in sources) s.accountId,
    };
    if (sources.isEmpty ||
        sources.length > 10 ||
        accounts.length != sources.length) {
      return const Err<void>(InvalidPartsFailure());
    }
    if (_account(toAccountId) == null ||
        accounts.any((String id) => _account(id) == null)) {
      return const Err<void>(AccountNotFoundFailure());
    }
    if (accounts.contains(toAccountId)) {
      return const Err<void>(SameAccountFailure());
    }
    if (sources.any((AccountShare s) => !s.amount.isPositive)) {
      return const Err<void>(InvalidAmountFailure());
    }
    if (occurredOn.isAfter(_today)) {
      return const Err<void>(InvalidDateFailure());
    }
    final String transferId = _id('transfer');
    _keys['transfer:$idempotencyKey'] = transferId;
    final Money total = sources.fold(
      _zero,
      (Money sum, AccountShare s) => sum + s.amount,
    );
    for (final (String accountId, Money amount, TransactionDirection d)
        in <(String, Money, TransactionDirection)>[
          for (final AccountShare s in sources)
            (s.accountId, s.amount, TransactionDirection.outgoing),
          (toAccountId, total, TransactionDirection.incoming),
        ]) {
      final String id = _id('tx');
      _order[id] = _ids;
      _transactions.add(
        Transaction(
          id: id,
          accountId: accountId,
          source: TransactionSource.manual,
          description: description.trim(),
          merchant: description.trim().toLowerCase(),
          amount: amount,
          type: TransactionType.transfer,
          direction: d,
          occurredOn: occurredOn,
          status: TransactionStatus.posted,
          category: null,
          classification: Classification.user,
          note: note.trim(),
          createdAt: _clock(),
          transferId: transferId,
        ),
      );
    }
    return ok;
  }

  /// Para el modo local de los préstamos (`InMemoryLoansRepository`):
  /// registra el desembolso o un abono como lo hace el servidor. No es
  /// parte del contrato porque en el servidor lo hacen las funciones de
  /// préstamos.
  String addLoanMovement({
    required String accountId,
    required Money amount,
    required bool incoming,
    required DateTime occurredOn,
    required String description,
  }) {
    final String id = _id('tx');
    _order[id] = _ids;
    _transactions.add(
      Transaction(
        id: id,
        accountId: accountId,
        source: TransactionSource.manual,
        description: description,
        merchant: '',
        amount: amount,
        type: incoming
            ? TransactionType.loanRepayment
            : TransactionType.loanDisbursement,
        direction: incoming
            ? TransactionDirection.incoming
            : TransactionDirection.outgoing,
        occurredOn: occurredOn,
        status: TransactionStatus.posted,
        category: null,
        classification: Classification.user,
        note: '',
        createdAt: _clock(),
      ),
    );
    return id;
  }

  /// Anula un movimiento sin las reglas de [reverse] (modo local de los
  /// préstamos). Devuelve el movimiento como estaba, o nulo.
  Transaction? markReversed(String transactionId) {
    final int index = _transactions.indexWhere(
      (Transaction t) => t.id == transactionId,
    );
    if (index < 0) return null;
    final Transaction tx = _transactions[index];
    _transactions[index] = _copy(tx, status: TransactionStatus.reversed);
    return tx;
  }

  /// Pasa el desembolso de un préstamo a otra cuenta (modo local de
  /// `update_loan`, ADR-024).
  void moveLoanMovement({
    required String transactionId,
    required String accountId,
  }) {
    final int index = _transactions.indexWhere(
      (Transaction t) => t.id == transactionId,
    );
    if (index < 0) return;
    _transactions[index] = _copy(_transactions[index], accountId: accountId);
  }

  bool hasAccount(String accountId) => _account(accountId) != null;

  Transaction? transactionById(String transactionId) =>
      _transactions.where((Transaction t) => t.id == transactionId).firstOrNull;

  String accountName(String accountId) => _account(accountId)?.name ?? '';

  Transaction _copy(
    Transaction t, {
    String? accountId,
    TransactionCategory? category,
    Classification? classification,
    String? note,
    TransactionStatus? status,
    String? splitId,
  }) => Transaction(
    id: t.id,
    accountId: accountId ?? t.accountId,
    source: t.source,
    description: t.description,
    merchant: t.merchant,
    amount: t.amount,
    type: t.type,
    direction: t.direction,
    occurredOn: t.occurredOn,
    status: status ?? t.status,
    category: classification == null ? t.category : category,
    classification: classification ?? t.classification,
    note: note ?? t.note,
    createdAt: t.createdAt,
    transferId: t.transferId,
    occurredAt: t.occurredAt,
    splitId: splitId ?? t.splitId,
  );
}

class _Account {
  _Account({
    required this.id,
    required this.name,
    required this.institution,
    required this.kind,
    required this.confirmed,
    required this.confirmedAt,
    required this.confirmedOrder,
    this.creditLimit,
    this.category = AccountCategory.other,
    this.categoryLabel = '',
  });

  final String id;
  String name;
  String institution;
  AccountCategory category;
  String categoryLabel;
  final AccountKind kind;
  Money confirmed;
  DateTime confirmedAt;
  int confirmedOrder;
  Money? creditLimit;
  List<String> matchDigits = <String>[];
  bool gmfExempt = false;
}
