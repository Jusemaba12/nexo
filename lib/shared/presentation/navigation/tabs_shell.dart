import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/transactions/presentation/widgets/quick_transaction_sheet.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_navigation.dart';
import 'package:nexo/shared/presentation/widgets/wide_frame.dart';

/// Las pestañas con la barra flotante: Inicio, Movimientos, Plan y Análisis
/// con el «+» de registrar en el centro. Ajustes sigue siendo una rama, pero
/// se abre desde la foto de Inicio (no hay menú lateral). `extendBody` deja
/// que el contenido pase por debajo de la barra; cada `NexoScaffold` reserva
/// su alto con `MediaQuery.padding`. En pantallas anchas, menú lateral.
class TabsShell extends StatelessWidget {
  const TabsShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  /// Rama de cada pestaña de la barra, en el orden en que se ve.
  static const List<int> _branches = <int>[0, 1, 3, 2];

  /// Desde este ancho (la web en un computador) la barra pasa a ser un menú
  /// lateral y el contenido se limita a [_maxContentWidth].
  static const double _wideFrom = WideFrame.maxWidth;
  static const double _maxContentWidth = 640;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    Widget line(IconData icon) =>
        Icon(icon, size: NexoSizes.lineIcon, color: colors.textPrimary);
    final int selectedIndex = _branches.indexOf(shell.currentIndex);
    // Tocar la pestaña activa vuelve a su pantalla raíz.
    void onSelected(int index) {
      final int branch = _branches[index];
      shell.goBranch(branch, initialLocation: branch == shell.currentIndex);
    }

    final NexoNavigationAction action = NexoNavigationAction(
      icon: LucideIcons.plus,
      label: l10n.homeAddTransaction,
      onPressed: () => showQuickTransactionSheet(context),
    );
    final List<NexoNavigationItem> items = <NexoNavigationItem>[
      NexoNavigationItem(icon: line(LucideIcons.house), label: l10n.tabHome),
      NexoNavigationItem(
        icon: line(LucideIcons.arrowRightLeft),
        label: l10n.tabActivity,
      ),
      NexoNavigationItem(icon: line(LucideIcons.target), label: l10n.tabPlan),
      NexoNavigationItem(
        icon: line(LucideIcons.chartLine),
        label: l10n.tabIntelligence,
      ),
    ];
    if (MediaQuery.sizeOf(context).width >= _wideFrom) {
      return Scaffold(
        body: Row(
          children: <Widget>[
            NexoSideNavigation(
              items: items,
              selectedIndex: selectedIndex,
              onSelected: onSelected,
              action: action,
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                  child: shell,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: shell,
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.only(bottom: NexoSizes.gap),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NexoSizes.gutter),
          child: NexoBottomNavigation(
            selectedIndex: selectedIndex,
            onSelected: onSelected,
            action: action,
            items: items,
          ),
        ),
      ),
    );
  }
}
