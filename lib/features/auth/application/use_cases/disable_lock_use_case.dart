import 'package:nexo/features/auth/application/use_cases/verify_pin_use_case.dart';
import 'package:nexo/features/auth/domain/repositories/lock_repository.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'disable_lock_use_case.g.dart';

/// Desactiva el bloqueo; pide el PIN actual.
class DisableLockUseCase {
  const DisableLockUseCase({required this._verify, required this._repository});

  final VerifyPinUseCase _verify;
  final LockRepository _repository;

  Future<Result<void>> call(String pin) async =>
      (await _verify(pin)).andThen((_) => _repository.clear());
}

@Riverpod(keepAlive: true)
DisableLockUseCase disableLockUseCase(Ref ref) => DisableLockUseCase(
  verify: ref.watch(verifyPinUseCaseProvider),
  repository: ref.watch(lockRepositoryProvider),
);
