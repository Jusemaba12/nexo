import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';

/// Lista agrupada (NEXO 3): una sola tarjeta por grupo con un separador
/// interior entre filas; nunca una tarjeta por fila. El separador empieza
/// después del icono si la fila lo tiene, para que el ojo siga los títulos.
class NexoGroupedList extends StatelessWidget {
  const NexoGroupedList({super.key, required this.children});

  final List<Widget> children;

  /// Sangría del separador: el relleno de la fila, más el icono en caja y
  /// su espacio si la fila de arriba lleva icono.
  static double dividerIndent(Widget above) => switch (above) {
    NexoListRow(icon: IconData()) || NexoIconLeading() =>
      NexoSizes.cardPadding + NexoIconBox.size + NexoSizes.gap,
    _ => NexoSizes.cardPadding,
  };

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return Material(
      color: colors.surface,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(NexoSizes.radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final (int i, Widget child) in children.indexed) ...<Widget>[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                // Antes de «Añadir…» el separador va de borde a borde.
                indent: child is NexoAddRow
                    ? NexoSizes.cardPadding
                    : dividerIndent(children[i - 1]),
                color: colors.divider,
              ),
            child,
          ],
        ],
      ),
    );
  }
}

/// Icono de línea dentro de una caja redondeada, al inicio de una fila.
/// [color] y [background] cambian el tono (por ejemplo, verde suave para
/// un ingreso); por defecto, el texto sobre la superficie de control.
class NexoIconBox extends StatelessWidget {
  const NexoIconBox({
    super.key,
    required this.icon,
    this.color,
    this.background,
  });

  final IconData icon;
  final Color? color;
  final Color? background;

  static const double size = 36;
  static const double _glyph = 18;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? colors.surfaceElevated,
        borderRadius: BorderRadius.circular(NexoSizes.radiusAvatar),
      ),
      child: Icon(icon, size: _glyph, color: color ?? colors.textPrimary),
    );
  }
}

/// Fila de una [NexoGroupedList]: icono en caja opcional, título, ayuda
/// opcional debajo y, a la derecha, un valor en texto, un [trailing] propio
/// o la flecha si se puede tocar. Con [destructive], el título va en rojo
/// (por ejemplo, «Cerrar sesión»).
class NexoListRow extends StatelessWidget {
  const NexoListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.iconBackground,
    this.iconBadge,
    this.value,
    this.valueColor,
    this.trailing,
    this.onTap,
    this.showChevron,
    this.destructive = false,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color? iconColor;
  final Color? iconBackground;

  /// Marca pequeña sobre la esquina del icono (la del banco de la cuenta
  /// de un movimiento). Decorativa: lo que dice va también en el texto.
  final Widget? iconBadge;

  /// Texto a la derecha, como «2 miembros» o un importe.
  final String? value;
  final Color? valueColor;

  /// Contenido propio a la derecha; va después de [value].
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Muestra la flecha. Por defecto, solo si la fila se puede tocar y no
  /// lleva [trailing].
  final bool? showChevron;
  final bool destructive;

  static const double _minHeight = 52;

  /// Parte del ancho de la pantalla que puede ocupar [value].
  static const double _maxValueShare = 0.45;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final IconData? glyph = icon;
    final String? help = subtitle;
    final String? text = value;
    final bool chevron = showChevron ?? (onTap != null && trailing == null);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _minHeight),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: NexoSizes.cardPadding,
            vertical: glyph == null ? 14 : NexoSizes.gap,
          ),
          child: Row(
            children: <Widget>[
              if (glyph != null) ...<Widget>[
                Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    NexoIconBox(
                      icon: glyph,
                      color: iconColor,
                      background: iconBackground,
                    ),
                    if (iconBadge case final Widget badge?)
                      PositionedDirectional(
                        end: -4,
                        bottom: -4,
                        child: ExcludeSemantics(child: badge),
                      ),
                  ],
                ),
                const SizedBox(width: NexoSizes.gap),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      title,
                      style: NexoTypography.listRow.copyWith(
                        fontWeight: glyph == null && !destructive
                            ? FontWeight.w400
                            : FontWeight.w600,
                        color: destructive ? colors.error : colors.textPrimary,
                      ),
                    ),
                    if (help != null)
                      Text(
                        help,
                        style: NexoTypography.helper.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              if (text != null) ...<Widget>[
                const SizedBox(width: NexoSizes.gap),
                // Un valor largo (un correo) se corta antes que el título.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * _maxValueShare,
                  ),
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: NexoTypography.listRow.copyWith(
                      fontSize: 14,
                      color: valueColor ?? colors.textSecondary,
                    ),
                  ),
                ),
              ],
              if (trailing case final Widget trailing?) ...<Widget>[
                const SizedBox(width: NexoSizes.gap),
                trailing,
              ],
              if (chevron) ...<Widget>[
                const SizedBox(width: NexoSizes.small),
                Icon(
                  LucideIcons.chevronRight,
                  size: NexoSizes.iconSmall,
                  color: colors.textSecondary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Última fila de una lista agrupada para crear otro elemento («Añadir
/// presupuesto»): el «+» y el texto en el acento.
class NexoAddRow extends StatelessWidget {
  const NexoAddRow({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 50),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: NexoSizes.cardPadding,
            vertical: 14,
          ),
          child: Row(
            children: <Widget>[
              Icon(LucideIcons.plus, size: 18, color: colors.secondary),
              const SizedBox(width: NexoSizes.gap),
              Expanded(
                child: Text(
                  label,
                  style: NexoTypography.listRow.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.secondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Marca una fila propia que empieza con un icono en caja, para que el
/// separador de una [NexoGroupedList] empiece después del icono.
abstract interface class NexoIconLeading {}
