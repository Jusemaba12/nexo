import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/auth/domain/entities/biometric_kind.dart';
import 'package:nexo/features/auth/presentation/helpers/lock_helpers.dart';
import 'package:nexo/features/auth/presentation/providers/app_lock/app_lock_provider.dart';
import 'package:nexo/features/auth/presentation/providers/app_lock/app_lock_state.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';

/// Ajustes → App (NEXO 3), en lista agrupada: [leading] (la apariencia)
/// y, con el bloqueo activado, el PIN, la huella o el rostro con su
/// interruptor y cambiar el PIN.
class SecuritySettings extends ConsumerWidget {
  const SecuritySettings({super.key, this.leading = const <Widget>[]});

  /// Filas que van antes, en la misma tarjeta.
  final List<Widget> leading;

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
    final bool locked = lock != null && lock.settings.enabled;
    final BiometricKind? kind = lock?.biometricKind;
    if (!locked && leading.isEmpty) return const SizedBox.shrink();
    return NexoGroupedList(
      children: <Widget>[
        ...leading,
        if (locked) ...<Widget>[
          NexoListRow(
            title: l10n.settingsPinLock,
            value: l10n.settingsPinActive,
          ),
          if (kind != null)
            NexoListRow(
              title: l10n.settingsBiometricUnlock(
                biometricName(
                  l10n,
                  kind: kind,
                  platform: Theme.of(context).platform,
                ),
              ),
              trailing: Switch.adaptive(
                value: lock.settings.biometrics,
                onChanged: (bool value) =>
                    _toggleBiometrics(context, ref, enabled: value),
              ),
            ),
          NexoListRow(
            title: l10n.settingsChangePin,
            onTap: () => const PinChangeRoute().push<void>(context),
          ),
        ],
      ],
    );
  }
}
