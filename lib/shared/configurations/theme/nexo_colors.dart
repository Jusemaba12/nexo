import 'package:flutter/material.dart';

/// Colores de NEXO (especificación §4.3). Las superficies y el texto vienen
/// del Figma; los acentos son de NEXO, ajustados para que el texto y los
/// iconos lleguen a WCAG AA (4,5:1) sobre las tres superficies. Los cambios
/// frente a la especificación están en docs/ADR/008-tipografia-y-contraste.md y los
/// comprueba `test/shared/configurations/theme/contrast_test.dart`.
///
/// Se leen con `context.colors`; nunca colores fijos en los widgets.
@immutable
class NexoColors extends ThemeExtension<NexoColors> {
  const NexoColors({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.textPrimary,
    required this.textSecondary,
    required this.avatarBackground,
    required this.onAvatar,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.success,
    required this.warning,
    required this.error,
  });

  /// Fondo de las pantallas.
  final Color background;

  /// Tarjetas de lista.
  final Color surface;

  /// Tarjetas destacadas y la barra de navegación.
  final Color surfaceElevated;
  final Color textPrimary;
  final Color textSecondary;

  /// Fondo lavanda del avatar del encabezado.
  final Color avatarBackground;
  final Color onAvatar;

  /// Acción principal.
  final Color primary;

  /// Texto e iconos sobre [primary].
  final Color onPrimary;

  /// Inteligencia y recomendaciones.
  final Color secondary;

  /// Ingresos y metas cumplidas.
  final Color success;

  /// Avisos: presupuesto cerca del límite, datos sin llegar.
  final Color warning;

  /// Errores y riesgo de liquidez.
  final Color error;

  static const NexoColors dark = NexoColors(
    background: Color(0xFF202020),
    surface: Color(0xFF2C2C2C),
    surfaceElevated: Color(0xFF3D3D3D),
    textPrimary: Color(0xFFFAFAFA),
    textSecondary: Color(0xFFCACACA),
    avatarBackground: Color(0xFFBDC0FF),
    onAvatar: Color(0xFF202020),
    // Especificación: #3B82F6 (2,95:1 sobre surfaceElevated).
    primary: Color(0xFF7AB4FB),
    onPrimary: Color(0xFF202020),
    // Especificación: #8B5CF6 (2,57:1).
    secondary: Color(0xFFB39BFB),
    success: Color(0xFF34D399),
    warning: Color(0xFFFBBF24),
    // Especificación: #F87171 (3,93:1).
    error: Color(0xFFFB8A8A),
  );

  static const NexoColors light = NexoColors(
    background: Color(0xFFFAFAFA),
    surface: Color(0xFFF2F2F2),
    surfaceElevated: Color(0xFFEAEAEA),
    textPrimary: Color(0xFF202020),
    // Figma: #727272 (4,00:1 sobre surfaceElevated).
    textSecondary: Color(0xFF636363),
    avatarBackground: Color(0xFFBDC0FF),
    onAvatar: Color(0xFF202020),
    // Especificación: #2563EB (4,30:1).
    primary: Color(0xFF1D4ED8),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF7C3AED),
    // Especificación: #059669 (3,13:1).
    success: Color(0xFF047857),
    // Especificación: #D97706 (2,65:1).
    warning: Color(0xFFA14A07),
    // Especificación: #DC2626 (4,01:1).
    error: Color(0xFFC81E1E),
  );

  @override
  NexoColors copyWith() => this;

  @override
  NexoColors lerp(NexoColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return NexoColors(
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      surfaceElevated: mix(surfaceElevated, other.surfaceElevated),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      avatarBackground: mix(avatarBackground, other.avatarBackground),
      onAvatar: mix(onAvatar, other.onAvatar),
      primary: mix(primary, other.primary),
      onPrimary: mix(onPrimary, other.onPrimary),
      secondary: mix(secondary, other.secondary),
      success: mix(success, other.success),
      warning: mix(warning, other.warning),
      error: mix(error, other.error),
    );
  }
}

extension NexoColorsContext on BuildContext {
  NexoColors get colors =>
      Theme.of(this).extension<NexoColors>() ?? NexoColors.dark;
}
