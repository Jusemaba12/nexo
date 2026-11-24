import 'package:nexo/features/planning/domain/entities/available_money.dart';
import 'package:nexo/features/planning/domain/entities/expected_income.dart';
import 'package:nexo/features/planning/domain/repositories/planning_repository.dart';
import 'package:nexo/features/planning/infrastructure/mappers/planning_mapper.dart';
import 'package:nexo/features/transactions/infrastructure/mappers/finance_mapper.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/infrastructure/helpers/guard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Disponible e ingresos con las funciones de `20261112000000_available_money`.
class SupabasePlanningRepository implements PlanningRepository {
  const SupabasePlanningRepository({required this._client});

  final SupabaseClient _client;

  static const String _tag = 'SupabasePlanningRepository';

  Future<Object?> _rpc(String function, {Map<String, Object?>? params}) async {
    try {
      return await _client.rpc<Object?>(function, params: params);
    } on PostgrestException catch (error) {
      final Failure? failure = planningFailureFromMessage(error.message);
      if (failure != null) throw failure;
      rethrow;
    }
  }

  @override
  Future<Result<AvailableMoney>> available() => guard<AvailableMoney>(
    tag: _tag,
    run: () async => availableFromJson(
      await _rpc('available_money') as Map<String, dynamic>,
    ),
  );

  @override
  Future<Result<List<ExpectedIncome>>> incomes() => guard<List<ExpectedIncome>>(
    tag: _tag,
    run: () async => <ExpectedIncome>[
      for (final Object? row
          in await _rpc('household_expected_incomes') as List<Object?>)
        incomeFromJson(row! as Map<String, dynamic>),
    ],
  );

  @override
  Future<Result<String>> saveIncome(ExpectedIncomeDraft draft) => guard<String>(
    tag: _tag,
    run: () async => await _rpc(
      'save_expected_income',
      params: <String, Object?>{
        'p_id': draft.id,
        'p_name': draft.name,
        'p_amount_cents': draft.amount.minor,
        'p_frequency': draft.frequency.key,
        'p_first_date': dateKey(draft.firstDate),
        'p_account_id': draft.accountId,
      },
    ) as String,
  );

  @override
  Future<Result<void>> archiveIncome(String incomeId) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'archive_expected_income',
      params: <String, Object?>{'p_id': incomeId},
    ),
  );

  @override
  Future<Result<void>> receiveIncome({
    required String incomeId,
    String? transactionId,
  }) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'receive_expected_income',
      params: <String, Object?>{
        'p_id': incomeId,
        'p_transaction_id': transactionId,
      },
    ),
  );
}
