import 'package:nexo/features/goals/domain/entities/goal.dart';
import 'package:nexo/features/goals/domain/repositories/goal_repository.dart';
import 'package:nexo/features/goals/infrastructure/mappers/goal_mapper.dart';
import 'package:nexo/features/transactions/infrastructure/mappers/finance_mapper.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/infrastructure/helpers/guard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Metas con las funciones de `20261111000000_goals`.
class SupabaseGoalRepository implements GoalRepository {
  const SupabaseGoalRepository({required this._client});

  final SupabaseClient _client;

  static const String _tag = 'SupabaseGoalRepository';

  Future<Object?> _rpc(String function, {Map<String, Object?>? params}) async {
    try {
      return await _client.rpc<Object?>(function, params: params);
    } on PostgrestException catch (error) {
      final Failure? failure = goalFailureFromMessage(error.message);
      if (failure != null) throw failure;
      rethrow;
    }
  }

  @override
  Future<Result<List<Goal>>> goals() => guard<List<Goal>>(
    tag: _tag,
    run: () async => <Goal>[
      for (final Object? row in await _rpc('household_goals') as List<Object?>)
        goalFromJson(row! as Map<String, dynamic>),
    ],
  );

  @override
  Future<Result<String>> save(GoalDraft draft) => guard<String>(
    tag: _tag,
    run: () async => await _rpc(
      'save_goal',
      params: <String, Object?>{
        'p_id': draft.id,
        'p_name': draft.name,
        'p_kind': draft.kind.key,
        'p_target_cents': draft.target.minor,
        'p_target_date': draft.targetDate == null
            ? null
            : dateKey(draft.targetDate!),
      },
    ) as String,
  );

  @override
  Future<Result<void>> archive(String goalId) => guard<void>(
    tag: _tag,
    run: () => _rpc('archive_goal', params: <String, Object?>{'p_id': goalId}),
  );

  @override
  Future<Result<void>> contribute({
    required String goalId,
    required Money amount,
    required String note,
  }) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'add_goal_contribution',
      params: <String, Object?>{
        'p_goal_id': goalId,
        'p_amount_cents': amount.minor,
        'p_note': note,
      },
    ),
  );
}
