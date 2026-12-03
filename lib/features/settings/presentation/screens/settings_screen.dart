import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/features/auth/presentation/widgets/account_settings.dart';
import 'package:nexo/features/auth/presentation/widgets/security_settings.dart';
import 'package:nexo/features/household/presentation/providers/household/household_provider.dart';
import 'package:nexo/features/household/presentation/widgets/household_settings.dart';
import 'package:nexo/features/settings/domain/entities/appearance.dart';
import 'package:nexo/features/settings/presentation/helpers/appearance_helpers.dart';
import 'package:nexo/features/settings/presentation/providers/appearance/appearance_provider.dart';
import 'package:nexo/features/settings/presentation/widgets/appearance_sheet.dart';
import 'package:nexo/features/settings/presentation/widgets/settings_profile.dart';
import 'package:nexo/features/sources/presentation/widgets/bank_email_widgets.dart';
import 'package:nexo/features/transactions/presentation/widgets/accounts_settings.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/nexo_tab_header.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';
import 'package:nexo/shared/presentation/widgets/nexo_section_label.dart';

/// Ajustes (NEXO 3; se abre desde los avatares de Inicio): el perfil
/// arriba; los grupos Hogar, Dinero, App y, con cuenta, Cuenta, en listas
/// agrupadas; al final, «Cerrar sesión» y la versión.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final Appearance appearance = ref.watch(appearanceControllerProvider);
    ref.watch(sessionChangesProvider);
    final bool hasHousehold =
        ref.watch(householdControllerProvider).value != null;
    final bool hasAccount = ref.watch(authRepositoryProvider).email != null;
    return NexoScaffold(
      header: NexoTabHeader(
        title: l10n.tabSettings,
        // Ajustes se abre desde la foto de Inicio: la flecha vuelve allí.
        leading: NexoHeaderButton(
          icon: LucideIcons.arrowLeft,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => const HomeRoute().go(context),
        ),
      ),
      children: <Widget>[
        const SettingsProfileHeader(),
        if (hasHousehold)
          _Section(
            label: l10n.settingsHousehold,
            children: const <Widget>[HouseholdSettings()],
          ),
        if (hasHousehold)
          _Section(
            label: l10n.settingsMoney,
            children: const <Widget>[AccountsSettings(), BankEmailSettings()],
          ),
        _Section(
          label: l10n.settingsApp,
          children: <Widget>[
            SecuritySettings(
              leading: <Widget>[
                NexoListRow(
                  title: l10n.settingsAppearance,
                  value: appearanceLabel(l10n, appearance),
                  onTap: () => showAppearanceSheet(context),
                ),
              ],
            ),
          ],
        ),
        if (hasAccount)
          _Section(
            label: l10n.settingsAccount,
            children: const <Widget>[AccountSettings()],
          ),
        const SettingsFooter(),
      ],
    );
  }
}

/// Un grupo de Ajustes: la etiqueta en mayúsculas y sus tarjetas.
class _Section extends StatelessWidget {
  const _Section({required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: NexoSizes.small,
    children: <Widget>[
      NexoSectionLabel(text: label),
      ...children,
    ],
  );
}
