import 'dart:typed_data';

import 'package:nexo/features/account/domain/repositories/avatar_repository.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/infrastructure/helpers/guard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Foto en el bucket privado `avatars`, en `<user_id>/avatar.png`
/// (migración `20261116000000_avatars`).
class SupabaseAvatarRepository implements AvatarRepository {
  const SupabaseAvatarRepository({required this._client});

  final SupabaseClient _client;

  static const String _tag = 'SupabaseAvatarRepository';
  static const String _bucket = 'avatars';

  String? get _path {
    final String? id = _client.auth.currentUser?.id;
    return id == null ? null : '$id/avatar.png';
  }

  /// Storage responde 400 o 404 («Object not found») si no hay foto.
  static bool _notFound(StorageException e) =>
      e.statusCode == '404' ||
      e.statusCode == '400' ||
      e.message.toLowerCase().contains('not found');

  @override
  Future<Result<Uint8List?>> read() => guard<Uint8List?>(
    tag: _tag,
    run: () async {
      final String? path = _path;
      if (path == null) return null;
      try {
        return await _client.storage.from(_bucket).download(path);
      } on StorageException catch (e) {
        if (_notFound(e)) return null;
        rethrow;
      }
    },
  );

  @override
  Future<Result<void>> save({required Uint8List png}) => guard<void>(
    tag: _tag,
    run: () async {
      final String? path = _path;
      if (path == null) throw StateError('Sin sesión');
      await _client.storage
          .from(_bucket)
          .uploadBinary(
            path,
            png,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/png',
              cacheControl: '0',
            ),
          );
    },
  );

  @override
  Future<Result<void>> remove() => guard<void>(
    tag: _tag,
    run: () async {
      final String? path = _path;
      if (path == null) return;
      await _client.storage.from(_bucket).remove(<String>[path]);
    },
  );
}
