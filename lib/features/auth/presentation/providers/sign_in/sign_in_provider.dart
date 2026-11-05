import 'package:nexo/features/auth/application/use_cases/send_sign_in_code_use_case.dart';
import 'package:nexo/features/auth/application/use_cases/verify_sign_in_code_use_case.dart';
import 'package:nexo/features/auth/presentation/providers/sign_in/sign_in_state.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sign_in_provider.g.dart';

/// Acceso en dos pasos: pedir el código y escribirlo.
@riverpod
class SignInController extends _$SignInController {
  @override
  SignInState build() => const SignInState();

  /// Envía el código o, si ya se envió, lo comprueba. Al comprobarlo bien
  /// el router lleva a la siguiente pantalla.
  Future<Result<void>> submit({required String email, String code = ''}) async {
    state = state.copyWith(loading: true, failed: false);
    final bool verifying = state.codeSent;
    final Result<void> result = verifying
        ? await ref
              .read(verifySignInCodeUseCaseProvider)
              .call(email: email, code: code)
        : await ref.read(sendSignInCodeUseCaseProvider).call(email);
    if (!ref.mounted) return result;
    state = state.copyWith(
      loading: false,
      failed: !result.isOk,
      codeSent: state.codeSent || result.isOk,
    );
    return result;
  }

  /// Vuelve al paso del correo, para corregirlo.
  void changeEmail() => state = const SignInState();
}
