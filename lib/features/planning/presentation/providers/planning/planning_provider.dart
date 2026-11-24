import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/features/goals/presentation/providers/goals/goals_provider.dart';
import 'package:nexo/features/household/domain/entities/household.dart';
import 'package:nexo/features/household/presentation/providers/household/household_provider.dart';
import 'package:nexo/features/obligations/presentation/providers/obligations/obligations_provider.dart';
import 'package:nexo/features/planning/application/use_cases/planning_use_case.dart';
import 'package:nexo/features/planning/domain/entities/available_money.dart';
import 'package:nexo/features/planning/domain/entities/distribution.dart';
import 'package:nexo/features/planning/domain/entities/expected_income.dart';
import 'package:nexo/features/planning/presentation/providers/planning/planning_state.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'planning_provider.g.dart';

/// Dinero disponible e ingresos esperados. Se recalcula cuando cambian las
/// finanzas, los pagos fijos o las metas.
@Riverpod(keepAlive: true)
class PlanningController extends _$PlanningController {
  @override
  Future<PlanningState?> build() async {
    ref.watch(sessionChangesProvider);
    final Household? household = await ref.watch(
      householdControllerProvider.future,
    );
    if (household == null) return null;
    await ref.watch(financeControllerProvider.future);
    await ref.watch(obligationsControllerProvider.future);
    await ref.watch(goalsControllerProvider.future);
    final PlanningUseCase planning = ref.watch(planningUseCaseProvider);
    final Result<AvailableMoney> available = await planning.available();
    final Result<List<ExpectedIncome>> incomes = await planning.incomes();
    final Result<List<Distribution>> distributions = await planning
        .distributions();
    final Result<List<Reservation>> reservations = await planning
        .reservations();
    return PlanningState(
      available: available.getOrThrow(),
      incomes: incomes.getOrThrow(),
      distributions: distributions.getOrThrow(),
      reservations: reservations.getOrThrow(),
    );
  }

  Future<Result<T>> _reload<T>(Future<Result<T>> action) async {
    final Result<T> result = await action;
    if (result.isOk) ref.invalidateSelf();
    return result;
  }

  Future<Result<String>> saveIncome(ExpectedIncomeDraft draft) =>
      _reload(ref.read(planningUseCaseProvider).saveIncome(draft));

  Future<Result<void>> archiveIncome(ExpectedIncome income) =>
      _reload(ref.read(planningUseCaseProvider).archiveIncome(income));

  Future<Result<void>> receiveIncome({
    required ExpectedIncome income,
    String? transactionId,
  }) => _reload(
    ref
        .read(planningUseCaseProvider)
        .receiveIncome(income: income, transactionId: transactionId),
  );

  Future<Result<String>> prepareDistribution(String transactionId) => _reload(
    ref.read(planningUseCaseProvider).prepareDistribution(transactionId),
  );

  /// Al aprobar cambian las metas (aportes) y el disponible.
  Future<Result<void>> approveDistribution(Distribution distribution) async {
    final Result<void> result = await ref
        .read(planningUseCaseProvider)
        .approveDistribution(distribution);
    if (result.isOk) ref.invalidate(goalsControllerProvider);
    return result;
  }

  Future<Result<void>> rejectDistribution(Distribution distribution) => _reload(
    ref.read(planningUseCaseProvider).rejectDistribution(distribution),
  );

  Future<Result<void>> releaseReservation(Reservation reservation) => _reload(
    ref.read(planningUseCaseProvider).releaseReservation(reservation),
  );
}
