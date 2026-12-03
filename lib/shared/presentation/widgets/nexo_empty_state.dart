import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';

/// Estado vacío (NEXO 3): una tarjeta dentro de su sección, alineada a la
/// izquierda y sin ilustración: el icono en su caja, qué aparecerá aquí,
/// para qué sirve y, si hay algo real que hacer, un botón secundario
/// ([actionLabel] y [onAction]).
class NexoEmptyState extends StatelessWidget {
  const NexoEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  static const double _box = 40;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final String? label = actionLabel;
    final VoidCallback? action = onAction;
    final IconData? glyph = actionIcon;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(NexoSizes.radiusCard),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: <Widget>[
            Container(
              width: _box,
              height: _box,
              decoration: BoxDecoration(
                color: colors.surfaceElevated,
                borderRadius: BorderRadius.circular(NexoSizes.radiusAvatar),
              ),
              child: Icon(icon, size: 20, color: colors.secondary),
            ),
            Text(
              title,
              style: NexoTypography.listRow.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
            Text(
              message,
              style: NexoTypography.listRow.copyWith(
                fontSize: 14,
                height: 1.4,
                color: colors.textSecondary,
              ),
            ),
            if (label != null && action != null)
              Padding(
                padding: const EdgeInsets.only(top: NexoSizes.tight),
                child: FilledButton.icon(
                  onPressed: action,
                  icon: glyph == null ? null : Icon(glyph, size: 18),
                  label: Text(label),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.surfaceElevated,
                    foregroundColor: colors.textPrimary,
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: NexoTypography.label.copyWith(fontSize: 14),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
