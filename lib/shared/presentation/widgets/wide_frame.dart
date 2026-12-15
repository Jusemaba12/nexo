import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';

/// En pantallas anchas (la web en un computador) centra toda la app en
/// [maxWidth], con el fondo de la app a los lados, para que las pantallas que
/// se abren encima de las pestañas no se estiren. Corrige el tamaño de
/// `MediaQuery` para que las pantallas midan el ancho que de verdad tienen.
class WideFrame extends StatelessWidget {
  const WideFrame({super.key, required this.child});

  final Widget child;

  /// Menú lateral más el contenido de las pestañas.
  static const double maxWidth = 864;

  @override
  Widget build(BuildContext context) {
    final MediaQueryData media = MediaQuery.of(context);
    if (media.size.width <= maxWidth) return child;
    return ColoredBox(
      color: context.colors.background,
      child: Center(
        child: SizedBox(
          width: maxWidth,
          child: MediaQuery(
            data: media.copyWith(size: Size(maxWidth, media.size.height)),
            child: child,
          ),
        ),
      ),
    );
  }
}
