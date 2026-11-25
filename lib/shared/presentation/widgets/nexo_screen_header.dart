import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';

/// Título grande de una pantalla (o saludo de Inicio) con un subtítulo
/// opcional que resume el estado. El subtítulo debe salir del motor
/// financiero, nunca inventarse.
class NexoScreenHeader extends StatelessWidget {
  const NexoScreenHeader({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            title,
            style: NexoTypography.greeting.copyWith(color: colors.textPrimary),
          ),
        ),
        if (subtitle case final String subtitle?) ...<Widget>[
          const SizedBox(height: NexoSizes.gap),
          Text(
            subtitle,
            // Figma: el saludo y su resumen van los dos en blanco.
            style: NexoTypography.text.copyWith(color: colors.textPrimary),
          ),
        ],
      ],
    );
  }
}
