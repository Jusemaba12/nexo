import 'package:nexo/features/sources/domain/entities/email_sync_status.dart';
import 'package:nexo/features/sources/domain/entities/pending_bank_email.dart';

/// Estado del correo del banco y bandeja de revisión, leídos juntos.
class BankEmailState {
  const BankEmailState({required this.status, required this.pending});

  static const BankEmailState empty = BankEmailState(
    status: EmailSyncStatus.none,
    pending: <PendingBankEmail>[],
  );

  final EmailSyncStatus status;
  final List<PendingBankEmail> pending;
}
