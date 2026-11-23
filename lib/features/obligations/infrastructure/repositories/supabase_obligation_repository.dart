import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/features/obligations/domain/repositories/obligation_repository.dart';
import 'package:nexo/features/obligations/infrastructure/mappers/obligation_mapper.dart';
import 'package:nexo/features/transactions/infrastructure/mappers/finance_mapper.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/infrastructure/helpers/guard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Obligaciones con las funciones de `20261110000000_budgets_obligations`.
class SupabaseObligationRepository implements ObligationRepository {
  const SupabaseObligationRepository({required this._client});

  final SupabaseClient _client;

  static const String _tag = 'SupabaseObligationRepository';

  Future<Object?> _rpc(String function, {Map<String, Object?>? params}) async {
    try {
      return await _client.rpc<Object?>(function, params: params);
    } on PostgrestException catch (error) {
      final Failure? failure = obligationFailureFromMessage(error.message);
      if (failure != null) throw failure;
      rethrow;
    }
  }

  @override
  Future<Result<List<Obligation>>> obligations() => guard<List<Obligation>>(
    tag: _tag,
    run: () async => <Obligation>[
      for (final Object? row
          in await _rpc('household_obligations') as List<Object?>)
        obligationFromJson(row! as Map<String, dynamic>),
    ],
  );

  @override
  Future<Result<String>> save(ObligationDraft draft) => guard<String>(
    tag: _tag,
    run: () async => await _rpc(
      'save_obligation',
      params: <String, Object?>{
        'p_id': draft.id,
        'p_name': draft.name,
        'p_amount_cents': draft.amount.minor,
        'p_category': draft.category.key,
        'p_frequency': draft.frequency.key,
        'p_first_due': dateKey(draft.firstDue),
        'p_account_id': draft.accountId,
      },
    ) as String,
  );

  @override
  Future<Result<void>> archive(String obligationId) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'archive_obligation',
      params: <String, Object?>{'p_id': obligationId},
    ),
  );

  @override
  Future<Result<void>> pay({
    required String obligationId,
    String? transactionId,
  }) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'pay_obligation',
      params: <String, Object?>{
        'p_id': obligationId,
        'p_transaction_id': transactionId,
      },
    ),
  );
}
