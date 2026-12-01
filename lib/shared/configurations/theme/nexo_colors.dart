import 'package:flutter/material.dart';

/// Colores de NEXO (ADR-020): neutros casi negros (oscuro) o blancos sobre
/// gris claro (claro), la acción principal en el color del texto y el
/// lavanda como único acento. Verde, ámbar y rojo solo
/// marcan datos (ingresos, avisos, riesgos), ajustados a WCAG AA (4,5:1).
/// Ver docs/ADR/008-tipografia-y-contraste.md; lo comprueba
/// `test/shared/configurations/theme/contrast_test.dart`.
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

  // Sistema de diseño de NEXO (ADR-020): un fondo y una sola superficie
  // para las tarjetas, sin sombras; [surfaceElevated] solo para controles
  // dentro de una tarjeta (campos, píldoras, iconos en caja). Monocromo con
  // el lavanda como único acento.
  static const NexoColors dark = NexoColors(
    background: Color(0xFF0E0E10),
    surface: Color(0xFF17171A),
    surfaceElevated: Color(0xFF232328),
    textPrimary: Color(0xFFF5F5F7),
    textSecondary: Color(0xFFA1A1AA),
    avatarBackground: Color(0xFFB9BCFF),
    onAvatar: Color(0xFF111114),
    primary: Color(0xFFF5F5F7),
    onPrimary: Color(0xFF0E0E10),
    secondary: Color(0xFFB9BCFF),
    success: Color(0xFF34D399),
    warning: Color(0xFFFBBF24),
    error: Color(0xFFF87171),
  );

  static const NexoColors light = NexoColors(
    background: Color(0xFFF4F4F6),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFEBEBEF),
    textPrimary: Color(0xFF111114),
    textSecondary: Color(0xFF5E5E68),
    avatarBackground: Color(0xFFB9BCFF),
    onAvatar: Color(0xFF111114),
    primary: Color(0xFF111114),
    onPrimary: Color(0xFFFFFFFF),
    // Lavanda oscurecido para llegar a AA como texto sobre las superficies
    // claras (el claro se usa de fondo, con texto oscuro encima).
    secondary: Color(0xFF4B4FBF),
    success: Color(0xFF047857),
    warning: Color(0xFFA14A07),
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
