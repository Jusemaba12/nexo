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
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/failure_message.dart';
import 'package:nexo/shared/presentation/helpers/result_snack_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_text_edit_sheet.dart';

/// Cuenta (Ajustes y Perfil, NEXO 3), en lista agrupada: el nombre con el
/// que los ve el hogar (tocarlo lo cambia), el correo y «Desvincular este
/// teléfono» (cierra la cuenta aquí y lleva a entrar con el correo).
/// «Cerrar sesión» va al final de Ajustes. No se muestra en modo local.
class AccountSettings extends ConsumerWidget {
  const AccountSettings({super.key});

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
    return NexoGroupedList(
      children: <Widget>[
        NexoListRow(
          title: l10n.welcomeNameLabel,
          value: name.isEmpty ? l10n.householdMemberUnnamed : name,
          onTap: () => _editName(context, ref, current: name),
        ),
        NexoListRow(title: l10n.accountEmail, value: email),
        NexoListRow(
          title: l10n.unlinkDevice,
          subtitle: l10n.unlinkDeviceHelp,
          destructive: true,
          showChevron: false,
          onTap: () => _unlink(context, ref),
        ),
      ],
    );
  }
}
