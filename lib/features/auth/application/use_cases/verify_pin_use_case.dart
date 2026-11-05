import 'package:nexo/features/auth/domain/entities/failed_attempts.dart';
import 'package:nexo/features/auth/domain/failures/lock_failures.dart';
import 'package:nexo/features/auth/domain/repositories/lock_repository.dart';
import 'package:nexo/features/auth/domain/services/pin_rules.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'verify_pin_use_case.g.dart';

/// Comprueba el PIN contando los fallos seguidos: tras [freePinAttempts]
/// hay que esperar (`pinLockoutFor`) y mientras tanto no se acepta ninguno.
/// Lo usan desbloquear, cambiar el PIN y desactivar el bloqueo.
class VerifyPinUseCase {
  const VerifyPinUseCase({required this._repository, required this._clock});

  final LockRepository _repository;
  final DateTime Function() _clock;

  Future<Result<void>> call(String pin) async =>
      (await _repository.readAttempts()).andThen((
        FailedAttempts attempts,
      ) async {
        final DateTime now = _clock();
        if (attempts.lockedUntil case final DateTime until?
            when until.isAfter(now)) {
          return Err<void>(PinLockedFailure(until: until));
        }
        return (await _repository.matches(pin)).andThen(
          (bool matches) => matches
              ? _repository.saveAttempts(FailedAttempts.none)
              : _fail(failures: attempts.count + 1, now: now),
        );
      });

  Future<Result<void>> _fail({
    required int failures,
    required DateTime now,
  }) async {
    final Duration wait = pinLockoutFor(failures);
    final DateTime? until = wait == Duration.zero ? null : now.add(wait);
    final Result<void> saved = await _repository.saveAttempts(
      FailedAttempts(count: failures, lockedUntil: until),
    );
    return saved.andThen(
      (_) async => Err<void>(
        until == null
            ? WrongPinFailure(remaining: freePinAttempts - failures)
            : PinLockedFailure(until: until),
      ),
    );
  }
}

@Riverpod(keepAlive: true)
VerifyPinUseCase verifyPinUseCase(Ref ref) => VerifyPinUseCase(
  repository: ref.watch(lockRepositoryProvider),
  clock: ref.watch(clockProvider),
);
