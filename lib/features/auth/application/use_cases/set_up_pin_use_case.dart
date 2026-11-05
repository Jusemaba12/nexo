import 'package:nexo/features/auth/domain/entities/failed_attempts.dart';
import 'package:nexo/features/auth/domain/failures/lock_failures.dart';
import 'package:nexo/features/auth/domain/repositories/lock_repository.dart';
import 'package:nexo/features/auth/domain/services/pin_rules.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'set_up_pin_use_case.g.dart';

/// Guarda un PIN nuevo y activa el bloqueo. Comprueba el formato, que no
/// sea fácil de adivinar y que la confirmación coincida.
class SetUpPinUseCase {
  const SetUpPinUseCase({required this._repository});

  final LockRepository _repository;

  /// Falla con [InvalidPinFailure] o [WeakPinFailure] por el PIN, sin mirar
  /// la confirmación, para poder avisar antes de pedirla.
  Result<void> check(String pin) {
    if (!isWellFormedPin(pin)) return const Err<void>(InvalidPinFailure());
    if (isWeakPin(pin)) return const Err<void>(WeakPinFailure());
    return ok;
  }

  Future<Result<void>> call({
    required String pin,
    required String confirmation,
  }) async {
    final Result<void> checked = check(pin);
    if (!checked.isOk) return checked;
    if (pin != confirmation) return const Err<void>(PinMismatchFailure());
    return (await _repository.savePin(pin))
        .andThen((_) => _repository.saveAttempts(FailedAttempts.none));
  }
}

@Riverpod(keepAlive: true)
SetUpPinUseCase setUpPinUseCase(Ref ref) =>
    SetUpPinUseCase(repository: ref.watch(lockRepositoryProvider));
