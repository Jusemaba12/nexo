import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';

/// Tarjeta del sistema de diseño (ADR-020): la única superficie sobre el
/// fondo, sin borde ni sombra y con radio de tarjeta. [elevated] se conserva
/// por compatibilidad y ya no cambia el aspecto: toda la app usa una sola
/// capa para que la jerarquía la marquen el tamaño y el texto.
class NexoCard extends StatelessWidget {
  const NexoCard({
    super.key,
    required this.child,
    this.elevated = false,
    this.onTap,
    this.padding = const EdgeInsets.all(NexoSizes.cardPadding),
  });

  final Widget child;
  final bool elevated;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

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
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
