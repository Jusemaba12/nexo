import 'package:nexo/features/household/domain/entities/household.dart';
import 'package:nexo/features/household/domain/entities/household_invitation.dart';
import 'package:nexo/features/household/domain/repositories/household_repository.dart';
import 'package:nexo/features/household/infrastructure/mappers/household_mapper.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/infrastructure/helpers/guard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Hogar con las funciones de la migración `20261104000000_households`.
class SupabaseHouseholdRepository implements HouseholdRepository {
  const SupabaseHouseholdRepository({required this._client});

  final SupabaseClient _client;

  static const String _tag = 'SupabaseHouseholdRepository';

  /// Llama a [function] y convierte sus errores propios en fallos.
  Future<Object?> _rpc(String function, {Map<String, Object>? params}) async {
    try {
      return await _client.rpc<Object?>(function, params: params);
    } on PostgrestException catch (error) {
      final Failure? failure = householdFailureFromMessage(error.message);
      if (failure != null) throw failure;
      rethrow;
    }
  }

  @override
  Future<Result<Household?>> current() => guard<Household?>(
    tag: _tag,
    run: () async {
      final Object? json = await _rpc('my_household');
      return json == null
          ? null
          : householdFromJson(json as Map<String, dynamic>);
    },
  );

  @override
  Future<Result<void>> create(String name) => guard<void>(
    tag: _tag,
    run: () =>
        _rpc('create_household', params: <String, Object>{'p_name': name}),
  );

  @override
  Future<Result<HouseholdInvitation>> invite() => guard<HouseholdInvitation>(
    tag: _tag,
    run: () async {
      final List<Object?> rows =
          await _rpc('create_household_invitation') as List<Object?>;
      return invitationFromJson(rows.single! as Map<String, dynamic>);
    },
  );

  @override
  Future<Result<void>> join(String code) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'accept_household_invitation',
      params: <String, Object>{'p_code': code},
    ),
  );

  @override
  Future<Result<void>> rename(String name) => guard<void>(
    tag: _tag,
    run: () =>
        _rpc('rename_household', params: <String, Object>{'p_name': name}),
  );
}
