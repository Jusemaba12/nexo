import 'package:nexo/features/planning/domain/entities/available_money.dart';
import 'package:nexo/features/planning/domain/entities/distribution.dart';
import 'package:nexo/features/planning/domain/entities/expected_income.dart';
import 'package:nexo/features/planning/domain/repositories/planning_repository.dart';
import 'package:nexo/features/planning/infrastructure/mappers/planning_mapper.dart';
import 'package:nexo/features/transactions/infrastructure/mappers/finance_mapper.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';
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

  @override
  Future<Result<List<Distribution>>> distributions() =>
      guard<List<Distribution>>(
        tag: _tag,
        run: () async => <Distribution>[
          for (final Object? row
              in await _rpc('household_distributions') as List<Object?>)
            distributionFromJson(row! as Map<String, dynamic>),
        ],
      );

  @override
  Future<Result<String>> prepareDistribution(String transactionId) =>
      guard<String>(
        tag: _tag,
        run: () async => await _rpc(
          'prepare_distribution',
          params: <String, Object?>{'p_transaction_id': transactionId},
        ) as String,
      );

  @override
  Future<Result<void>> approveDistribution({
    required String distributionId,
    required Map<String, Money> amounts,
  }) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'approve_distribution',
      params: <String, Object?>{
        'p_id': distributionId,
        'p_amounts': <Map<String, Object?>>[
          for (final MapEntry<String, Money> e in amounts.entries)
            <String, Object?>{'line_id': e.key, 'amount_cents': e.value.minor},
        ],
      },
    ),
  );

  @override
  Future<Result<void>> rejectDistribution(String distributionId) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'reject_distribution',
      params: <String, Object?>{'p_id': distributionId},
    ),
  );

  @override
  Future<Result<List<Reservation>>> reservations() => guard<List<Reservation>>(
    tag: _tag,
    run: () async => <Reservation>[
      for (final Object? row
          in await _rpc('household_reservations') as List<Object?>)
        reservationFromJson(row! as Map<String, dynamic>),
    ],
  );

  @override
  Future<Result<void>> releaseReservation(String reservationId) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'release_reservation',
      params: <String, Object?>{'p_id': reservationId},
    ),
  );
}
