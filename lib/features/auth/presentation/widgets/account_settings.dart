import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/auth/application/use_cases/sign_out_use_case.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/result_snack_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';

/// Ajustes → Cuenta: con qué correo se entró y cerrar la sesión. No se
/// muestra en modo local.
class AccountSettings extends ConsumerWidget {
  const AccountSettings({super.key});

  static const EdgeInsets _tilePadding = EdgeInsets.symmetric(
    horizontal: NexoSizes.cardPadding,
    vertical: 4,
  );

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.signOutConfirmTitle),
        content: Text(l10n.signOutConfirmMessage),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.signOut),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    showResultSnackBar(
      messenger: messenger,
      l10n: l10n,
      result: await ref.read(signOutUseCaseProvider).call(),
      fallback: l10n.genericError,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    ref.watch(sessionChangesProvider);
    final String? email = ref.watch(authRepositoryProvider).email;
    if (email == null) return const SizedBox.shrink();
    return NexoCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          ListTile(
            contentPadding: _tilePadding,
            leading: const Icon(Icons.alternate_email_rounded),
            title: Text(l10n.accountEmail),
            subtitle: Text(email),
          ),
          ListTile(
            contentPadding: _tilePadding,
            leading: const Icon(Icons.logout_rounded),
            title: Text(l10n.signOut),
            onTap: () => _signOut(context, ref),
          ),
        ],
      ),
    );
  }
}
