import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/nexo_tab_header.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';

/// Ajustes (se abre desde la foto de Inicio): el perfil arriba; hogar,
/// cuentas, fuentes, preferencias, seguridad y cuenta; al final, cerrar
/// sesión y la versión.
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
          icon: FeatherIcons.arrowLeft,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => const HomeRoute().go(context),
        ),
      ),
      children: <Widget>[
        const SettingsProfileHeader(),
        if (hasHousehold)
          _Section(
            label: l10n.settingsHousehold,
            child: const HouseholdSettings(),
          ),
        if (hasHousehold)
          _Section(
            label: l10n.settingsAccounts,
            child: const AccountsSettings(),
          ),
        if (hasHousehold)
          _Section(
            label: l10n.settingsSources,
            child: const BankEmailSettings(),
          ),
        _Section(
          label: l10n.settingsPreferences,
          child: NexoCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              contentPadding: NexoSizes.tilePadding,
              leading: Icon(appearanceIcon(appearance)),
              title: Text(l10n.settingsAppearance),
              subtitle: Text(appearanceLabel(l10n, appearance)),
              trailing: const Icon(FeatherIcons.chevronRight),
              onTap: () => showAppearanceSheet(context),
            ),
          ),
        ),
        _Section(label: l10n.settingsSecurity, child: const SecuritySettings()),
        if (hasAccount)
          _Section(label: l10n.settingsAccount, child: const AccountSettings()),
        const SettingsFooter(),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Text(
        label,
        style: NexoTypography.label.copyWith(
          color: context.colors.textSecondary,
        ),
      ),
      const SizedBox(height: NexoSizes.gap),
      child,
    ],
  );
}
