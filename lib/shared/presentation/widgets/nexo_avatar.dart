import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';

/// Avatar del encabezado: cuadrado redondeado con fondo lavanda. Sin
/// [initials] muestra un icono (las ilustraciones del Figma no se incluyen
/// hasta confirmar su licencia).
class NexoAvatar extends StatelessWidget {
  const NexoAvatar({super.key, required this.label, this.initials});

  /// Texto para lectores de pantalla.
  final String label;
  final String? initials;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return Semantics(
      label: label,
      image: true,
      child: Container(
        width: NexoSizes.avatar,
        height: NexoSizes.avatar,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.avatarBackground,
          borderRadius: BorderRadius.circular(NexoSizes.radiusAvatar),
        ),
        child: ExcludeSemantics(
          child: switch (initials) {
            final String text? when text.isNotEmpty => Text(
              text,
              style: NexoTypography.cardTitle.copyWith(color: colors.onAvatar),
            ),
            _ => Icon(
              LucideIcons.users,
              size: NexoSizes.icon,
              color: colors.onAvatar,
            ),
          },
        ),
      ),
    );
  }
}
