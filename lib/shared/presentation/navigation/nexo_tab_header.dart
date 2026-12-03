import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';

/// Encabezado de una pestaña (ADR-021): el título grande a la izquierda con
/// la acción de la pantalla a su altura, a la derecha, y debajo el
/// subtítulo si lo hay. Sin fila aparte ni menú lateral: la navegación
/// está en la barra inferior.
class NexoTabHeader extends StatelessWidget {
  const NexoTabHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
    this.leading,
  });

  final String title;
  final String? subtitle;
  final Widget? action;

  /// Antes del título (por ejemplo, volver a Inicio desde Ajustes).
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final String? sub = subtitle;
    final Widget? lead = leading;
    final Widget? act = action;
    final bool stacked = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    return Padding(
      padding: const EdgeInsets.only(top: NexoSizes.small),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              if (lead != null) ...<Widget>[
                lead,
                const SizedBox(width: NexoSizes.tight),
              ],
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: NexoTypography.greeting.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ),
              if (!stacked) ?act,
            ],
          ),
          // Con el texto grande, la acción baja bajo el título para que no
          // lo aplaste.
          if (stacked && act != null) ...<Widget>[
            const SizedBox(height: NexoSizes.small),
            Align(alignment: AlignmentDirectional.centerStart, child: act),
          ],
          if (sub != null) ...<Widget>[
            const SizedBox(height: NexoSizes.tight),
            Text(
              sub,
              style: NexoTypography.listRow.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
