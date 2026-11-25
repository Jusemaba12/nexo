import 'dart:typed_data';

import 'package:nexo/shared/domain/result.dart';

/// Foto de perfil de quien usa la app, ya reducida (PNG). Nula si no tiene.
abstract interface class AvatarRepository {
  Future<Result<Uint8List?>> read();

  /// Guarda [png] en lugar de la foto anterior.
  Future<Result<void>> save({required Uint8List png});

  Future<Result<void>> remove();
}

/// Elige una imagen del teléfono y la devuelve reducida a PNG; nula si la
/// persona cancela. Si no es una imagen legible devuelve
/// `InvalidImageFailure`.
abstract interface class AvatarImagePicker {
  Future<Result<Uint8List?>> pick();
}
