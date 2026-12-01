import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';

/// Estado vacío: explica qué aparecerá aquí y qué hace falta para verlo.
/// [action] solo si hay algo real que hacer.
class NexoEmptyState extends StatelessWidget {
  const NexoEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            // La superficie de control se distingue del fondo y de la
            // tarjeta, así que la caja se ve en los dos sitios.
            color: colors.surfaceElevated,
            borderRadius: BorderRadius.circular(NexoSizes.radiusCard),
          ),
          child: Icon(icon, size: 34, color: colors.textPrimary),
        ),
        const SizedBox(height: NexoSizes.blockGap),
        Text(
          title,
          textAlign: TextAlign.center,
          style: NexoTypography.cardTitle.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: NexoSizes.gap),
        Text(
          message,
          textAlign: TextAlign.center,
          style: NexoTypography.text.copyWith(color: colors.textSecondary),
        ),
        if (action case final Widget action?) ...<Widget>[
          const SizedBox(height: NexoSizes.blockGap),
          action,
        ],
      ],
    );
  }
}
