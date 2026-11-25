import 'package:flutter/painting.dart';

/// Medidas del diseño (especificación §4.3, extraídas del Figma).
abstract final class NexoSizes {
  /// Escala de espacios pequeños: entre una línea y la siguiente (2), dentro
  /// de un elemento (4) y entre elementos juntos (8).
  static const double hairline = 2.0;
  static const double tight = 4.0;
  static const double small = 8.0;

  /// Margen lateral de las pantallas.
  static const double gutter = 25.0;

  /// Separación entre bloques.
  static const double blockGap = 20.0;

  /// Separación pequeña dentro de un bloque.
  static const double gap = 10.0;

  /// Relleno interior de las tarjetas.
  static const double cardPadding = 20.0;

  static const double radiusCard = 20.0;
  static const double radiusList = 18.0;
  static const double radiusAvatar = 14.0;

  /// Barras de progreso (presupuestos, metas).
  static const double radiusBar = 4.0;

  /// Relleno de las filas de lista dentro de una tarjeta.
  static const EdgeInsets tilePadding = EdgeInsets.symmetric(
    horizontal: cardPadding,
    vertical: tight,
  );

  /// Botón redondo de las filas de acción (la flecha del Figma).
  static const double actionButton = 32.0;

  /// Avatar del encabezado.
  static const double avatar = 55.0;

  /// Avatar circular de las filas de lista.
  static const double listAvatar = 50.0;
  static const double icon = 30.0;

  /// Iconos dentro de botones pequeños (el lápiz de la foto, la flecha).
  static const double iconSmall = 16.0;

  /// Barra de navegación flotante.
  static const double navigationHeight = 80.0;
  static const double radiusNavigation = 20.0;

  /// Caja de los iconos de la barra (40 en el Figma).
  static const double navigationIcon = 40.0;

  /// Iconos Feather dentro de esa caja y en las filas (24 en el Figma).
  static const double featherIcon = 24.0;

  /// Alto mínimo de los botones.
  static const double buttonHeight = 56.0;
}
