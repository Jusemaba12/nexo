import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';

/// Ajustes, arriba: quién usa NEXO (foto, nombre y correo). Lleva al
/// perfil. Antes vivía en el menú lateral.
class SettingsProfileHeader extends ConsumerWidget {
  const SettingsProfileHeader({super.key});

  static const double _photo = 56;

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
      label: l10n.profileOpen,
      excludeSemantics: true,
      child: NexoCard(
        onTap: () => const ProfileRoute().push<void>(context),
        child: Row(
          children: <Widget>[
            const ProfilePhoto(size: _photo),
            const SizedBox(width: NexoSizes.gap),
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
                  const SizedBox(height: NexoSizes.hairline),
                  Text(
                    email == null || email.isEmpty ? l10n.profileOpen : email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: NexoTypography.listRow.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              FeatherIcons.chevronRight,
              size: NexoSizes.iconSmall + 2,
              color: colors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

/// Ajustes, al final: cerrar sesión (vuelve a pedir el PIN; solo con el
/// bloqueo activado y sin cuenta, que ya lo tiene en su sección) y la
/// versión de la app.
class SettingsFooter extends ConsumerWidget {
  const SettingsFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    ref.watch(sessionChangesProvider);
    // Con cuenta, «Cerrar sesión» ya está en la sección Cuenta.
    final bool hasAccount = ref.watch(authRepositoryProvider).email != null;
    final bool canLock =
        !hasAccount &&
        (ref.watch(appLockControllerProvider).value?.settings.enabled ?? false);
    final String? version = ref.watch(appVersionProvider).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (canLock) ...<Widget>[
          NexoCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              contentPadding: NexoSizes.tilePadding,
              leading: Icon(FeatherIcons.logOut, color: colors.error),
              title: Text(
                l10n.signOut,
                style: NexoTypography.text.copyWith(color: colors.error),
              ),
              onTap: () => ref.read(appLockControllerProvider.notifier).lock(),
            ),
          ),
          const SizedBox(height: NexoSizes.blockGap),
        ],
        Text(
          version == null ? l10n.appName : l10n.appVersionLabel(version),
          textAlign: TextAlign.center,
          style: NexoTypography.label.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }
}
