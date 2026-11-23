import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/features/goals/application/use_cases/goals_use_case.dart';
import 'package:nexo/features/goals/domain/entities/goal.dart';
import 'package:nexo/features/household/domain/entities/household.dart';
import 'package:nexo/features/household/presentation/providers/household/household_provider.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'goals_provider.g.dart';

/// Metas del hogar.
@Riverpod(keepAlive: true)
class GoalsController extends _$GoalsController {
  @override
  Future<List<Goal>> build() async {
    ref.watch(sessionChangesProvider);
    final Household? household = await ref.watch(
      householdControllerProvider.future,
    );
    if (household == null) return const <Goal>[];
    return (await ref.watch(goalsUseCaseProvider).goals()).getOrThrow();
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<Result<T>> _reload<T>(Future<Result<T>> action) async {
    final Result<T> result = await action;
    if (result.isOk) ref.invalidateSelf();
    return result;
  }

  Future<Result<String>> save(GoalDraft draft) =>
      _reload(ref.read(goalsUseCaseProvider).save(draft));

  Future<Result<void>> archive(Goal goal) =>
      _reload(ref.read(goalsUseCaseProvider).archive(goal));

  Future<Result<void>> contribute({
    required Goal goal,
    required Money amount,
    bool withdraw = false,
  }) => _reload(
    ref
        .read(goalsUseCaseProvider)
        .contribute(goal: goal, amount: amount, withdraw: withdraw),
  );
}
