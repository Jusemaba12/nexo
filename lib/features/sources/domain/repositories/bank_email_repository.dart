import 'package:nexo/features/sources/domain/entities/email_sync_status.dart';
import 'package:nexo/features/sources/domain/entities/pending_bank_email.dart';
import 'package:nexo/shared/domain/result.dart';

/// Correos del banco que llegan con el script de Gmail (ADR-002).
abstract interface class BankEmailRepository {
  Future<Result<EmailSyncStatus>> status();

  /// Del más reciente al más antiguo.
  Future<Result<List<PendingBankEmail>>> pending();

  /// Clave nueva para el script; se devuelve una sola vez y revoca la
  /// anterior.
  Future<Result<String>> createKey();

  Future<Result<void>> revokeKey();

  /// Asigna la cuenta a un correo leído y crea su movimiento.
  Future<Result<void>> resolve({
    required String emailId,
    required String accountId,
  });

  Future<Result<void>> ignore(String emailId);
}
