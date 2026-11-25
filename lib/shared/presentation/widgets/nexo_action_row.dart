import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';

/// Fila de acción del Figma (pantalla de tarjetas): superficie destacada,
/// icono de contorno, texto y la flecha en un círculo oscuro a la derecha.
class NexoActionRow extends StatelessWidget {
  const NexoActionRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final BorderRadius radius = BorderRadius.circular(NexoSizes.radiusList);
    return Material(
      color: colors.surfaceElevated,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: NexoSizes.cardPadding,
            vertical: NexoSizes.cardPadding * 0.8,
          ),
          child: Row(
            children: <Widget>[
              Icon(icon, color: colors.textPrimary),
              const SizedBox(width: NexoSizes.gap * 1.5),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: NexoTypography.text.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle case final String subtitle?) ...<Widget>[
                      const SizedBox(height: NexoSizes.hairline),
                      Text(
                        subtitle,
                        style: NexoTypography.label.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: NexoSizes.gap),
              ExcludeSemantics(
                child: Container(
                  width: NexoSizes.actionButton,
                  height: NexoSizes.actionButton,
                  decoration: BoxDecoration(
                    color: colors.background,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: NexoSizes.iconSmall + NexoSizes.tight,
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
