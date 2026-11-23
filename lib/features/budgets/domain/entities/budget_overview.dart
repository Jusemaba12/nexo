import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/shared/domain/money.dart';

/// Presupuesto de una categoría en un mes.
class BudgetLine {
  const BudgetLine({
    required this.category,
    required this.limit,
    required this.spent,
    required this.previousSpent,
  });

  /// Desde este porcentaje la barra avisa que se acerca al límite.
  static const double nearRatio = 0.8;

  final TransactionCategory category;
  final Money limit;

  /// Gastos menos devoluciones del mes en esa categoría.
  final Money spent;
  final Money previousSpent;

  /// Lo que queda; negativo si se pasaron.
  Money get remaining => limit - spent;

  /// Gastado sobre el límite (1 = justo en el límite).
  double get ratio => limit.isPositive ? spent.minor / limit.minor : 0;

  bool get isOver => spent.minor > limit.minor;

  bool get isNear => !isOver && ratio >= nearRatio;
}

/// Presupuestos del mes y lo gastado fuera de ellos.
class BudgetOverview {
  const BudgetOverview({
    required this.month,
    required this.lines,
    required this.unbudgetedSpent,
  });

  static BudgetOverview empty({required DateTime month}) => BudgetOverview(
    month: month,
    lines: const <BudgetLine>[],
    unbudgetedSpent: const Money.zero(currency: Currency.cop),
  );

  final DateTime month;

  /// De la más gastada (en proporción) a la menos.
  final List<BudgetLine> lines;
  final Money unbudgetedSpent;

  Money get totalLimit => lines.fold(
    const Money.zero(currency: Currency.cop),
    (Money total, BudgetLine l) => total + l.limit,
  );

  Money get totalSpent => lines.fold(
    const Money.zero(currency: Currency.cop),
    (Money total, BudgetLine l) => total + l.spent,
  );

  BudgetLine? lineFor(TransactionCategory category) =>
      lines.where((BudgetLine l) => l.category == category).firstOrNull;
}
