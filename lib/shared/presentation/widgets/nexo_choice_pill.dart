import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';

/// Opción en píldora (NEXO 2.0): lavanda la elegida y gris las demás.
/// Lleva un icono o un [leading] (por ejemplo, la marca de un banco) y,
/// con [onClear], una x para quitarla.
class NexoChoicePill extends StatelessWidget {
  const NexoChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.leading,
    this.trailingIcon,
    this.onClear,
    this.clearTooltip,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final Widget? leading;

  /// Icono al final (por ejemplo, una flecha si abre un selector).
  final IconData? trailingIcon;

  /// Si no es nulo, la píldora muestra una x que llama a esto.
  final VoidCallback? onClear;
  final String? clearTooltip;

  static const double _height = 44;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final Color fg = selected ? colors.onAvatar : colors.textPrimary;
    final IconData? glyph = icon;
    final Widget? lead = leading;
    final IconData? trailing = trailingIcon;
    final VoidCallback? clear = onClear;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? colors.avatarBackground : colors.surfaceElevated,
        borderRadius: BorderRadius.circular(NexoSizes.radiusList),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(NexoSizes.radiusList),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _height),
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: 14,
                end: clear == null ? 14 : 4,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (lead != null) ...<Widget>[
                    lead,
                    const SizedBox(width: NexoSizes.small),
                  ] else if (glyph != null) ...<Widget>[
                    Icon(glyph, size: NexoSizes.iconSmall, color: fg),
                    const SizedBox(width: NexoSizes.small),
                  ],
                  Text(
                    label,
                    style: NexoTypography.label.copyWith(
                      color: fg,
                      fontSize: 13,
                    ),
                  ),
                  if (trailing != null) ...<Widget>[
                    const SizedBox(width: NexoSizes.tight),
                    Icon(trailing, size: NexoSizes.iconSmall, color: fg),
                  ],
                  if (clear != null)
                    IconButton(
                      tooltip: clearTooltip,
                      onPressed: clear,
                      visualDensity: VisualDensity.compact,
                      icon: Icon(LucideIcons.x, size: 16, color: fg),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fila de píldoras que se desliza de lado.
class NexoChoiceRow extends StatelessWidget {
  const NexoChoiceRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    child: Row(
      children: <Widget>[
        for (final (int i, Widget child) in children.indexed) ...<Widget>[
          if (i > 0) const SizedBox(width: NexoSizes.small),
          child,
        ],
      ],
    ),
  );
}
