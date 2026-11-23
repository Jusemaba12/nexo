import 'package:nexo/features/goals/domain/entities/goal.dart';
import 'package:nexo/features/goals/domain/failures/goal_failures.dart';
import 'package:nexo/features/goals/domain/repositories/goal_repository.dart';
import 'package:nexo/features/goals/domain/services/goal_planning.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';

/// Metas en memoria, para el modo local y los tests, con las mismas reglas
/// que `household_goals`.
class InMemoryGoalRepository implements GoalRepository {
  InMemoryGoalRepository({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final Map<String, _Stored> _goals = <String, _Stored>{};
  int _ids = 0;

  static const Money _zero = Money.zero(currency: Currency.cop);

  @override
  Future<Result<List<Goal>>> goals() async {
    final DateTime now = _clock();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final List<Goal> list = <Goal>[
      for (final _Stored s in _goals.values)
        if (!s.archived) _toGoal(s, today: today),
    ];
    list.sort((Goal a, Goal b) {
      if (a.isAchieved != b.isAchieved) return a.isAchieved ? 1 : -1;
      final DateTime? da = a.targetDate;
      final DateTime? db = b.targetDate;
      if (da == null || db == null) {
        return da == null ? (db == null ? 0 : 1) : -1;
      }
      return da.compareTo(db);
    });
    return Ok<List<Goal>>(list);
  }

  Goal _toGoal(_Stored s, {required DateTime today}) {
    final Money saved = s.contributions.fold(
      _zero,
      (Money total, GoalContribution c) => total + c.amount,
    );
    final DateTime? date = s.draft.targetDate;
    final int? months = date == null
        ? null
        : goalMonthsLeft(today: today, targetDate: date);
    return Goal(
      id: s.id,
      name: s.draft.name,
      kind: s.draft.kind,
      target: s.draft.target,
      saved: saved,
      targetDate: date,
      achievedAt: saved.minor >= s.draft.target.minor ? today : null,
      monthsLeft: months,
      monthlyNeeded: months == null
          ? null
          : goalMonthlyNeeded(
              target: s.draft.target,
              saved: saved,
              months: months,
            ),
      contributions: s.contributions.reversed.take(10).toList(),
    );
  }

  @override
  Future<Result<String>> save(GoalDraft draft) async {
    final String? id = draft.id;
    if (id == null) {
      final String newId = 'goal-${++_ids}';
      _goals[newId] = _Stored(id: newId, draft: draft);
      return Ok<String>(newId);
    }
    final _Stored? s = _goals[id];
    if (s == null || s.archived) {
      return const Err<String>(GoalNotFoundFailure());
    }
    s.draft = draft;
    return Ok<String>(id);
  }

  @override
  Future<Result<void>> archive(String goalId) async {
    final _Stored? s = _goals[goalId];
    if (s == null || s.archived) return const Err<void>(GoalNotFoundFailure());
    s.archived = true;
    return ok;
  }

  @override
  Future<Result<void>> contribute({
    required String goalId,
    required Money amount,
    required String note,
  }) async {
    final _Stored? s = _goals[goalId];
    if (s == null || s.archived) return const Err<void>(GoalNotFoundFailure());
    final Money saved = s.contributions.fold(
      _zero,
      (Money total, GoalContribution c) => total + c.amount,
    );
    if ((saved + amount).isNegative) {
      return const Err<void>(InsufficientGoalBalanceFailure());
    }
    final DateTime now = _clock();
    s.contributions.add(
      GoalContribution(
        amount: amount,
        note: note,
        date: DateTime(now.year, now.month, now.day),
      ),
    );
    return ok;
  }
}

class _Stored {
  _Stored({required this.id, required this.draft});

  final String id;
  GoalDraft draft;
  final List<GoalContribution> contributions = <GoalContribution>[];
  bool archived = false;
}
