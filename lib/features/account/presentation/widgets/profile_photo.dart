import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/account/presentation/providers/avatar/avatar_provider.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_avatar.dart';

/// Foto de perfil con la forma del avatar del encabezado; sin foto (o si no
/// se puede mostrar) usa el avatar por defecto. Lee el estado común
/// (`avatarControllerProvider`), así que cambia a la vez en toda la app.
class ProfilePhoto extends ConsumerWidget {
  const ProfilePhoto({super.key, this.size = NexoSizes.avatar, this.onTap});

  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String label = context.l10n.profileAvatar;
    final Uint8List? png = ref.watch(avatarControllerProvider).value;
    final double radius = NexoSizes.radiusAvatar * size / NexoSizes.avatar;
    final Widget fallback = SizedBox.square(
      dimension: size,
      child: FittedBox(child: NexoAvatar(label: label)),
    );
    final Widget photo = png == null
        ? fallback
        : Semantics(
            label: label,
            image: true,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: Image.memory(
                png,
                width: size,
                height: size,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                excludeFromSemantics: true,
                errorBuilder: (
                  BuildContext context,
                  Object error,
                  StackTrace? stack,
                ) => fallback,
              ),
            ),
          );
    if (onTap == null) return photo;
    return InkWell(
      borderRadius: BorderRadius.circular(radius),
      onTap: onTap,
      child: photo,
    );
  }
}
