import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/nexo_drawer.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_navigation.dart';
import 'package:nexo/shared/presentation/widgets/nexo_figma_icon.dart';

/// Las cinco pestañas con la barra flotante y el menú lateral
/// (`NexoDrawer`). `extendBody` deja que el contenido pase por debajo de la
/// barra; cada `NexoScaffold` reserva su alto con `MediaQuery.padding`.
class TabsShell extends StatelessWidget {
  const TabsShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    return Scaffold(
      key: tabsScaffoldKey,
      drawer: NexoDrawer(shell: shell),
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: shell,
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.only(bottom: NexoSizes.gap),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NexoSizes.gutter),
          child: NexoBottomNavigation(
            selectedIndex: shell.currentIndex,
            // Tocar la pestaña activa vuelve a su pantalla raíz.
            onSelected: (int index) => shell.goBranch(
              index,
              initialLocation: index == shell.currentIndex,
            ),
            // Iconos del Figma: cuadrícula (Inicio), tarjetas (Actividad) y
            // gráfico circular (Inteligencia); Metas y Ajustes con Feather,
            // la misma familia.
            items: <NexoNavigationItem>[
              NexoNavigationItem(
                icon: const NexoFigmaIconView(icon: NexoFigmaIcon.navGrid),
                label: l10n.tabHome,
              ),
              NexoNavigationItem(
                icon: const NexoFigmaIconView(icon: NexoFigmaIcon.navCards),
                label: l10n.tabActivity,
              ),
              NexoNavigationItem(
                icon: const NexoFigmaIconView(icon: NexoFigmaIcon.navPie),
                label: l10n.tabIntelligence,
              ),
              NexoNavigationItem(
                icon: Icon(
                  FeatherIcons.target,
                  size: NexoSizes.featherIcon + NexoSizes.tight,
                  color: colors.textPrimary,
                ),
                label: l10n.tabGoals,
              ),
              NexoNavigationItem(
                icon: Icon(
                  FeatherIcons.settings,
                  size: NexoSizes.featherIcon + NexoSizes.tight,
                  color: colors.textPrimary,
                ),
                label: l10n.tabSettings,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
