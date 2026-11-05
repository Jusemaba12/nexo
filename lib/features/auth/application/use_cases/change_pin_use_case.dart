import 'package:nexo/features/auth/application/use_cases/set_up_pin_use_case.dart';
import 'package:nexo/features/auth/application/use_cases/verify_pin_use_case.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'change_pin_use_case.g.dart';

/// Cambia el PIN si [current] es el actual (con los mismos límites de
/// intentos que al desbloquear).
class ChangePinUseCase {
  const ChangePinUseCase({required this._verify, required this._setUp});

  final VerifyPinUseCase _verify;
  final SetUpPinUseCase _setUp;

  Future<Result<void>> call({
    required String current,
    required String pin,
    required String confirmation,
  }) async =>
      (await _verify(current))
          .andThen((_) => _setUp(pin: pin, confirmation: confirmation));
}

@Riverpod(keepAlive: true)
ChangePinUseCase changePinUseCase(Ref ref) => ChangePinUseCase(
  verify: ref.watch(verifyPinUseCaseProvider),
  setUp: ref.watch(setUpPinUseCaseProvider),
);
