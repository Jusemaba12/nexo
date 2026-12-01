import 'package:flutter/painting.dart';

/// Estilos de texto del diseño (especificación §4.3). No llevan color: lo
/// pone cada widget con `context.colors` o lo hereda del tema.
///
/// El Figma usa SF Pro Rounded en etiquetas y títulos de tarjeta; no se
/// puede incluir en Android, así que se usa Poppins. Los dígitos de Poppins
/// son proporcionales, por eso los importes van en Open Sans, cuyos dígitos
/// son tabulares (ADR-008).
abstract final class NexoTypography {
  static const String display = 'Poppins';
  static const String body = 'Open Sans';

  /// Sin interletrado extra en el texto corrido (ADR-020): con Open Sans
  /// el tracking abierto se veía disperso.
  static const double _tracking = 0;

  static const List<FontFeature> _tabular = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  /// Títulos de pantalla: Poppins SemiBold 28/34, un poco apretado.
  static const TextStyle greeting = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w600,
    fontSize: 28,
    height: 34 / 28,
    letterSpacing: -0.4,
  );

  /// Cifra principal, como el «Balance» del Figma: Poppins SemiBold 30/36
  /// con interletrado 0,9. Es una cifra sola, así que no necesita dígitos
  /// tabulares (las listas usan [listAmount], en Open Sans). Los decimales se
  /// dibujan al [decimalsScale] del tamaño.
  static const TextStyle amount = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w600,
    fontSize: 28,
    height: 34 / 28,
    letterSpacing: -0.2,
  );

  /// Cifra protagonista de Inicio («Pueden gastar»): Poppins SemiBold 42.
  static const TextStyle amountHero = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w600,
    fontSize: 40,
    height: 46 / 40,
    letterSpacing: -0.6,
  );

  /// Tamaño de los decimales frente a la cifra.
  static const double decimalsScale = 0.65;

  /// Títulos de sección y de tarjeta: Poppins SemiBold 17/22.
  static const TextStyle cardTitle = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w600,
    fontSize: 17,
    height: 22 / 17,
  );

  /// Texto: Open Sans Regular 16/22.
  static const TextStyle text = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w400,
    fontSize: 16,
    height: 22 / 16,
    letterSpacing: 16 * _tracking,
  );

  /// Filas de lista: Open Sans Regular 14/18.
  static const TextStyle listRow = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w400,
    fontSize: 14,
    height: 18 / 14,
    letterSpacing: 14 * _tracking,
  );

  /// Importe de una fila de lista: Open Sans SemiBold 14/18, tabular.
  static const TextStyle listAmount = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 14,
    height: 18 / 14,
    letterSpacing: 14 * _tracking,
    fontFeatures: _tabular,
  );

  /// Etiquetas y textos secundarios: Open Sans SemiBold 12/16. Poppins se
  /// reserva para títulos, cifras y botones (ADR-020).
  static const TextStyle label = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 12,
    height: 16 / 12,
  );

  /// Teclado del PIN (Figma): Poppins SemiBold 32, interletrado 0,96.
  static const TextStyle pinDigit = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w600,
    fontSize: 32,
    height: 1,
    letterSpacing: 0.96,
  );

  /// Botones: Poppins SemiBold 15.
  static const TextStyle button = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w600,
    fontSize: 15,
    height: 20 / 15,
  );
}
