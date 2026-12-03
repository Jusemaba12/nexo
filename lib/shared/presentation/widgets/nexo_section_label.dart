import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';

/// Título de un grupo (NEXO 3): etiqueta corta en mayúsculas sobre una
/// lista agrupada («HOGAR», «HOY»). [trailing] va a la derecha, por
/// ejemplo el total del día; [trailingColor] lo tiñe (verde si es ingreso).
/// Los títulos de bloque más grandes («Para hoy») siguen siendo
/// `NexoSectionHeader`.
class NexoSectionLabel extends StatelessWidget {
  const NexoSectionLabel({
    super.key,
    required this.text,
    this.trailing,
    this.trailingColor,
  });

  final String text;
  final String? trailing;
  final Color? trailingColor;

  static const double _tracking = 0.4;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final TextStyle style = NexoTypography.label.copyWith(
      color: colors.textSecondary,
      letterSpacing: _tracking,
    );
    final String? end = trailing;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NexoSizes.tight),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Semantics(
              header: true,
              child: Text(text.toUpperCase(), style: style),
            ),
          ),
          if (end != null)
            Text(
              end,
              style: style.copyWith(color: trailingColor, letterSpacing: 0),
            ),
        ],
      ),
    );
  }
}
