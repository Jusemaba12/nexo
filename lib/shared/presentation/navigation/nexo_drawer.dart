import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nexo/features/account/presentation/providers/account/account_provider.dart';
import 'package:nexo/features/account/presentation/widgets/profile_photo.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/infrastructure/services/app_version.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';

/// Estado del `Scaffold` de las pestañas, para abrir el menú lateral desde
/// cualquier pantalla (cada pantalla tiene su propio `Scaffold`).
final GlobalKey<ScaffoldState> tabsScaffoldKey = GlobalKey<ScaffoldState>();

/// Botón del encabezado que abre el menú lateral.
class NexoMenuButton extends StatelessWidget {
  const NexoMenuButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    icon: const Icon(Icons.menu_rounded, size: NexoSizes.icon),
    tooltip: context.l10n.drawerOpen,
    onPressed: () => tabsScaffoldKey.currentState?.openDrawer(),
  );
}

/// Destino del menú: una rama de las pestañas.
typedef _Destination = ({
  int branch,
  IconData icon,
  IconData selectedIcon,
  String label,
});

/// Menú lateral de navegación: quién usa NEXO, las secciones (marca la
/// activa) y Ajustes aparte. Al elegir una opción se cierra y va a su
/// rama; nunca abre Ajustes por su cuenta.
class NexoDrawer extends ConsumerWidget {
  const NexoDrawer({super.key, required this.shell});

  final StatefulNavigationShell shell;

  /// Ramas de `TabsShellRoute`, en su orden.
  static const int homeBranch = 0;
  static const int activityBranch = 1;
  static const int intelligenceBranch = 2;
  static const int goalsBranch = 3;
  static const int settingsBranch = 4;

  void _go(BuildContext context, {required int branch}) {
    Navigator.of(context).pop();
    shell.goBranch(branch, initialLocation: branch == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final List<_Destination> primary = <_Destination>[
      (
        branch: homeBranch,
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
        label: l10n.tabHome,
      ),
      (
        branch: activityBranch,
        icon: Icons.receipt_long_outlined,
        selectedIcon: Icons.receipt_long_rounded,
        label: l10n.tabActivity,
      ),
      (
        branch: intelligenceBranch,
        icon: Icons.auto_awesome_outlined,
        selectedIcon: Icons.auto_awesome_rounded,
        label: l10n.tabIntelligence,
      ),
      (
        branch: goalsBranch,
        icon: Icons.flag_outlined,
        selectedIcon: Icons.flag_rounded,
        label: l10n.tabGoals,
      ),
    ];
    final String? version = ref.watch(appVersionProvider).value;
    return Drawer(
      backgroundColor: colors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(
          right: Radius.circular(NexoSizes.radiusCard),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            NexoSizes.blockGap,
            NexoSizes.gap,
            NexoSizes.blockGap,
            NexoSizes.gap,
          ),
          // Se desplaza en teléfonos bajos; si sobra alto, la versión queda
          // abajo.
          child: CustomScrollView(
            slivers: <Widget>[
              SliverFillRemaining(
                hasScrollBody: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          size: NexoSizes.icon,
                        ),
                        tooltip: MaterialLocalizations.of(context)
                            .closeButtonTooltip,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    _DrawerHeader(
                      onTap: () {
                        Navigator.of(context).pop();
                        const ProfileRoute().push<void>(context);
                      },
                    ),
                    const SizedBox(height: NexoSizes.blockGap * 1.5),
                    _SectionLabel(text: l10n.drawerSections),
                    for (final _Destination d in primary)
                      _DrawerItem(
                        icon: d.icon,
                        selectedIcon: d.selectedIcon,
                        label: d.label,
                        selected: shell.currentIndex == d.branch,
                        onTap: () => _go(context, branch: d.branch),
                      ),
                    // Préstamos no es una pestaña: se abre encima, con su
                    // propio botón para volver.
                    _DrawerItem(
                      icon: Icons.handshake_outlined,
                      selectedIcon: Icons.handshake_rounded,
                      label: l10n.loansTitle,
                      selected: false,
                      onTap: () {
                        Navigator.of(context).pop();
                        const LoansRoute().push<void>(context);
                      },
                    ),
                    const SizedBox(height: NexoSizes.gap),
                    Divider(color: colors.surface, height: NexoSizes.blockGap),
                    _DrawerItem(
                      icon: Icons.settings_outlined,
                      selectedIcon: Icons.settings_rounded,
                      label: l10n.tabSettings,
                      selected: shell.currentIndex == settingsBranch,
                      onTap: () => _go(context, branch: settingsBranch),
                    ),
                    const Spacer(),
                    Text(
                      version == null
                          ? l10n.appName
                          : l10n.drawerVersion(version),
                      style: NexoTypography.label.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Como en el Figma: foto grande centrada con un lápiz para editarla, el
/// nombre debajo y el correo. Todo lleva al perfil.
class _DrawerHeader extends ConsumerWidget {
  const _DrawerHeader({required this.onTap});

  final VoidCallback onTap;

  static const double _photo = 100;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    ref.watch(sessionChangesProvider);
    final String name =
        ref.watch(accountControllerProvider).value?.displayName ?? '';
    final String? email = ref.watch(authRepositoryProvider).email;
    return Semantics(
      button: true,
      label: l10n.drawerProfile,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(NexoSizes.radiusCard),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: NexoSizes.small),
          child: Column(
            children: <Widget>[
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  const ProfilePhoto(size: _photo),
                  PositionedDirectional(
                    start: -NexoSizes.small,
                    bottom: -NexoSizes.tight,
                    child: Container(
                      width: NexoSizes.actionButton,
                      height: NexoSizes.actionButton,
                      decoration: BoxDecoration(
                        color: colors.surfaceElevated,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colors.background,
                          width: NexoSizes.hairline,
                        ),
                      ),
                      child: Icon(
                        Icons.edit_outlined,
                        size: NexoSizes.iconSmall,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: NexoSizes.gap * 1.5),
              Text(
                name.isEmpty ? l10n.drawerNoName : name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: NexoTypography.cardTitle.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              if (email != null && email.isNotEmpty) ...<Widget>[
                const SizedBox(height: NexoSizes.tight),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: NexoTypography.label.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      left: NexoSizes.gap * 1.2,
      bottom: NexoSizes.gap * 0.6,
    ),
    child: Text(
      text,
      style: NexoTypography.label.copyWith(color: context.colors.textSecondary),
    ),
  );
}

/// Opción del menú; la activa va resaltada con el color principal.
class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    // Superficies neutras como en el Figma: la activa se distingue con el
    // fondo de lista, el icono en el color principal y el texto en negrita.
    final Color iconColor = selected ? colors.primary : colors.textPrimary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NexoSizes.hairline),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? colors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(NexoSizes.radiusList),
          child: InkWell(
            borderRadius: BorderRadius.circular(NexoSizes.radiusList),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: NexoSizes.gap * 1.2,
                vertical: NexoSizes.gap,
              ),
              child: Row(
                children: <Widget>[
                  Icon(selected ? selectedIcon : icon, color: iconColor),
                  const SizedBox(width: NexoSizes.gap * 1.4),
                  Expanded(
                    child: Text(
                      label,
                      style: NexoTypography.text.copyWith(
                        color: colors.textPrimary,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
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
