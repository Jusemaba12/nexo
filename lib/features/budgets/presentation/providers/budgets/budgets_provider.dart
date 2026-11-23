import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/features/budgets/application/use_cases/budgets_use_case.dart';
import 'package:nexo/features/budgets/domain/entities/budget_overview.dart';
import 'package:nexo/features/household/domain/entities/household.dart';
import 'package:nexo/features/household/presentation/providers/household/household_provider.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'budgets_provider.g.dart';

/// Presupuestos del mes. Se vuelven a leer con las finanzas: un movimiento
/// nuevo cambia lo gastado.
@Riverpod(keepAlive: true)
class BudgetsController extends _$BudgetsController {
  @override
  Future<BudgetOverview> build() async {
    ref.watch(sessionChangesProvider);
    final Household? household = await ref.watch(
      householdControllerProvider.future,
    );
    if (household == null) {
      final DateTime now = ref.read(clockProvider)();
      return BudgetOverview.empty(month: DateTime(now.year, now.month));
    }
    await ref.watch(financeControllerProvider.future);
    return (await ref.watch(budgetsUseCaseProvider).overview()).getOrThrow();
  }

  Future<Result<void>> setBudget({
    required TransactionCategory category,
    required Money limit,
  }) async {
    final Result<void> result = await ref
        .read(budgetsUseCaseProvider)
        .setBudget(category: category, limit: limit);
    if (result.isOk) ref.invalidateSelf();
    return result;
  }
}
