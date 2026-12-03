import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';

/// Marca de NEXO (NEXO 3): dos círculos montados, lavanda y coral, la
/// pareja que comparte el hogar. El borde del coral tiene el color del
/// fondo para separarlos. Es decorativa: no se anuncia.
class NexoBrandMark extends StatelessWidget {
  const NexoBrandMark({super.key, this.size = 56});

  /// Diámetro del círculo lavanda.
  final double size;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final double ring = size / 28;
    final double partner = size - ring * 2;
    return ExcludeSemantics(
      child: SizedBox(
        width: size * 1.5,
        height: size,
        child: Stack(
          children: <Widget>[
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.avatarBackground,
              ),
            ),
            PositionedDirectional(
              start: size * 0.46,
              top: 0,
              child: Container(
                width: partner,
                height: partner,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.partner,
                  border: Border.all(color: colors.background, width: ring),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Encabezado de las pantallas de entrada (NEXO 3): la marca, el título
/// grande y una línea que explica el paso, centrados como en el bloqueo.
class NexoEntryHeader extends StatelessWidget {
  const NexoEntryHeader({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final String? detail = subtitle;
    return Column(
      children: <Widget>[
        const NexoBrandMark(),
        const SizedBox(height: 26),
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: NexoTypography.cardTitle.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
              color: colors.textPrimary,
            ),
          ),
        ),
        if (detail != null) ...<Widget>[
          const SizedBox(height: 6),
          Text(
            detail,
            textAlign: TextAlign.center,
            style: NexoTypography.listRow.copyWith(
              fontSize: 14,
              color: colors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
