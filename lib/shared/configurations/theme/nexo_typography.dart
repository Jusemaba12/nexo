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

  /// Tracking de 0,03 em del texto corrido.
  static const double _tracking = 0.03;

  static const List<FontFeature> _tabular = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  /// Saludo y títulos de pantalla: Poppins SemiBold 25/26.
  static const TextStyle greeting = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w600,
    fontSize: 25,
    height: 26 / 25,
  );

  /// Cifra principal, como el «Balance» del Figma: Poppins SemiBold 30/36
  /// con interletrado 0,9. Es una cifra sola, así que no necesita dígitos
  /// tabulares (las listas usan [listAmount], en Open Sans). Los decimales se
  /// dibujan al [decimalsScale] del tamaño.
  static const TextStyle amount = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w600,
    fontSize: 30,
    height: 36 / 30,
    letterSpacing: 0.9,
  );

  /// Cifra protagonista de Inicio («Pueden gastar»): Poppins SemiBold 42.
  static const TextStyle amountHero = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w600,
    fontSize: 42,
    height: 48 / 42,
    letterSpacing: 0.6,
  );

  /// Tamaño de los decimales frente a la cifra.
  static const double decimalsScale = 0.65;

  /// Títulos de tarjeta: Poppins SemiBold 18/22.
  static const TextStyle cardTitle = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w600,
    fontSize: 18,
    height: 22 / 18,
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

  /// Etiquetas: Poppins Medium 12/14.
  static const TextStyle label = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w500,
    fontSize: 12,
    height: 14 / 12,
  );

  /// Teclado del PIN (Figma): Poppins SemiBold 32, interletrado 0,96.
  static const TextStyle pinDigit = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w600,
    fontSize: 32,
    height: 1,
    letterSpacing: 0.96,
  );

  /// Botones: Poppins SemiBold 16.
  static const TextStyle button = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w600,
    fontSize: 16,
    height: 22 / 16,
  );
}
