import 'dart:typed_data';

import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';

/// Perfil: la foto y el nombre con los que los ve el hogar, el correo y la
/// sesión. Se abre desde el encabezado del menú lateral o tocando la foto
/// en Inicio.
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
          icon: FeatherIcons.arrowLeft,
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
            const ProfilePhoto(size: _photoSize),
            const SizedBox(height: NexoSizes.gap * 1.5),
            if (avatar.hasError)
              Padding(
                padding: const EdgeInsets.only(bottom: NexoSizes.gap),
                child: Text(
                  l10n.profilePhotoLoadError,
                  textAlign: TextAlign.center,
                  style: NexoTypography.label.copyWith(color: colors.error),
                ),
              ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: NexoSizes.gap,
              runSpacing: NexoSizes.gap,
              children: <Widget>[
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                  onPressed: avatar.isLoading
                      ? null
                      : () => _change(context, ref),
                  icon: const Icon(FeatherIcons.image),
                  label: Text(
                    hasPhoto ? l10n.profilePhotoChange : l10n.profilePhotoAdd,
                  ),
                ),
                if (hasPhoto)
                  TextButton.icon(
                    onPressed: () => _remove(context, ref),
                    icon: const Icon(FeatherIcons.trash2),
                    label: Text(l10n.profilePhotoRemove),
                  ),
              ],
            ),
          ],
        ),
        if (hasAccount)
          const AccountSettings()
        else
          Text(
            l10n.profileLocal,
            style: NexoTypography.text.copyWith(color: colors.textSecondary),
          ),
      ],
    );
  }
}
