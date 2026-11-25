import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/nexo_drawer.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_navigation.dart';

/// Las cinco pestañas con la barra flotante y el menú lateral
/// (`NexoDrawer`). `extendBody` deja que el contenido pase por debajo de la
/// barra; cada `NexoScaffold` reserva su alto con `MediaQuery.padding`.
class TabsShell extends StatelessWidget {
  const TabsShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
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
            items: <NexoNavigationItem>[
              NexoNavigationItem(
                icon: Icons.home_outlined,
                selectedIcon: Icons.home_rounded,
                label: l10n.tabHome,
              ),
              NexoNavigationItem(
                icon: Icons.receipt_long_outlined,
                selectedIcon: Icons.receipt_long_rounded,
                label: l10n.tabActivity,
              ),
              NexoNavigationItem(
                icon: Icons.auto_awesome_outlined,
                selectedIcon: Icons.auto_awesome_rounded,
                label: l10n.tabIntelligence,
              ),
              NexoNavigationItem(
                icon: Icons.flag_outlined,
                selectedIcon: Icons.flag_rounded,
                label: l10n.tabGoals,
              ),
              NexoNavigationItem(
                icon: Icons.settings_outlined,
                selectedIcon: Icons.settings_rounded,
                label: l10n.tabSettings,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
