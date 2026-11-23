import 'package:nexo/features/budgets/domain/entities/budget_overview.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/shared/domain/money.dart';

Money _cop(Object? cents) =>
    Money(minor: (cents as num?)?.toInt() ?? 0, currency: Currency.cop);

/// Respuesta de `budget_overview`.
BudgetOverview budgetOverviewFromJson(Map<String, dynamic> json) {
  final DateTime month = DateTime.parse(json['month'] as String);
  return BudgetOverview(
    month: DateTime(month.year, month.month),
    lines: <BudgetLine>[
      for (final Object? row in json['lines'] as List<Object?>)
        ?_line(row! as Map<String, dynamic>),
    ],
    unbudgetedSpent: _cop(json['unbudgeted_spent_cents']),
  );
}

BudgetLine? _line(Map<String, dynamic> json) {
  final TransactionCategory? category = TransactionCategory.fromKey(
    json['category'] as String?,
  );
  if (category == null) return null;
  return BudgetLine(
    category: category,
    limit: _cop(json['limit_cents']),
    spent: _cop(json['spent_cents']),
    previousSpent: _cop(json['previous_spent_cents']),
  );
}
