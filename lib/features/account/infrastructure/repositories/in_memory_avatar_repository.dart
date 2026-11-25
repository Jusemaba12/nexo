import 'dart:typed_data';

import 'package:nexo/features/account/domain/repositories/avatar_repository.dart';
import 'package:nexo/shared/domain/result.dart';

/// Foto en memoria, para el modo local y los tests (como el resto de los
/// datos del modo local, no sobrevive a cerrar la app).
class InMemoryAvatarRepository implements AvatarRepository {
  Uint8List? _png;

  @override
  Future<Result<Uint8List?>> read() async => Ok<Uint8List?>(_png);

  @override
  Future<Result<void>> save({required Uint8List png}) async {
    _png = png;
    return const Ok<void>(null);
  }

  @override
  Future<Result<void>> remove() async {
    _png = null;
    return const Ok<void>(null);
  }
}
