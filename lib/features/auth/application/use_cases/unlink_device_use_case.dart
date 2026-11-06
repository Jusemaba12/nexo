import 'package:nexo/features/auth/domain/repositories/auth_repository.dart';
import 'package:nexo/features/auth/domain/repositories/lock_repository.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'unlink_device_use_case.g.dart';

/// Desvincula este teléfono: cierra la sesión de la cuenta y borra el PIN y
/// la biometría. Para volver hay que entrar con un código en el correo y
/// crear un PIN nuevo; los datos del hogar siguen en el servidor. Es también
/// la salida si se olvida el PIN.
class UnlinkDeviceUseCase {
  const UnlinkDeviceUseCase({required this._auth, required this._lock});

  final AuthRepository _auth;
  final LockRepository _lock;

  Future<Result<void>> call() async =>
      (await _auth.signOut()).andThen((_) => _lock.clear());
}

@Riverpod(keepAlive: true)
UnlinkDeviceUseCase unlinkDeviceUseCase(Ref ref) => UnlinkDeviceUseCase(
  auth: ref.watch(authRepositoryProvider),
  lock: ref.watch(lockRepositoryProvider),
);
