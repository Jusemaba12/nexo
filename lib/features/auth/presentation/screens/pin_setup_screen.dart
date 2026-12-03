import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/auth/domain/entities/biometric_kind.dart';
import 'package:nexo/features/auth/domain/services/pin_rules.dart';
import 'package:nexo/features/auth/presentation/helpers/lock_helpers.dart';
import 'package:nexo/features/auth/presentation/providers/app_lock/app_lock_provider.dart';
import 'package:nexo/features/auth/presentation/widgets/pin_entry.dart';
import 'package:nexo/features/auth/presentation/widgets/pin_screen_layout.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_brand_mark.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';

enum _Step { fresh, confirm, biometrics }

/// Crear el PIN es obligatorio: el router trae aquí a toda cuenta que entra
/// en un teléfono sin PIN. Después ofrece activar Face ID o la huella, si el
/// teléfono los tiene. El PIN se guarda al final, así el router no se va de
/// aquí antes de responder a la oferta.
class PinSetupScreen extends ConsumerStatefulWidget {
  const PinSetupScreen({super.key});

  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  _Step _step = _Step.fresh;
  String _pin = '';
  String? _carriedError;
  bool _busy = false;

  AppLockController get _lock => ref.read(appLockControllerProvider.notifier);

  BiometricKind? get _biometricKind =>
      ref.read(appLockControllerProvider).value?.biometricKind;

  String _message(Failure failure) => lockFailureMessage(
    context.l10n,
    failure: failure,
    now: ref.read(clockProvider)(),
  );

  void _goTo(_Step step, {String? error}) => setState(() {
    _step = step;
    _carriedError = error;
  });

  Future<String?> _onCompleted(String pin) async {
    if (_step == _Step.fresh) {
      if (_lock.checkNewPin(pin) case Err<void>(:final Failure failure)) {
        return _message(failure);
      }
      _pin = pin;
      _goTo(_Step.confirm);
      return null;
    }
    if (pin != _pin) {
      _goTo(_Step.fresh, error: context.l10n.pinMismatch);
      return null;
    }
    if (_biometricKind != null) {
      _goTo(_Step.biometrics);
      return null;
    }
    return _save(biometrics: false);
  }

  /// Guarda el PIN; el router lleva a la siguiente pantalla.
  Future<String?> _save({required bool biometrics}) async {
    final Result<void> result = await _lock.setUpPin(
      pin: _pin,
      confirmation: _pin,
      biometrics: biometrics,
    );
    if (!mounted) return null;
    return switch (result) {
      Ok<void>() => null,
      Err<void>(:final Failure failure) => _message(failure),
    };
  }

  Future<void> _useBiometrics() async {
    final AppLocalizations l10n = context.l10n;
    setState(() {
      _busy = true;
      _carriedError = null;
    });
    final Result<void> confirmed = await _lock.confirmBiometrics(
      reason: l10n.lockBiometricEnableReason,
    );
    if (!mounted) return;
    final String? error = switch (confirmed) {
      Ok<void>() => await _save(biometrics: true),
      Err<void>(:final Failure failure) => _message(failure),
    };
    if (mounted && error != null) {
      setState(() {
        _busy = false;
        _carriedError = error;
      });
    }
  }

  Future<void> _skipBiometrics() async {
    setState(() => _busy = true);
    final String? error = await _save(biometrics: false);
    if (mounted && error != null) {
      setState(() {
        _busy = false;
        _carriedError = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return PinScreenLayout(
      child: switch (_step) {
        _Step.fresh || _Step.confirm => PinEntry(
          key: ValueKey<_Step>(_step),
          leading: const NexoBrandMark(),
          fill: true,
          title: l10n.pinSetupTitle,
          subtitle: _step == _Step.fresh
              ? l10n.pinSetupSubtitle(pinLength)
              : l10n.pinStepConfirm,
          initialError: _carriedError,
          onCompleted: _onCompleted,
        ),
        _Step.biometrics => Center(
          child: _BiometricOffer(
            kind: _biometricKind!,
            busy: _busy,
            error: _carriedError,
            onAccept: _useBiometrics,
            onSkip: _skipBiometrics,
          ),
        ),
      },
    );
  }
}

class _BiometricOffer extends StatelessWidget {
  const _BiometricOffer({
    required this.kind,
    required this.busy,
    required this.error,
    required this.onAccept,
    required this.onSkip,
  });

  final BiometricKind kind;
  final bool busy;
  final String? error;
  final VoidCallback onAccept;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final String method = biometricName(
      l10n,
      kind: kind,
      platform: Theme.of(context).platform,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Center(
          child: Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: colors.surfaceElevated,
              shape: BoxShape.circle,
            ),
            child: Icon(biometricIcon(kind), size: 44, color: colors.secondary),
          ),
        ),
        const SizedBox(height: NexoSizes.blockGap),
        Semantics(
          header: true,
          child: Text(
            l10n.biometricOfferTitle(method),
            textAlign: TextAlign.center,
            style: NexoTypography.cardTitle.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
              color: colors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: NexoSizes.gap),
        Text(
          l10n.biometricOfferMessage,
          textAlign: TextAlign.center,
          style: NexoTypography.text.copyWith(color: colors.textSecondary),
        ),
        if (error case final String error?) ...<Widget>[
          const SizedBox(height: NexoSizes.gap * 1.5),
          Semantics(
            liveRegion: true,
            child: Text(
              error,
              textAlign: TextAlign.center,
              style: NexoTypography.listRow.copyWith(color: colors.error),
            ),
          ),
        ],
        const SizedBox(height: NexoSizes.blockGap * 1.5),
        NexoPrimaryButton(
          label: l10n.biometricOfferAccept(method),
          icon: biometricIcon(kind),
          loading: busy,
          onPressed: onAccept,
        ),
        const SizedBox(height: NexoSizes.gap),
        NexoSecondaryButton(
          label: l10n.biometricOfferSkip,
          onPressed: busy ? null : onSkip,
        ),
      ],
    );
  }
}
