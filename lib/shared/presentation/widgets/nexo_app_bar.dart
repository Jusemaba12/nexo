import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';

/// Encabezado del Figma: acción a la izquierda (menú), avatar centrado y
/// acción a la derecha. Los huecos sin acción conservan el ancho para que el
/// centro no se mueva.
class NexoAppBar extends StatelessWidget {
  const NexoAppBar({
    super.key,
    required this.center,
    this.leading,
    this.trailing,
  });

  final Widget center;
  final Widget? leading;
  final Widget? trailing;

  static const double _side = 48.0;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: NexoSizes.avatar,
    child: Row(
      children: <Widget>[
        SizedBox(width: _side, child: leading),
        Expanded(child: Center(child: center)),
        SizedBox(width: _side, child: trailing),
      ],
    ),
  );
}

/// Botón de icono del encabezado, con [tooltip] como etiqueta accesible.
class NexoHeaderButton extends StatelessWidget {
  const NexoHeaderButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    icon: Icon(icon, size: NexoSizes.icon),
    tooltip: tooltip,
    onPressed: onPressed,
  );
}
