import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:nexo/features/account/domain/failures/account_failures.dart';
import 'package:nexo/features/account/domain/repositories/avatar_repository.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/infrastructure/helpers/guard.dart';

/// Elige una foto de la galería (en iOS el selector de fotos del sistema,
/// que no pide permiso; en Android el selector de fotos) y la reduce a
/// [maxSide] px por el lado más largo, en PNG.
class FileAvatarImagePicker implements AvatarImagePicker {
  const FileAvatarImagePicker();

  static const int maxSide = 512;
  static const String _tag = 'FileAvatarImagePicker';

  @override
  Future<Result<Uint8List?>> pick() => guard<Uint8List?>(
    tag: _tag,
    run: () async {
      final PlatformFile? file = await FilePicker.pickFile(
        type: FileType.image,
      );
      if (file == null) return null;
      return resizeToPng(bytes: await file.readAsBytes());
    },
  );
}

/// [bytes] reducida a [FileAvatarImagePicker.maxSide] px por el lado más
/// largo, en PNG. Lanza [InvalidImageFailure] si no es una imagen.
Future<Uint8List> resizeToPng({required Uint8List bytes}) async {
  final ui.Image image;
  try {
    final ui.ImmutableBuffer buffer = await ui.ImmutableBuffer.fromUint8List(
      bytes,
    );
    final ui.ImageDescriptor descriptor = await ui.ImageDescriptor.encoded(
      buffer,
    );
    final bool landscape = descriptor.width >= descriptor.height;
    final int longest = landscape ? descriptor.width : descriptor.height;
    final int side = longest < FileAvatarImagePicker.maxSide
        ? longest
        : FileAvatarImagePicker.maxSide;
    final ui.Codec codec = await descriptor.instantiateCodec(
      targetWidth: landscape ? side : null,
      targetHeight: landscape ? null : side,
    );
    image = (await codec.getNextFrame()).image;
  } on Object {
    throw const InvalidImageFailure();
  }
  final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  if (png == null) throw const InvalidImageFailure();
  return png.buffer.asUint8List();
}
