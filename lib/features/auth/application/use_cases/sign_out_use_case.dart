import 'package:nexo/features/auth/domain/repositories/auth_repository.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sign_out_use_case.g.dart';

/// Cierra la sesión; el router vuelve a la pantalla de acceso. El PIN del
/// teléfono se conserva: es del dispositivo.
class SignOutUseCase {
  const SignOutUseCase({required this._repository});

  final AuthRepository _repository;

  /// En modo local no hay sesión que cerrar.
  bool get isAvailable => _repository.email != null;

  Future<Result<void>> call() => _repository.signOut();
}

@Riverpod(keepAlive: true)
SignOutUseCase signOutUseCase(Ref ref) =>
    SignOutUseCase(repository: ref.watch(authRepositoryProvider));
