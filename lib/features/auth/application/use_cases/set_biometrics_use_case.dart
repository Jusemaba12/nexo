import 'package:nexo/features/auth/application/use_cases/biometric_unlock_use_case.dart';
import 'package:nexo/features/auth/domain/failures/lock_failures.dart';
import 'package:nexo/features/auth/domain/repositories/lock_repository.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'set_biometrics_use_case.g.dart';

/// Activa o desactiva el desbloqueo con huella o rostro. Para activarlo
/// la pide una vez, así se comprueba que funciona.
class SetBiometricsUseCase {
  const SetBiometricsUseCase({
    required this._biometrics,
    required this._repository,
  });

  final BiometricUnlockUseCase _biometrics;
  final LockRepository _repository;

  Future<Result<void>> call({
    required bool enabled,
    required String reason,
  }) async {
    if (!enabled) return _repository.saveBiometrics(false);
    if (await _biometrics.availableKind() == null) {
      return const Err<void>(BiometricsUnavailableFailure());
    }
    return (await _biometrics(reason: reason))
        .andThen((_) => _repository.saveBiometrics(true));
  }
}

@Riverpod(keepAlive: true)
SetBiometricsUseCase setBiometricsUseCase(Ref ref) => SetBiometricsUseCase(
  biometrics: ref.watch(biometricUnlockUseCaseProvider),
  repository: ref.watch(lockRepositoryProvider),
);
