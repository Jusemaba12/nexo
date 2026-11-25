import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nexo/features/account/presentation/providers/account/account_provider.dart';
import 'package:nexo/features/account/presentation/widgets/profile_photo.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/features/auth/presentation/providers/app_lock/app_lock_provider.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/infrastructure/services/app_version.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_figma_icon.dart';

/// Estado del `Scaffold` de las pestañas, para abrir el menú lateral desde
/// cualquier pantalla (cada pantalla tiene su propio `Scaffold`).
final GlobalKey<ScaffoldState> tabsScaffoldKey = GlobalKey<ScaffoldState>();

/// Botón del encabezado que abre el menú lateral.
class NexoMenuButton extends StatelessWidget {
  const NexoMenuButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    icon: const NexoFigmaIconView(
      icon: NexoFigmaIcon.burger,
      size: NexoSizes.icon * 0.75,
    ),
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
    final bool canLock =
        ref.watch(appLockControllerProvider).value?.settings.enabled ?? false;
    final List<_Destination> primary = <_Destination>[
      (
        branch: homeBranch,
        icon: FeatherIcons.grid,
        selectedIcon: FeatherIcons.grid,
        label: l10n.tabHome,
      ),
      (
        branch: activityBranch,
        icon: FeatherIcons.creditCard,
        selectedIcon: FeatherIcons.creditCard,
        label: l10n.tabActivity,
      ),
      (
        branch: intelligenceBranch,
        icon: FeatherIcons.pieChart,
        selectedIcon: FeatherIcons.pieChart,
        label: l10n.tabIntelligence,
      ),
      (
        branch: goalsBranch,
        icon: FeatherIcons.target,
        selectedIcon: FeatherIcons.target,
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
                        icon: const Icon(FeatherIcons.x, size: NexoSizes.icon),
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
                      icon: FeatherIcons.users,
                      selectedIcon: FeatherIcons.users,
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
                      icon: FeatherIcons.settings,
                      selectedIcon: FeatherIcons.settings,
                      label: l10n.tabSettings,
                      selected: shell.currentIndex == settingsBranch,
                      onTap: () => _go(context, branch: settingsBranch),
                    ),
                    // Cerrar sesión vuelve a pedir el PIN; solo tiene
                    // sentido si el bloqueo está activado.
                    if (canLock)
                      _DrawerItem(
                        icon: FeatherIcons.logOut,
                        selectedIcon: FeatherIcons.logOut,
                        label: l10n.signOut,
                        selected: false,
                        onTap: () {
                          Navigator.of(context).pop();
                          ref.read(appLockControllerProvider.notifier).lock();
                        },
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
                        FeatherIcons.edit2,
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

/// Opción del menú como en el Figma: icono Feather de 24 y texto Open Sans
/// de 16 en gris claro, sin fondo. La activa va en blanco y en negrita.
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

  /// Filas del Figma: una cada 50.
  static const double _rowHeight = 50;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final Color color = selected ? colors.textPrimary : colors.textSecondary;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(NexoSizes.radiusList),
        onTap: onTap,
        child: SizedBox(
          height: _rowHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: NexoSizes.small),
            child: Row(
              children: <Widget>[
                Icon(
                  selected ? selectedIcon : icon,
                  size: NexoSizes.featherIcon,
                  color: color,
                ),
                const SizedBox(width: NexoSizes.blockGap),
                Expanded(
                  child: Text(
                    label,
                    style: NexoTypography.text.copyWith(
                      color: color,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
