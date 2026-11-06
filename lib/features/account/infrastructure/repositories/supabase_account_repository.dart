import 'package:nexo/features/account/domain/entities/account_profile.dart';
import 'package:nexo/features/account/domain/repositories/account_repository.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/infrastructure/helpers/guard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Perfil en `profiles` (una fila por cuenta, la crea un trigger).
class SupabaseAccountRepository implements AccountRepository {
  const SupabaseAccountRepository({required this._client});

  final SupabaseClient _client;

  static const String _tag = 'SupabaseAccountRepository';

  String get _userId => _client.auth.currentUser!.id;

  @override
  Future<Result<AccountProfile>> read() => guard<AccountProfile>(
    tag: _tag,
    run: () async {
      final Map<String, dynamic>? row = await _client
          .from('profiles')
          .select('display_name, privacy_accepted_at')
          .eq('user_id', _userId)
          .maybeSingle();
      return AccountProfile(
        displayName: row?['display_name'] as String? ?? '',
        privacyAccepted: row?['privacy_accepted_at'] != null,
      );
    },
  );

  @override
  Future<Result<void>> acceptPrivacy({
    required String displayName,
    required DateTime acceptedAt,
  }) => guard<void>(
    tag: _tag,
    run: () => _client
        .from('profiles')
        .update(<String, Object>{
          'display_name': displayName,
          'privacy_accepted_at': acceptedAt.toUtc().toIso8601String(),
        })
        .eq('user_id', _userId),
  );

  @override
  Future<Result<void>> updateDisplayName(String displayName) => guard<void>(
    tag: _tag,
    run: () => _client
        .from('profiles')
        .update(<String, Object>{'display_name': displayName})
        .eq('user_id', _userId),
  );
}
