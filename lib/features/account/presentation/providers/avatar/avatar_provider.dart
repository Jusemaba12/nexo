import 'dart:typed_data';

import 'package:nexo/features/account/application/use_cases/avatar_use_case.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'avatar_provider.g.dart';

/// La foto de perfil, la misma en Inicio, el menú y el perfil; nula si no
/// hay. Se vuelve a leer al entrar o salir de la cuenta.
@Riverpod(keepAlive: true)
class AvatarController extends _$AvatarController {
  @override
  Future<Uint8List?> build() async {
    ref.watch(sessionChangesProvider);
    return (await ref.watch(avatarUseCaseProvider).read()).getOrThrow();
  }

  /// Elige una foto y la guarda; con cancelar no cambia nada.
  Future<Result<bool>> change() async {
    final Result<Uint8List?> result = await ref
        .read(avatarUseCaseProvider)
        .change();
    if (result case Ok<Uint8List?>(:final Uint8List value?)) {
      state = AsyncData<Uint8List?>(value);
    }
    return result.map((Uint8List? png) => png != null);
  }

  Future<Result<void>> remove() async {
    final Result<void> result = await ref.read(avatarUseCaseProvider).remove();
    if (result.isOk) state = const AsyncData<Uint8List?>(null);
    return result;
  }
}
