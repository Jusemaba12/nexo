import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';

/// Píldora (NEXO 3): sirve para filtrar o elegir (Todos, Gastos,
/// Categoría). La elegida va en lavanda con texto oscuro; las demás sobre
/// la superficie de control. Con [trailingIcon], una flecha si abre un
/// selector. Se ve de 34 de alto, pero se puede tocar en 44.
class NexoPill extends StatelessWidget {
  const NexoPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.trailingIcon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? trailingIcon;

  static const double height = 34;
  static const double _touchHeight = 44;
  static const double _icon = 14;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final Color fg = selected ? colors.onAvatar : colors.textPrimary;
    final IconData? trailing = trailingIcon;
    // Un solo nodo con nombre, estado y acción: dentro hay dos gestos (la
    // zona de 44 y el efecto de la píldora) que si no se anuncian por
    // separado y sin nombre.
    return Semantics(
      container: true,
      selected: selected,
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: _touchHeight,
          child: Center(
            child: Material(
              color: selected
                  ? colors.avatarBackground
                  : colors.surfaceElevated,
              shape: const StadiumBorder(),
              child: InkWell(
                onTap: onTap,
                customBorder: const StadiumBorder(),
                child: Container(
                  height: height,
                  padding: EdgeInsetsDirectional.only(
                    start: 14,
                    end: trailing == null ? 14 : 12,
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        label,
                        style: NexoTypography.label.copyWith(
                          fontSize: 13,
                          color: fg,
                        ),
                      ),
                      if (trailing != null) ...<Widget>[
                        const SizedBox(width: 4),
                        Icon(trailing, size: _icon, color: fg),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
