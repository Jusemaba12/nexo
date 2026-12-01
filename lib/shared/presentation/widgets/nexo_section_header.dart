import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';

/// Título de una sección dentro de una pantalla (ADR-020), con una acción
/// opcional a la derecha («Ver todos», «Añadir cuenta»). Toda sección de
/// una pantalla empieza así, para que la jerarquía sea siempre la misma.
class NexoSectionHeader extends StatelessWidget {
  const NexoSectionHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  static const double _minHeight = 40;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: _minHeight),
    child: Row(
      children: <Widget>[
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: NexoTypography.cardTitle.copyWith(
                color: context.colors.textPrimary,
              ),
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}
