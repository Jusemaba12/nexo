import 'package:nexo/features/account/domain/repositories/avatar_repository.dart';
import 'package:nexo/features/account/infrastructure/repositories/in_memory_avatar_repository.dart';
import 'package:nexo/features/account/infrastructure/repositories/supabase_avatar_repository.dart';
import 'package:nexo/features/account/infrastructure/services/file_avatar_image_picker.dart';
import 'package:nexo/shared/configurations/environment/env.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'avatar_providers.g.dart';

@Riverpod(keepAlive: true)
AvatarRepository avatarRepository(Ref ref) => Env.hasBackend
    ? SupabaseAvatarRepository(client: Supabase.instance.client)
    : InMemoryAvatarRepository();

@Riverpod(keepAlive: true)
AvatarImagePicker avatarImagePicker(Ref ref) => const FileAvatarImagePicker();
