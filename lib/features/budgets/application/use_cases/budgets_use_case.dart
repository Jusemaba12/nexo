import 'package:nexo/features/budgets/domain/entities/budget_overview.dart';
import 'package:nexo/features/budgets/domain/repositories/budget_repository.dart';
import 'package:nexo/features/budgets/infrastructure/di/budget_providers.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'budgets_use_case.g.dart';

/// Leer los presupuestos del mes y fijar o quitar el de una categoría.
class BudgetsUseCase {
  const BudgetsUseCase({required this._repository});

  final BudgetRepository _repository;

  Future<Result<BudgetOverview>> overview() => _repository.overview();

  Future<Result<void>> setBudget({
    required TransactionCategory category,
    required Money limit,
  }) {
    if (category.isIncome) {
      return Future<Result<void>>.value(
        const Err<void>(InvalidCategoryFailure()),
      );
    }
    if (limit.isNegative) {
      return Future<Result<void>>.value(
        const Err<void>(InvalidAmountFailure()),
      );
    }
    return _repository.setBudget(category: category, limit: limit);
  }

  Future<Result<void>> remove(TransactionCategory category) => setBudget(
    category: category,
    limit: const Money.zero(currency: Currency.cop),
  );
}

@Riverpod(keepAlive: true)
BudgetsUseCase budgetsUseCase(Ref ref) =>
    BudgetsUseCase(repository: ref.watch(budgetRepositoryProvider));
