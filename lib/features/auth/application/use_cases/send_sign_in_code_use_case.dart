import 'package:nexo/features/auth/domain/repositories/auth_repository.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'send_sign_in_code_use_case.g.dart';

/// Envía al correo un código de acceso de un solo uso. Si la cuenta no
/// existe, Supabase la crea al verificar el código.
class SendSignInCodeUseCase {
  const SendSignInCodeUseCase({required this._repository});

  final AuthRepository _repository;

  Future<Result<void>> call(String email) =>
      _repository.sendCode(email.trim().toLowerCase());
}

@Riverpod(keepAlive: true)
SendSignInCodeUseCase sendSignInCodeUseCase(Ref ref) =>
    SendSignInCodeUseCase(repository: ref.watch(authRepositoryProvider));
