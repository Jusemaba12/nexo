import 'package:nexo/features/auth/domain/entities/failed_attempts.dart';
import 'package:nexo/features/auth/domain/entities/lock_settings.dart';
import 'package:nexo/shared/domain/result.dart';

/// PIN y ajustes del bloqueo, guardados en el propio teléfono. El PIN nunca
/// se guarda tal cual ni sale del dispositivo.
abstract interface class LockRepository {
  Future<Result<LockSettings>> read();

  /// Guarda un PIN nuevo (activa el bloqueo). No valida: eso lo hace el
  /// caso de uso.
  Future<Result<void>> savePin(String pin);

  /// Si [pin] es el guardado. Falso si no hay ninguno.
  Future<Result<bool>> matches(String pin);

  Future<Result<void>> saveBiometrics(bool enabled);

  /// Borra el PIN, la biometría y los intentos (desactiva el bloqueo).
  Future<Result<void>> clear();

  Future<Result<FailedAttempts>> readAttempts();

  Future<Result<void>> saveAttempts(FailedAttempts attempts);
}
