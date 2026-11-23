import 'package:nexo/features/goals/domain/entities/goal.dart';
import 'package:nexo/features/goals/domain/failures/goal_failures.dart';
import 'package:nexo/features/goals/domain/repositories/goal_repository.dart';
import 'package:nexo/features/goals/infrastructure/di/goal_providers.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'goals_use_case.g.dart';

/// Crear, editar, archivar y aportar o retirar de las metas.
class GoalsUseCase {
  const GoalsUseCase({required this._repository, required this._clock});

  static const int maxNameLength = 60;

  final GoalRepository _repository;
  final DateTime Function() _clock;

  Future<Result<List<Goal>>> goals() => _repository.goals();

  Future<Result<String>> save(GoalDraft draft) {
    final DateTime now = _clock();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final String name = draft.name.trim();
    final DateTime? date = draft.targetDate;
    final Result<String>? invalid = name.isEmpty || name.length > maxNameLength
        ? const Err<String>(InvalidGoalNameFailure())
        : !draft.target.isPositive
        ? const Err<String>(InvalidAmountFailure())
        : date != null && !date.isAfter(today)
        ? const Err<String>(InvalidDateFailure())
        : null;
    if (invalid != null) return Future<Result<String>>.value(invalid);
    return _repository.save(
      GoalDraft(
        id: draft.id,
        name: name,
        kind: draft.kind,
        target: draft.target,
        targetDate: date,
      ),
    );
  }

  Future<Result<void>> archive(Goal goal) => _repository.archive(goal.id);

  /// [amount] siempre positivo; [withdraw] lo convierte en retiro.
  Future<Result<void>> contribute({
    required Goal goal,
    required Money amount,
    bool withdraw = false,
  }) {
    if (!amount.isPositive) {
      return Future<Result<void>>.value(
        const Err<void>(InvalidAmountFailure()),
      );
    }
    if (withdraw && amount.minor > goal.saved.minor) {
      return Future<Result<void>>.value(
        const Err<void>(InsufficientGoalBalanceFailure()),
      );
    }
    return _repository.contribute(
      goalId: goal.id,
      amount: withdraw ? -amount : amount,
      note: '',
    );
  }
}

@Riverpod(keepAlive: true)
GoalsUseCase goalsUseCase(Ref ref) => GoalsUseCase(
  repository: ref.watch(goalRepositoryProvider),
  clock: ref.watch(clockProvider),
);
