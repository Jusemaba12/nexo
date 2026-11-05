import 'package:nexo/features/auth/domain/entities/failed_attempts.dart';
import 'package:nexo/features/auth/domain/entities/lock_settings.dart';
import 'package:nexo/features/auth/domain/repositories/lock_repository.dart';
import 'package:nexo/shared/domain/result.dart';

/// Bloqueo en memoria, para los tests.
class InMemoryLockRepository implements LockRepository {
  InMemoryLockRepository({this.pin, this.biometrics = false});

  /// El PIN guardado, visible para los tests.
  String? pin;
  bool biometrics;
  FailedAttempts attempts = FailedAttempts.none;

  @override
  Future<Result<LockSettings>> read() async => Ok<LockSettings>(
    LockSettings(enabled: pin != null, biometrics: pin != null && biometrics),
  );

  @override
  Future<Result<void>> savePin(String pin) async {
    this.pin = pin;
    return ok;
  }

  @override
  Future<Result<bool>> matches(String pin) async =>
      Ok<bool>(this.pin != null && this.pin == pin);

  @override
  Future<Result<void>> saveBiometrics(bool enabled) async {
    biometrics = enabled;
    return ok;
  }

  @override
  Future<Result<void>> clear() async {
    pin = null;
    biometrics = false;
    attempts = FailedAttempts.none;
    return ok;
  }

  @override
  Future<Result<FailedAttempts>> readAttempts() async =>
      Ok<FailedAttempts>(attempts);

  @override
  Future<Result<void>> saveAttempts(FailedAttempts attempts) async {
    this.attempts = attempts;
    return ok;
  }
}
