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
import 'package:nexo/features/sources/presentation/widgets/bank_email_widgets.dart';
import 'package:nexo/features/transactions/presentation/widgets/accounts_settings.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/nexo_drawer.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';

/// Ajustes: hogar, cuentas, preferencias, seguridad y cuenta. El resto (§5) se
/// añade con cada fase, sin opciones que todavía no hagan nada.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final Appearance appearance = ref.watch(appearanceControllerProvider);
    ref.watch(sessionChangesProvider);
    final bool hasHousehold =
        ref.watch(householdControllerProvider).value != null;
    final bool hasAccount = ref.watch(authRepositoryProvider).email != null;
    return NexoScaffold(
      header: Row(
        children: <Widget>[
          const NexoMenuButton(),
          Expanded(child: NexoScreenHeader(title: l10n.tabSettings)),
        ],
      ),
      children: <Widget>[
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
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => showAppearanceSheet(context),
            ),
          ),
        ),
        _Section(label: l10n.settingsSecurity, child: const SecuritySettings()),
        if (hasAccount)
          _Section(label: l10n.settingsAccount, child: const AccountSettings()),
        Text(
          l10n.settingsUpcoming,
          style: NexoTypography.listRow.copyWith(color: colors.textSecondary),
        ),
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
