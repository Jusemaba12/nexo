import 'package:flutter/painting.dart';

/// Estilos de texto del diseño (NEXO 3, ADR-021). No llevan color: lo pone
/// cada widget con `context.colors` o lo hereda del tema.
///
/// Una sola familia, Inter, en todo: títulos, texto y cifras. Todos los
/// estilos llevan dígitos tabulares para que los importes no bailen al
/// cambiar y se alineen en columnas. La jerarquía sale del tamaño y el
/// grosor; los títulos grandes van apretados (interletrado negativo) y el
/// resto lleva interletrado 0 explícito para no heredar el de Material.
abstract final class NexoTypography {
  static const String family = 'Inter';

  static const List<FontFeature> _tabular = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  /// Títulos de pantalla y saludo: Inter Bold 28/34.
  static const TextStyle greeting = TextStyle(
    fontFamily: family,
    fontWeight: FontWeight.w700,
    fontSize: 28,
    height: 34 / 28,
    letterSpacing: -0.8,
    fontFeatures: _tabular,
  );

  /// Cifra principal de una tarjeta: Inter Bold 28/34. Los decimales se
  /// dibujan al [decimalsScale] del tamaño.
  static const TextStyle amount = TextStyle(
    fontFamily: family,
    fontWeight: FontWeight.w700,
    fontSize: 28,
    height: 34 / 28,
    letterSpacing: -0.8,
    fontFeatures: _tabular,
  );

  /// Cifra protagonista («Pueden gastar», importe de un formulario): Inter
  /// Bold 44/48.
  static const TextStyle amountHero = TextStyle(
    fontFamily: family,
    fontWeight: FontWeight.w700,
    fontSize: 44,
    height: 48 / 44,
    letterSpacing: -1.4,
    fontFeatures: _tabular,
  );

  /// Tamaño de los decimales frente a la cifra.
  static const double decimalsScale = 0.65;

  /// Títulos de sección y de tarjeta: Inter SemiBold 17/22.
  static const TextStyle cardTitle = TextStyle(
    fontFamily: family,
    fontWeight: FontWeight.w600,
    fontSize: 17,
    height: 22 / 17,
    letterSpacing: -0.2,
    fontFeatures: _tabular,
  );

  /// Texto: Inter Regular 15/20.
  static const TextStyle text = TextStyle(
    fontFamily: family,
    fontWeight: FontWeight.w400,
    fontSize: 15,
    letterSpacing: 0,
    height: 20 / 15,
    fontFeatures: _tabular,
  );

  /// Filas de lista: Inter Regular 15/20.
  static const TextStyle listRow = TextStyle(
    fontFamily: family,
    fontWeight: FontWeight.w400,
    fontSize: 15,
    letterSpacing: 0,
    height: 20 / 15,
    fontFeatures: _tabular,
  );

  /// Textos de apoyo bajo una fila o un campo: Inter Regular 13/18.
  static const TextStyle helper = TextStyle(
    fontFamily: family,
    fontWeight: FontWeight.w400,
    fontSize: 13,
    letterSpacing: 0,
    height: 18 / 13,
    fontFeatures: _tabular,
  );

  /// Importe de una fila de lista: Inter SemiBold 15/20.
  static const TextStyle listAmount = TextStyle(
    fontFamily: family,
    fontWeight: FontWeight.w600,
    fontSize: 15,
    letterSpacing: 0,
    height: 20 / 15,
    fontFeatures: _tabular,
  );

  /// Etiquetas y encabezados de grupo: Inter SemiBold 12/16.
  static const TextStyle label = TextStyle(
    fontFamily: family,
    fontWeight: FontWeight.w600,
    fontSize: 12,
    letterSpacing: 0,
    height: 16 / 12,
    fontFeatures: _tabular,
  );

  /// Teclado del PIN: Inter Medium 28.
  static const TextStyle pinDigit = TextStyle(
    fontFamily: family,
    fontWeight: FontWeight.w500,
    fontSize: 28,
    letterSpacing: 0,
    height: 1,
    fontFeatures: _tabular,
  );

  /// Botones: Inter SemiBold 15.
  static const TextStyle button = TextStyle(
    fontFamily: family,
    fontWeight: FontWeight.w600,
    fontSize: 15,
    letterSpacing: 0,
    height: 20 / 15,
  );
}
