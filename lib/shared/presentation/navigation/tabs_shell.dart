import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexo/features/transactions/presentation/widgets/quick_transaction_sheet.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/nexo_drawer.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_navigation.dart';
import 'package:nexo/shared/presentation/widgets/nexo_figma_icon.dart';

/// Las pestañas con la barra flotante y el menú lateral (`NexoDrawer`).
/// La barra (NEXO 2.0) muestra Inicio, Movimientos, Plan y Análisis con el
/// «+» de registrar en el centro; Ajustes sigue siendo una rama, pero se
/// abre desde el menú. `extendBody` deja que el contenido pase por debajo de
/// la barra; cada `NexoScaffold` reserva su alto con `MediaQuery.padding`.
class TabsShell extends StatelessWidget {
  const TabsShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  /// Rama de cada pestaña de la barra, en el orden en que se ve.
  static const List<int> _branches = <int>[0, 1, 3, 2];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    Widget feather(IconData icon) =>
        Icon(icon, size: NexoSizes.featherIcon, color: colors.textPrimary);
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
            selectedIndex: _branches.indexOf(shell.currentIndex),
            // Tocar la pestaña activa vuelve a su pantalla raíz.
            onSelected: (int index) {
              final int branch = _branches[index];
              shell.goBranch(
                branch,
                initialLocation: branch == shell.currentIndex,
              );
            },
            action: NexoNavigationAction(
              icon: FeatherIcons.plus,
              label: l10n.homeAddTransaction,
              onPressed: () => showQuickTransactionSheet(context),
            ),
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
                icon: feather(FeatherIcons.target),
                label: l10n.tabPlan,
              ),
              NexoNavigationItem(
                icon: const NexoFigmaIconView(icon: NexoFigmaIcon.navPie),
                label: l10n.tabIntelligence,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
