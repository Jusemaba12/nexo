import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';

/// Iconos propios del Figma («Fintech – Mobile App UI Design») que no están
/// en la familia Feather. Los demás iconos de la app son `FeatherIcons`, la
/// misma familia que usa el Figma.
enum NexoFigmaIcon {
  /// Menú de tres líneas de largos distintos.
  burger('burger'),

  /// Avión de papel con el punto rojo de aviso (bandeja de correos).
  sendMessage('send_message'),

  /// Círculo oscuro con «+» (acción principal de Inicio).
  plusCircle('plus_circle'),

  /// Círculo oscuro con flecha (filas de acción).
  follow('follow'),
  faceId('face_id'),
  lock('lock'),
  navGrid('nav_grid'),
  navCards('nav_cards'),
  navPie('nav_pie'),
  navBag('nav_bag');

  const NexoFigmaIcon(this.file);

  final String file;

  String get asset => 'assets/figma/icons/$file.svg';
}

/// Pinta un [NexoFigmaIcon] con los colores del tema: el blanco del Figma
/// pasa a [color] (por defecto el del texto) y el gris oscuro a
/// [background] (por defecto el fondo). El rojo del aviso se mantiene si
/// [badge] es verdadero y se oculta si no.
class NexoFigmaIconView extends StatelessWidget {
  const NexoFigmaIconView({
    super.key,
    required this.icon,
    this.size,
    this.color,
    this.background,
    this.badge = true,
    this.semanticLabel,
  });

  final NexoFigmaIcon icon;

  /// Alto del icono; sin él, el tamaño del SVG.
  final double? size;
  final Color? color;
  final Color? background;
  final bool badge;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return SvgPicture.asset(
      icon.asset,
      height: size,
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
      colorMapper: _FigmaColors(
        foreground: color ?? colors.textPrimary,
        background: background ?? colors.background,
        badge: badge,
      ),
    );
  }
}

@immutable
class _FigmaColors extends ColorMapper {
  const _FigmaColors({
    required this.foreground,
    required this.background,
    required this.badge,
  });

  final Color foreground;
  final Color background;
  final bool badge;

  static const Color _figmaWhite = Color(0xFFFAFAFA);
  static const Color _figmaDark = Color(0xFF202020);
  static const Color _figmaRed = Color(0xFFEB001B);

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) => switch (color) {
    _figmaWhite => foreground,
    _figmaDark => background,
    _figmaRed => badge ? color : const Color(0x00000000),
    _ => color,
  };

  @override
  bool operator ==(Object other) =>
      other is _FigmaColors &&
      other.foreground == foreground &&
      other.background == background &&
      other.badge == badge;

  @override
  int get hashCode => Object.hash(foreground, background, badge);
}
