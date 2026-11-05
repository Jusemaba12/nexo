import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';

/// Una pestaña de la barra flotante.
class NexoNavigationItem {
  const NexoNavigationItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;

  /// Nombre de la pestaña para lectores de pantalla y la pulsación larga.
  final String label;
}

/// Barra de navegación flotante del Figma: 80 de alto, radio 20, ancho del
/// contenido e iconos de 30; las pestañas inactivas al 50 % de opacidad y la
/// activa con un punto del color principal.
class NexoBottomNavigation extends StatelessWidget {
  const NexoBottomNavigation({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<NexoNavigationItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surfaceElevated,
    borderRadius: BorderRadius.circular(NexoSizes.radiusNavigation),
    clipBehavior: Clip.antiAlias,
    child: SizedBox(
      height: NexoSizes.navigationHeight,
      child: Row(
        children: <Widget>[
          for (final (int index, NexoNavigationItem item) in items.indexed)
            Expanded(
              child: _NavigationButton(
                item: item,
                selected: index == selectedIndex,
                onTap: () => onSelected(index),
              ),
            ),
        ],
      ),
    ),
  );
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

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return Semantics(
      selected: selected,
      button: true,
      label: item.label,
      excludeSemantics: true,
      child: Tooltip(
        message: item.label,
        excludeFromSemantics: true,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              AnimatedOpacity(
                opacity: selected ? 1 : 0.5,
                duration: _duration,
                child: Icon(
                  selected ? item.selectedIcon : item.icon,
                  size: NexoSizes.icon,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              AnimatedContainer(
                duration: _duration,
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? colors.primary : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
