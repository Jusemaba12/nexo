import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/account/domain/failures/account_failures.dart';
import 'package:nexo/features/account/presentation/providers/avatar/avatar_provider.dart';
import 'package:nexo/features/account/presentation/widgets/profile_photo.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/features/auth/presentation/widgets/account_settings.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/failure_message.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';
import 'package:nexo/shared/presentation/widgets/nexo_section_label.dart';

/// Perfil (NEXO 3): la foto con la que los ve el hogar y cómo cambiarla o
/// quitarla, y la cuenta (nombre, correo y desvincular) en listas
/// agrupadas. Se abre desde la tarjeta de perfil de Ajustes.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const double _photoSize = 120;

  Future<void> _change(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final Result<bool> result = await ref
        .read(avatarControllerProvider.notifier)
        .change();
    final String? message = switch (result) {
      Ok<bool>(value: true) => l10n.profilePhotoSaved,
      Ok<bool>() => null,
      Err<bool>(failure: InvalidImageFailure()) => l10n.profilePhotoInvalid,
      Err<bool>(:final Failure failure) => failureMessage(
        l10n: l10n,
        failure: failure,
        fallback: l10n.profilePhotoError,
      ),
    };
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final Result<void> result = await ref
        .read(avatarControllerProvider.notifier)
        .remove();
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok<void>() => l10n.profilePhotoRemoved,
          Err<void>(:final Failure failure) => failureMessage(
            l10n: l10n,
            failure: failure,
            fallback: l10n.profilePhotoError,
          ),
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    ref.watch(sessionChangesProvider);
    final bool hasAccount = ref.watch(authRepositoryProvider).email != null;
    final AsyncValue<Uint8List?> avatar = ref.watch(avatarControllerProvider);
    final bool hasPhoto = avatar.value != null;
    return NexoScaffold(
      header: NexoAppBar(
        leading: NexoHeaderButton(
          icon: LucideIcons.arrowLeft,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => context.pop(),
        ),
        center: const SizedBox.shrink(),
      ),
      children: <Widget>[
        NexoScreenHeader(
          title: l10n.profileTitle,
          subtitle: l10n.profileSubtitle,
        ),
        Column(
          children: <Widget>[
            const Center(
              child: ClipOval(child: ProfilePhoto(size: _photoSize)),
            ),
            if (avatar.hasError)
              Padding(
                padding: const EdgeInsets.only(top: NexoSizes.gap),
                child: Text(
                  l10n.profilePhotoLoadError,
                  textAlign: TextAlign.center,
                  style: NexoTypography.label.copyWith(color: colors.error),
                ),
              ),
          ],
        ),
        NexoGroupedList(
          children: <Widget>[
            NexoListRow(
              icon: LucideIcons.image,
              title: hasPhoto ? l10n.profilePhotoChange : l10n.profilePhotoAdd,
              onTap: avatar.isLoading ? null : () => _change(context, ref),
            ),
            if (hasPhoto)
              NexoListRow(
                title: l10n.profilePhotoRemove,
                destructive: true,
                showChevron: false,
                onTap: () => _remove(context, ref),
              ),
          ],
        ),
        if (hasAccount)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: NexoSizes.small,
            children: <Widget>[
              NexoSectionLabel(text: l10n.settingsAccount),
              const AccountSettings(),
            ],
          )
        else
          Text(
            l10n.profileLocal,
            style: NexoTypography.helper.copyWith(color: colors.textSecondary),
          ),
      ],
    );
  }
}
