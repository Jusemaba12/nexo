import 'package:nexo/features/budgets/domain/entities/budget_overview.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';

/// Presupuestos mensuales por categoría (§6.4). Cada cambio queda como una
/// versión nueva desde el mes actual.
abstract interface class BudgetRepository {
  /// Los del mes actual.
  Future<Result<BudgetOverview>> overview();

  /// Límite desde este mes; cero lo quita.
  Future<Result<void>> setBudget({
    required TransactionCategory category,
    required Money limit,
  });
}
