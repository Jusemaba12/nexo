import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';

/// Una pestaña de la barra flotante.
class NexoNavigationItem {
  const NexoNavigationItem({required this.icon, required this.label});

  /// Icono de línea (Lucide), pintado en el color del texto.
  final Widget icon;

  /// Nombre de la pestaña, visible bajo el icono y para lectores de
  /// pantalla.
  final String label;
}

/// Acción principal en el centro de la barra (NEXO 2.0: registrar un
/// movimiento).
class NexoNavigationAction {
  const NexoNavigationAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;

  /// Etiqueta accesible y del mensaje al mantener pulsado.
  final String label;
  final VoidCallback onPressed;
}

/// Barra de navegación flotante (NEXO 2.0): cada pestaña con su icono y su
/// nombre debajo, la activa al 100 % y las demás al 55 % de opacidad, y la
/// [action] en lavanda en el centro. [selectedIndex] fuera de rango (por
/// ejemplo, en Ajustes, que se abre desde el menú) no marca ninguna.
class NexoBottomNavigation extends StatelessWidget {
  const NexoBottomNavigation({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.action,
  });

  final List<NexoNavigationItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final NexoNavigationAction? action;

  @override
  Widget build(BuildContext context) {
    final NexoNavigationAction? center = action;
    final BorderRadius radius = BorderRadius.circular(
      NexoSizes.radiusNavigation,
    );
    final int split = (items.length / 2).ceil();
    Widget tab(int index) => Expanded(
      child: _NavigationButton(
        item: items[index],
        selected: index == selectedIndex,
        onTap: () => onSelected(index),
      ),
    );
    final NexoColors colors = context.colors;
    // La barra flota sobre el contenido: la superficie de tarjeta con una
    // sombra muy suave, la única de la app, para que se separe al pasar el
    // contenido por debajo.
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: <BoxShadow>[
          BoxShadow(
            // Casi negro en los dos temas: en oscuro el color sobre la
            // acción principal, en claro el del texto, muy transparente.
            color: Theme.of(context).brightness == Brightness.dark
                ? colors.onPrimary.withValues(alpha: 0.6)
                : colors.textPrimary.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: colors.surface,
        elevation: 0,
        shadowColor: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: NexoSizes.navigationHeight,
          child: Row(
            children: <Widget>[
              for (int i = 0; i < split; i++) tab(i),
              if (center != null) _CenterAction(action: center),
              for (int i = split; i < items.length; i++) tab(i),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavigationButton extends StatelessWidget {
  const _NavigationButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final NexoNavigationItem item;
  final bool selected;
  final VoidCallback onTap;

  static const Duration _duration = Duration(milliseconds: 180);
  static const double _icon = 24;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return Semantics(
      selected: selected,
      button: true,
      label: item.label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: AnimatedOpacity(
          opacity: selected ? 1 : 0.55,
          duration: _duration,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              SizedBox.square(
                dimension: _icon,
                child: FittedBox(child: item.icon),
              ),
              const SizedBox(height: NexoSizes.tight),
              // Los nombres largos («Movimientos») se encogen un poco en
              // vez de cortarse.
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    item.label,
                    maxLines: 1,
                    style: NexoTypography.label.copyWith(
                      color: colors.textPrimary,
                      fontSize: 11,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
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

class _CenterAction extends StatelessWidget {
  const _CenterAction({required this.action});

  final NexoNavigationAction action;

  static const double _size = 50;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NexoSizes.tight),
      child: Semantics(
        button: true,
        label: action.label,
        excludeSemantics: true,
        child: Tooltip(
          message: action.label,
          excludeFromSemantics: true,
          child: Material(
            color: colors.avatarBackground,
            borderRadius: BorderRadius.circular(NexoSizes.radiusList),
            child: InkWell(
              onTap: action.onPressed,
              borderRadius: BorderRadius.circular(NexoSizes.radiusList),
              child: SizedBox.square(
                dimension: _size,
                child: Icon(action.icon, size: 26, color: colors.onAvatar),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Navegación lateral para pantallas anchas (la web en un computador): las
/// mismas pestañas que [NexoBottomNavigation], en columna con su nombre al
/// lado, y la [action] arriba como botón con texto.
class NexoSideNavigation extends StatelessWidget {
  const NexoSideNavigation({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.action,
  });

  final List<NexoNavigationItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final NexoNavigationAction? action;

  static const double width = 224;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final NexoNavigationAction? top = action;
    return Material(
      color: colors.surface,
      child: SafeArea(
        right: false,
        child: SizedBox(
          width: width,
          child: Padding(
            padding: const EdgeInsets.all(NexoSizes.gap),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (top != null) ...<Widget>[
                  FilledButton.icon(
                    onPressed: top.onPressed,
                    icon: Icon(top.icon),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(top.label, maxLines: 1),
                    ),
                  ),
                  const SizedBox(height: NexoSizes.blockGap),
                ],
                for (int i = 0; i < items.length; i++)
                  _SideButton(
                    item: items[i],
                    selected: i == selectedIndex,
                    onTap: () => onSelected(i),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SideButton extends StatelessWidget {
  const _SideButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final NexoNavigationItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final BorderRadius radius = BorderRadius.circular(NexoSizes.radiusList);
    return Padding(
      padding: const EdgeInsets.only(bottom: NexoSizes.tight),
      child: Semantics(
        selected: selected,
        button: true,
        label: item.label,
        excludeSemantics: true,
        child: Material(
          color: selected ? colors.surfaceElevated : Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Opacity(
              opacity: selected ? 1 : 0.7,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: NexoSizes.gap,
                  vertical: NexoSizes.gap,
                ),
                child: Row(
                  children: <Widget>[
                    SizedBox.square(
                      dimension: 22,
                      child: FittedBox(child: item.icon),
                    ),
                    const SizedBox(width: NexoSizes.gap),
                    Expanded(
                      child: Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: NexoTypography.listRow.copyWith(
                          color: colors.textPrimary,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
