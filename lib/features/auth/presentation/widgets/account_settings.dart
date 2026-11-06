import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/account/domain/entities/account_profile.dart';
import 'package:nexo/features/account/domain/failures/account_failures.dart';
import 'package:nexo/features/account/domain/services/display_name.dart';
import 'package:nexo/features/account/presentation/providers/account/account_provider.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/features/auth/presentation/providers/app_lock/app_lock_provider.dart';
import 'package:nexo/features/household/presentation/providers/household/household_provider.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/failure_message.dart';
import 'package:nexo/shared/presentation/helpers/result_snack_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_text_edit_sheet.dart';

/// Ajustes → Cuenta: el nombre con el que los ve el hogar, el correo,
/// «Cerrar sesión» (vuelve a pedir el PIN) y «Desvincular este teléfono»
/// (cierra la cuenta aquí y lleva a entrar con el correo). No se muestra en
/// modo local.
class AccountSettings extends ConsumerWidget {
  const AccountSettings({super.key});

  static const EdgeInsets _tilePadding = EdgeInsets.symmetric(
    horizontal: NexoSizes.cardPadding,
    vertical: 4,
  );

  Future<void> _editName(
    BuildContext context,
    WidgetRef ref, {
    required String current,
  }) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool saved = await showTextEditSheet(
      context: context,
      title: l10n.accountNameEdit,
      label: l10n.welcomeNameLabel,
      initialValue: current,
      maxLength: displayNameMaxLength,
      emptyMessage: l10n.welcomeNameRequired,
      onSave: (String name) async {
        final Result<void> result = await ref
            .read(accountControllerProvider.notifier)
            .updateDisplayName(name);
        return switch (result) {
          Ok<void>() => null,
          Err<void>(failure: InvalidDisplayNameFailure()) =>
            l10n.welcomeNameRequired,
          Err<void>(:final Failure failure) => failureMessage(
            l10n: l10n,
            failure: failure,
            fallback: l10n.saveError,
          ),
        };
      },
    );
    if (!saved) return;
    // Para ver el nombre nuevo en la lista de miembros.
    await ref.read(householdControllerProvider.notifier).refresh();
    messenger.showSnackBar(SnackBar(content: Text(l10n.accountNameSaved)));
  }

  Future<void> _unlink(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.unlinkConfirmTitle),
        content: Text(l10n.unlinkConfirmMessage),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.unlinkAction),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    showResultSnackBar(
      messenger: messenger,
      l10n: l10n,
      result: await ref.read(appLockControllerProvider.notifier).unlink(),
      fallback: l10n.genericError,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    ref.watch(sessionChangesProvider);
    final String? email = ref.watch(authRepositoryProvider).email;
    if (email == null) return const SizedBox.shrink();
    final AccountProfile? profile = ref.watch(accountControllerProvider).value;
    final String name = profile?.displayName ?? '';
    return NexoCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          ListTile(
            contentPadding: _tilePadding,
            leading: const Icon(Icons.badge_outlined),
            title: Text(l10n.welcomeNameLabel),
            subtitle: Text(name.isEmpty ? l10n.householdMemberUnnamed : name),
            trailing: Icon(
              Icons.edit_outlined,
              semanticLabel: l10n.accountNameEdit,
            ),
            onTap: () => _editName(context, ref, current: name),
          ),
          ListTile(
            contentPadding: _tilePadding,
            leading: const Icon(Icons.alternate_email_rounded),
            title: Text(l10n.accountEmail),
            subtitle: Text(email),
          ),
          ListTile(
            contentPadding: _tilePadding,
            leading: const Icon(Icons.lock_clock_outlined),
            title: Text(l10n.signOut),
            subtitle: Text(l10n.signOutHelp),
            onTap: () => ref.read(appLockControllerProvider.notifier).lock(),
          ),
          ListTile(
            contentPadding: _tilePadding,
            leading: const Icon(Icons.logout_rounded),
            title: Text(l10n.unlinkDevice),
            subtitle: Text(l10n.unlinkDeviceHelp),
            onTap: () => _unlink(context, ref),
          ),
        ],
      ),
    );
  }
}
