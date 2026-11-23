import 'package:nexo/features/sources/domain/entities/email_sync_status.dart';
import 'package:nexo/features/sources/domain/entities/pending_bank_email.dart';
import 'package:nexo/features/sources/domain/repositories/bank_email_repository.dart';
import 'package:nexo/features/sources/infrastructure/mappers/bank_email_mapper.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/infrastructure/helpers/guard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Correos del banco con las funciones de `20261108000000_bank_emails`.
class SupabaseBankEmailRepository implements BankEmailRepository {
  const SupabaseBankEmailRepository({required this._client});

  final SupabaseClient _client;

  static const String _tag = 'SupabaseBankEmailRepository';

  Future<Object?> _rpc(String function, {Map<String, Object?>? params}) async {
    try {
      return await _client.rpc<Object?>(function, params: params);
    } on PostgrestException catch (error) {
      final Failure? failure = bankEmailFailureFromMessage(error.message);
      if (failure != null) throw failure;
      rethrow;
    }
  }

  @override
  Future<Result<EmailSyncStatus>> status() => guard<EmailSyncStatus>(
    tag: _tag,
    run: () async => syncStatusFromJson(
      await _rpc('email_sync_status') as Map<String, dynamic>,
    ),
  );

  @override
  Future<Result<List<PendingBankEmail>>> pending() =>
      guard<List<PendingBankEmail>>(
        tag: _tag,
        run: () async => <PendingBankEmail>[
          for (final Object? row
              in await _rpc('pending_bank_emails') as List<Object?>)
            pendingEmailFromJson(row! as Map<String, dynamic>),
        ],
      );

  @override
  Future<Result<String>> createKey() => guard<String>(
    tag: _tag,
    run: () async => await _rpc('create_email_sync_key') as String,
  );

  @override
  Future<Result<void>> revokeKey() =>
      guard<void>(tag: _tag, run: () => _rpc('revoke_email_sync_key'));

  @override
  Future<Result<void>> resolve({
    required String emailId,
    required String accountId,
  }) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'resolve_bank_email',
      params: <String, Object?>{
        'p_email_id': emailId,
        'p_account_id': accountId,
      },
    ),
  );

  @override
  Future<Result<void>> ignore(String emailId) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'ignore_bank_email',
      params: <String, Object?>{'p_email_id': emailId},
    ),
  );
}
