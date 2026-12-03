import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';

/// Barra de avance redondeada: [value] de 0 a 1 en [color] sobre la
/// superficie de control. Solo dibuja: el texto de al lado dice la cifra.
class NexoProgressBar extends StatelessWidget {
  const NexoProgressBar({
    super.key,
    required this.value,
    this.color,
    this.height = 6,
  });

  final double value;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        // Ocupa todo el ancho aunque esté en una columna alineada al inicio.
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: Stack(
            children: <Widget>[
              Positioned.fill(child: ColoredBox(color: colors.surfaceElevated)),
              FractionallySizedBox(
                widthFactor: value.clamp(0.0, 1.0),
                heightFactor: 1,
                child: ColoredBox(color: color ?? colors.avatarBackground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Resumen de una sección (NEXO 3): la etiqueta, la cifra grande con un
/// complemento al lado («de $ 3.420.000»), una barra opcional y una línea
/// de ayuda. Es la primera tarjeta de cada sección de Plan.
class NexoSummaryCard extends StatelessWidget {
  const NexoSummaryCard({
    super.key,
    required this.label,
    required this.amount,
    this.suffix,
    this.progress,
    this.progressColor,
    this.helper,
    this.helperColor,
  });

  final String label;

  /// La cifra, normalmente un `NexoAmount`.
  final Widget amount;
  final String? suffix;

  /// Avance de 0 a 1; sin él no hay barra.
  final double? progress;
  final Color? progressColor;
  final String? helper;
  final Color? helperColor;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final String? side = suffix;
    final double? bar = progress;
    final String? help = helper;
    final TextStyle small = NexoTypography.helper.copyWith(
      color: colors.textSecondary,
    );
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: NexoSizes.cardPadding,
        vertical: 18,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(NexoSizes.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NexoSizes.small,
        children: <Widget>[
          Text(label, style: small),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 6,
            children: <Widget>[
              amount,
              if (side != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(side, style: small.copyWith(fontSize: 14)),
                ),
            ],
          ),
          if (bar != null) NexoProgressBar(value: bar, color: progressColor),
          if (help != null)
            Text(help, style: small.copyWith(color: helperColor)),
        ],
      ),
    );
  }
}
