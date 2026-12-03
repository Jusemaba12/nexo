import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/account/presentation/providers/account/account_provider.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/features/auth/presentation/providers/app_lock/app_lock_provider.dart';
import 'package:nexo/features/household/presentation/widgets/household_avatars.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/infrastructure/services/app_version.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';

/// Ajustes, arriba (NEXO 3): los avatares del hogar, su nombre y «Nombre,
/// foto y correo». Lleva al perfil.
class SettingsProfileHeader extends ConsumerWidget {
  const SettingsProfileHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final String name =
        ref.watch(accountControllerProvider).value?.displayName ?? '';
    return Semantics(
      button: true,
      label: l10n.profileOpen,
      excludeSemantics: true,
      child: NexoCard(
        onTap: () => const ProfileRoute().push<void>(context),
        child: Row(
          children: <Widget>[
            HouseholdAvatars(
              ringColor: colors.surface,
              size: 48,
              partnerSize: 40,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    name.isEmpty ? l10n.profileNoName : name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: NexoTypography.cardTitle.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  Text(
                    l10n.profileCardHelp,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: NexoTypography.helper.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              LucideIcons.chevronRight,
              size: NexoSizes.iconSmall,
              color: colors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

/// Ajustes, al final (NEXO 3): «Cerrar sesión» en rojo, que vuelve a pedir
/// el PIN (con cuenta, o sin cuenta con el bloqueo activado), y la versión
/// de la app.
class SettingsFooter extends ConsumerWidget {
  const SettingsFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    ref.watch(sessionChangesProvider);
    final bool hasAccount = ref.watch(authRepositoryProvider).email != null;
    final bool canLock =
        hasAccount ||
        (ref.watch(appLockControllerProvider).value?.settings.enabled ?? false);
    final String? version = ref.watch(appVersionProvider).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NexoSizes.blockGap,
      children: <Widget>[
        if (canLock)
          NexoGroupedList(
            children: <Widget>[
              NexoListRow(
                title: l10n.signOut,
                destructive: true,
                showChevron: false,
                onTap: () =>
                    ref.read(appLockControllerProvider.notifier).lock(),
              ),
            ],
          ),
        Text(
          version == null ? l10n.appName : l10n.appVersionLabel(version),
          textAlign: TextAlign.center,
          style: NexoTypography.label.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }
}
