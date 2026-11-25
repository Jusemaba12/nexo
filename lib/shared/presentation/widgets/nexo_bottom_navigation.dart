import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';

/// Una pestaña de la barra flotante.
class NexoNavigationItem {
  const NexoNavigationItem({required this.icon, required this.label});

  /// Icono del Figma (o Feather), pintado en el color del texto.
  final Widget icon;

  /// Nombre de la pestaña para lectores de pantalla y la pulsación larga.
  final String label;
}

/// Barra de navegación flotante del Figma: 80 de alto, radio 20, ancho del
/// contenido e iconos de 40; la pestaña activa al 100 % y las demás al 50 %
/// de opacidad, sin más marcas.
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
          child: Center(
            child: AnimatedOpacity(
              opacity: selected ? 1 : 0.5,
              duration: _duration,
              child: SizedBox.square(
                dimension: NexoSizes.navigationIcon,
                child: Center(child: item.icon),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
