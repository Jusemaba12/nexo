import 'package:nexo/features/sources/domain/entities/email_sync_status.dart';
import 'package:nexo/features/sources/domain/entities/pending_bank_email.dart';
import 'package:nexo/features/sources/domain/repositories/bank_email_repository.dart';
import 'package:nexo/features/sources/infrastructure/di/bank_email_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'read_bank_emails_use_case.g.dart';

/// El estado del correo del banco y la bandeja de revisión.
class ReadBankEmailsUseCase {
  const ReadBankEmailsUseCase({required this._repository});

  final BankEmailRepository _repository;

  Future<Result<EmailSyncStatus>> status() => _repository.status();

  Future<Result<List<PendingBankEmail>>> pending() => _repository.pending();
}

@Riverpod(keepAlive: true)
ReadBankEmailsUseCase readBankEmailsUseCase(Ref ref) =>
    ReadBankEmailsUseCase(repository: ref.watch(bankEmailRepositoryProvider));
