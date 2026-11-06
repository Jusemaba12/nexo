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
    );
  }

  @override
  Future<Result<List<Transaction>>> transactions() async =>
      Ok<List<Transaction>>(_transactions.reversed.toList());

  @override
  Future<Result<void>> createAccount({
    required String name,
    required String institution,
    required AccountKind kind,
    required Money balance,
  }) async {
    _accounts.add(
      _Account(
        id: _id('account'),
        name: name,
        institution: institution,
        kind: kind,
        confirmed: balance,
        confirmedAt: _clock(),
        confirmedOrder: ++_ids,
      ),
    );
    return ok;
  }

  @override
  Future<Result<void>> recordBalance({
    required String accountId,
    required Money balance,
  }) async {
    final _Account? account = _accounts
        .where((_Account a) => a.id == accountId)
        .firstOrNull;
    if (account == null) return const Err<void>(AccountNotFoundFailure());
    account
      ..confirmed = balance
      ..confirmedAt = _clock()
      ..confirmedOrder = ++_ids;
    return ok;
  }

  @override
  Future<Result<void>> createManual({
    required ManualTransactionDraft draft,
    required String idempotencyKey,
  }) async {
    if (_keys.containsKey(idempotencyKey)) return ok;
    if (!_accounts.any((_Account a) => a.id == draft.accountId)) {
      return const Err<void>(AccountNotFoundFailure());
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
    return ok;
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
  Future<Result<void>> reverse(String transactionId) async {
    final int index = _transactions.indexWhere(
      (Transaction t) => t.id == transactionId,
    );
    if (index < 0) return const Err<void>(TransactionNotFoundFailure());
    final Transaction tx = _transactions[index];
    if (!tx.canReverse) return const Err<void>(NotReversibleFailure());
    _transactions[index] = _copy(tx, status: TransactionStatus.reversed);
    return ok;
  }

  Transaction _copy(
    Transaction t, {
    TransactionCategory? category,
    Classification? classification,
    String? note,
    TransactionStatus? status,
  }) => Transaction(
    id: t.id,
    accountId: t.accountId,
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
  });

  final String id;
  final String name;
  final String institution;
  final AccountKind kind;
  Money confirmed;
  DateTime confirmedAt;
  int confirmedOrder;
}
