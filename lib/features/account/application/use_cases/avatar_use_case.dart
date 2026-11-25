import 'dart:typed_data';

import 'package:nexo/features/account/domain/repositories/avatar_repository.dart';
import 'package:nexo/features/account/infrastructure/di/avatar_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'avatar_use_case.g.dart';

/// Leer, elegir y guardar, o quitar la foto de perfil.
class AvatarUseCase {
  const AvatarUseCase({required this._repository, required this._picker});

  final AvatarRepository _repository;
  final AvatarImagePicker _picker;

  Future<Result<Uint8List?>> read() => _repository.read();

  /// Abre la galería y guarda la foto elegida. Devuelve la foto nueva, o
  /// nula si la persona cancela (sin cambiar nada).
  Future<Result<Uint8List?>> change() async {
    return (await _picker.pick()).andThen((Uint8List? png) async {
      if (png == null) return const Ok<Uint8List?>(null);
      return (await _repository.save(png: png)).map((_) => png);
    });
  }

  Future<Result<void>> remove() => _repository.remove();
}

@Riverpod(keepAlive: true)
AvatarUseCase avatarUseCase(Ref ref) => AvatarUseCase(
  repository: ref.watch(avatarRepositoryProvider),
  picker: ref.watch(avatarImagePickerProvider),
);
