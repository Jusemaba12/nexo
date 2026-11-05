import 'package:nexo/features/auth/domain/entities/biometric_kind.dart';
import 'package:nexo/features/auth/domain/failures/lock_failures.dart';
import 'package:nexo/features/auth/domain/repositories/biometric_authenticator.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'biometric_unlock_use_case.g.dart';

/// Desbloqueo con huella o rostro. [reason] es el texto del diálogo del
/// sistema.
class BiometricUnlockUseCase {
  const BiometricUnlockUseCase({required this._authenticator});

  final BiometricAuthenticator _authenticator;

  /// La biometría del teléfono, o nulo si no tiene o no se puede saber.
  Future<BiometricKind?> availableKind() async =>
      (await _authenticator.availableKind()).valueOrNull;

  /// Falla con [BiometricsCancelledFailure] si se cancela o no se reconoce.
  Future<Result<void>> call({required String reason}) async =>
      (await _authenticator.authenticate(reason: reason)).andThen(
        (bool passed) async =>
            passed ? ok : const Err<void>(BiometricsCancelledFailure()),
      );
}

@Riverpod(keepAlive: true)
BiometricUnlockUseCase biometricUnlockUseCase(Ref ref) =>
    BiometricUnlockUseCase(
      authenticator: ref.watch(biometricAuthenticatorProvider),
    );
