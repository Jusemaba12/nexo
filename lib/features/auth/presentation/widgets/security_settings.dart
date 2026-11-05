import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/auth/domain/entities/biometric_kind.dart';
import 'package:nexo/features/auth/presentation/helpers/lock_helpers.dart';
import 'package:nexo/features/auth/presentation/providers/app_lock/app_lock_provider.dart';
import 'package:nexo/features/auth/presentation/providers/app_lock/app_lock_state.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';

/// Ajustes → Seguridad: activar el PIN y, con él, la huella o el rostro,
/// cambiarlo o quitarlo.
class SecuritySettings extends ConsumerWidget {
  const SecuritySettings({super.key});

  static const EdgeInsets _tilePadding = EdgeInsets.symmetric(
    horizontal: NexoSizes.cardPadding,
    vertical: 4,
  );

  Future<void> _toggleBiometrics(
    BuildContext context,
    WidgetRef ref, {
    required bool enabled,
  }) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final Result<void> result = await ref
        .read(appLockControllerProvider.notifier)
        .setBiometrics(
          enabled: enabled,
          reason: l10n.lockBiometricEnableReason,
        );
    if (result case Err<void>(:final Failure failure)) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            lockFailureMessage(
              l10n,
              failure: failure,
              now: ref.read(clockProvider)(),
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final AppLockState? lock = ref.watch(appLockControllerProvider).value;
    if (lock == null) return const SizedBox.shrink();
    final bool enabled = lock.settings.enabled;
    final BiometricKind? kind = lock.biometricKind;
    return NexoCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          ListTile(
            contentPadding: _tilePadding,
            leading: const Icon(Icons.lock_outline_rounded),
            title: Text(l10n.settingsPinLock),
            subtitle: Text(
              enabled ? l10n.settingsPinLockOn : l10n.settingsPinLockOff,
            ),
            trailing: enabled ? null : const Icon(Icons.chevron_right_rounded),
            onTap: enabled ? null : () => const PinCreateRoute().push(context),
          ),
          if (enabled) ...<Widget>[
            if (kind != null)
              SwitchListTile(
                contentPadding: _tilePadding,
                secondary: Icon(biometricIcon(kind)),
                title: Text(
                  l10n.settingsBiometricUnlock(
                    biometricName(
                      l10n,
                      kind: kind,
                      platform: Theme.of(context).platform,
                    ),
                  ),
                ),
                value: lock.settings.biometrics,
                onChanged: (bool value) =>
                    _toggleBiometrics(context, ref, enabled: value),
              ),
            ListTile(
              contentPadding: _tilePadding,
              leading: const Icon(Icons.password_rounded),
              title: Text(l10n.settingsChangePin),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => const PinChangeRoute().push(context),
            ),
            ListTile(
              contentPadding: _tilePadding,
              leading: const Icon(Icons.lock_open_rounded),
              title: Text(l10n.settingsDisableLock),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => const PinDisableRoute().push(context),
            ),
          ],
        ],
      ),
    );
  }
}
