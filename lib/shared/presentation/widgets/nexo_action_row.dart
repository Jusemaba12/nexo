import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';

/// Fila de acción (ADR-021): tarjeta con el icono en una caja, el título,
/// una línea de ayuda y un chevrón. Es el mismo patrón que las filas de
/// «Para hoy» y de Ajustes, para que toda acción que lleva a otra pantalla
/// se vea igual.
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

  static const double _tile = 40;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final BorderRadius radius = BorderRadius.circular(NexoSizes.radiusCard);
    return Material(
      color: colors.surface,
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
              Container(
                width: _tile,
                height: _tile,
                decoration: BoxDecoration(
                  color: colors.surfaceElevated,
                  borderRadius: BorderRadius.circular(NexoSizes.radiusAvatar),
                ),
                child: Icon(
                  icon,
                  size: NexoSizes.iconSmall + 4,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(width: NexoSizes.gap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: NexoTypography.text.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    if (subtitle case final String subtitle?) ...<Widget>[
                      const SizedBox(height: NexoSizes.hairline),
                      Text(
                        subtitle,
                        style: NexoTypography.listRow.copyWith(
                          color: colors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: NexoSizes.small),
              Icon(
                LucideIcons.chevronRight,
                size: NexoSizes.iconSmall + 2,
                color: colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
