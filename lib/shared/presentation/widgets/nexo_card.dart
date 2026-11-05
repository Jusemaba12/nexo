import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';

/// Tarjeta sin borde: la profundidad sale del contraste con el fondo.
/// [elevated] usa la superficie destacada (saldo, acción principal); si no,
/// la de lista.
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
    final BorderRadius radius = BorderRadius.circular(
      elevated ? NexoSizes.radiusCard : NexoSizes.radiusList,
    );
    return Material(
      color: elevated ? colors.surfaceElevated : colors.surface,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
