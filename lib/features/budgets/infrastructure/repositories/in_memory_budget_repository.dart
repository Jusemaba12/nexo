import 'package:nexo/features/budgets/domain/entities/budget_overview.dart';
import 'package:nexo/features/budgets/domain/repositories/budget_repository.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/domain/repositories/finance_repository.dart';
import 'package:nexo/features/transactions/domain/services/budget_scope.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';

/// Presupuestos en memoria, para el modo local y los tests. Lo gastado sale
/// de los movimientos de [finance], con las mismas reglas que
/// `budget_overview` (gastos menos devoluciones del mes, solo de las
/// cuentas del presupuesto mensual: [BudgetScope]).
class InMemoryBudgetRepository implements BudgetRepository {
  InMemoryBudgetRepository({required this._finance, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final FinanceRepository _finance;
  final DateTime Function() _clock;
  final Map<TransactionCategory, Money> _limits =
      <TransactionCategory, Money>{};

  static const Money _zero = Money.zero(currency: Currency.cop);

  @override
  Future<Result<BudgetOverview>> overview() async {
    final DateTime now = _clock();
    final DateTime month = DateTime(now.year, now.month);
    final DateTime next = DateTime(now.year, now.month + 1);
    final DateTime previous = DateTime(now.year, now.month - 1);
    final List<Transaction> all = switch (await _finance.transactions()) {
      Ok<List<Transaction>>(:final List<Transaction> value) => value,
      Err<List<Transaction>>() => const <Transaction>[],
    };
    final BudgetScope scope = BudgetScope(switch (await _finance.snapshot()) {
      Ok<FinancialSnapshot>(:final FinancialSnapshot value) => value.accounts,
      Err<FinancialSnapshot>() => const <FinancialAccount>[],
    });
    Map<TransactionCategory, Money> spend(DateTime from, DateTime to) {
      final Map<TransactionCategory, Money> totals =
          <TransactionCategory, Money>{};
      for (final Transaction t in all) {
        if (t.status != TransactionStatus.posted) continue;
        if (!scope.includes(t.accountId)) continue;
        if (t.occurredOn.isBefore(from) || !t.occurredOn.isBefore(to)) continue;
        final Money signed = switch (t.type) {
          TransactionType.expense => t.amount,
          TransactionType.refund => -t.amount,
          _ => _zero,
        };
        if (signed.isZero) continue;
        final TransactionCategory c =
            t.category ?? TransactionCategory.otherExpense;
        totals[c] = (totals[c] ?? _zero) + signed;
      }
      return totals;
    }

    final Map<TransactionCategory, Money> spent = spend(month, next);
    final Map<TransactionCategory, Money> before = spend(previous, month);
    final List<BudgetLine> lines = <BudgetLine>[
      for (final MapEntry<TransactionCategory, Money> e in _limits.entries)
        if (e.value.isPositive)
          BudgetLine(
            category: e.key,
            limit: e.value,
            spent: _positive(spent[e.key]),
            previousSpent: _positive(before[e.key]),
          ),
    ]..sort((BudgetLine a, BudgetLine b) => b.ratio.compareTo(a.ratio));
    Money unbudgeted = _zero;
    for (final MapEntry<TransactionCategory, Money> e in spent.entries) {
      if (!(_limits[e.key]?.isPositive ?? false)) {
        unbudgeted += _positive(e.value);
      }
    }
    return Ok<BudgetOverview>(
      BudgetOverview(month: month, lines: lines, unbudgetedSpent: unbudgeted),
    );
  }

  Money _positive(Money? m) => m == null || m.isNegative ? _zero : m;

  @override
  Future<Result<void>> setBudget({
    required TransactionCategory category,
    required Money limit,
  }) async {
    _limits[category] = limit;
    return ok;
  }
}
