import 'package:nexo/features/sources/domain/entities/email_sync_status.dart';
import 'package:nexo/features/sources/domain/entities/pending_bank_email.dart';
import 'package:nexo/features/sources/domain/failures/bank_email_failures.dart';
import 'package:nexo/features/sources/domain/repositories/bank_email_repository.dart';
import 'package:nexo/shared/domain/result.dart';

/// Correos del banco en memoria, para el modo local y los tests. Sin
/// servidor no llegan correos: la bandeja empieza con [seed].
class InMemoryBankEmailRepository implements BankEmailRepository {
  InMemoryBankEmailRepository({
    List<PendingBankEmail> seed = const <PendingBankEmail>[],
    DateTime Function()? clock,
    this.lastEmailAt,
  }) : _pending = <PendingBankEmail>[...seed],
       _clock = clock ?? DateTime.now;

  final List<PendingBankEmail> _pending;
  final DateTime Function() _clock;
  DateTime? _keyCreatedAt;
  int _keys = 0;

  /// Último correo recibido (para probar el aviso de datos sin llegar).
  DateTime? lastEmailAt;

  /// Correos asignados: id del correo → id de la cuenta.
  final Map<String, String> assigned = <String, String>{};

  @override
  Future<Result<EmailSyncStatus>> status() async => Ok<EmailSyncStatus>(
    EmailSyncStatus(
      hasKey: _keyCreatedAt != null,
      householdHasKey: _keyCreatedAt != null,
      keyCreatedAt: _keyCreatedAt,
      lastEmailAt: lastEmailAt,
      pending: _pending.length,
    ),
  );

  @override
  Future<Result<List<PendingBankEmail>>> pending() async =>
      Ok<List<PendingBankEmail>>(List<PendingBankEmail>.unmodifiable(_pending));

  @override
  Future<Result<String>> createKey() async {
    _keyCreatedAt = _clock();
    _keys++;
    return Ok<String>('nexo_${_keys.toRadixString(16).padLeft(48, '0')}');
  }

  @override
  Future<Result<void>> revokeKey() async {
    _keyCreatedAt = null;
    return ok;
  }

  @override
  Future<Result<void>> resolve({
    required String emailId,
    required String accountId,
  }) async {
    final int index = _pending.indexWhere(
      (PendingBankEmail e) => e.id == emailId && e.canAssign,
    );
    if (index < 0) return const Err<void>(BankEmailNotPendingFailure());
    _pending.removeAt(index);
    assigned[emailId] = accountId;
    return ok;
  }

  @override
  Future<Result<void>> ignore(String emailId) async {
    final int before = _pending.length;
    _pending.removeWhere((PendingBankEmail e) => e.id == emailId);
    return _pending.length < before
        ? ok
        : const Err<void>(BankEmailNotPendingFailure());
  }
}
