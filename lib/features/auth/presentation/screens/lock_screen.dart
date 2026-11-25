import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/auth/domain/entities/biometric_kind.dart';
import 'package:nexo/features/auth/domain/failures/lock_failures.dart';
import 'package:nexo/features/auth/presentation/helpers/lock_helpers.dart';
import 'package:nexo/features/auth/presentation/providers/app_lock/app_lock_provider.dart';
import 'package:nexo/features/auth/presentation/providers/app_lock/app_lock_state.dart';
import 'package:nexo/features/auth/presentation/widgets/pin_entry.dart';
import 'package:nexo/features/auth/presentation/widgets/pin_hero.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/result_snack_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_sheet.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';

/// Pantalla del PIN (pantalla 1 del Figma). La pinta `AppLockGate` encima
/// de la app; al abrirse pide la huella o el rostro si están activados.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  /// Alto que necesitan los puntos, el mensaje, el teclado y el enlace.
  static const double _keypadSpace = 540;
  static const double _heroMin = 160;
  static const double _heroMax = 380;

  bool _precached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precached) return;
    _precached = true;
    PinHero.precache(context);
  }

  /// Mensaje de la última huella o rostro fallidos.
  String? _biometricError;
  int _attempt = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final AppLockState? lock = ref.read(appLockControllerProvider).value;
      if (lock != null && lock.biometricUnlock) _biometrics();
    });
  }

  Future<void> _biometrics() async {
    final AppLocalizations l10n = context.l10n;
    final Result<void> result = await ref
        .read(appLockControllerProvider.notifier)
        .unlockWithBiometrics(reason: l10n.lockBiometricReason);
    if (!mounted) return;
    if (result case Err<void>(:final Failure failure)) {
      // Cancelar no es un error: basta con escribir el PIN.
      if (failure is BiometricsCancelledFailure) return;
      setState(() {
        _biometricError = lockFailureMessage(
          l10n,
          failure: failure,
          now: ref.read(clockProvider)(),
        );
        _attempt++;
      });
    }
  }

  Future<String?> _pin(String pin) async {
    final AppLocalizations l10n = context.l10n;
    final Result<void> result = await ref
        .read(appLockControllerProvider.notifier)
        .unlockWithPin(pin);
    return switch (result) {
      Ok<void>() => null,
      Err<void>(:final Failure failure) => lockFailureMessage(
        l10n,
        failure: failure,
        now: ref.read(clockProvider)(),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppLockState? lock = ref.watch(appLockControllerProvider).value;
    final BiometricKind? kind = lock != null && lock.biometricUnlock
        ? lock.biometricKind
        : null;
    final String? method = kind == null
        ? null
        : biometricName(l10n, kind: kind, platform: Theme.of(context).platform);
    // El encabezado del Figma ocupa lo que dejan los puntos y el teclado.
    final double heroHeight = (MediaQuery.sizeOf(context).height - _keypadSpace)
        .clamp(_heroMin, _heroMax);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: NexoSizes.gutter,
              vertical: NexoSizes.blockGap,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                PinHero(height: heroHeight),
                const SizedBox(height: NexoSizes.blockGap),
                PinEntry(
                  key: ValueKey<int>(_attempt),
                  title: l10n.lockTitle,
                  subtitle: l10n.lockSubtitle,
                  showHeading: false,
                  initialError: _biometricError,
                  onCompleted: _pin,
                  onBiometrics: kind == null ? null : _biometrics,
                  biometricsIcon: kind == null ? null : biometricPadIcon(kind),
                  biometricsLabel: method == null
                      ? null
                      : l10n.lockUseBiometrics(method),
                ),
                const SizedBox(height: NexoSizes.gap),
                TextButton(
                  onPressed: () => showNexoBottomSheet<void>(
                    context: context,
                    title: l10n.lockForgotPinTitle,
                    child: const _ForgotPin(),
                  ),
                  child: Text(l10n.lockForgotPin),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Si se olvida el PIN: desvincular el teléfono y volver a entrar con el
/// correo. Los datos del hogar están en el servidor y no se pierden.
class _ForgotPin extends ConsumerStatefulWidget {
  const _ForgotPin();

  @override
  ConsumerState<_ForgotPin> createState() => _ForgotPinState();
}

class _ForgotPinState extends ConsumerState<_ForgotPin> {
  bool _busy = false;

  Future<void> _unlink() async {
    final AppLocalizations l10n = context.l10n;
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final Result<void> result = await ref
        .read(appLockControllerProvider.notifier)
        .unlink();
    if (!mounted) return;
    if (result.isOk) {
      navigator.pop();
      return;
    }
    setState(() => _busy = false);
    showResultSnackBar(
      messenger: messenger,
      l10n: l10n,
      result: result,
      fallback: l10n.genericError,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.lockForgotPinMessage,
          style: NexoTypography.text.copyWith(
            color: context.colors.textPrimary,
          ),
        ),
        const SizedBox(height: NexoSizes.blockGap),
        NexoPrimaryButton(
          label: l10n.unlinkDevice,
          icon: FeatherIcons.logOut,
          loading: _busy,
          onPressed: _unlink,
        ),
      ],
    );
  }
}
