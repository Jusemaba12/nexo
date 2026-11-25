import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nexo/features/auth/domain/failures/lock_failures.dart';
import 'package:nexo/features/auth/domain/services/pin_rules.dart';
import 'package:nexo/features/auth/presentation/helpers/lock_helpers.dart';
import 'package:nexo/features/auth/presentation/providers/app_lock/app_lock_provider.dart';
import 'package:nexo/features/auth/presentation/widgets/pin_entry.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/result_snack_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';

enum _Step { current, fresh, confirm }

/// Cambiar el PIN: el actual, el nuevo y la confirmación.
class ChangePinScreen extends ConsumerStatefulWidget {
  const ChangePinScreen({super.key});

  @override
  ConsumerState<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends ConsumerState<ChangePinScreen> {
  _Step _step = _Step.current;
  String _current = '';
  String _fresh = '';

  /// Error que se muestra al volver a un paso anterior.
  String? _carriedError;

  AppLockController get _lock => ref.read(appLockControllerProvider.notifier);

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
    switch (_step) {
      case _Step.current:
        final Result<void> verified = await _lock.verifyPin(pin);
        if (!mounted) return null;
        if (verified case Err<void>(:final Failure failure)) {
          return _message(failure);
        }
        _current = pin;
        _goTo(_Step.fresh);
        return null;
      case _Step.fresh:
        if (_lock.checkNewPin(pin) case Err<void>(:final Failure failure)) {
          return _message(failure);
        }
        _fresh = pin;
        _goTo(_Step.confirm);
        return null;
      case _Step.confirm:
        final Result<void> result = await _lock.changePin(
          current: _current,
          pin: _fresh,
          confirmation: pin,
        );
        if (!mounted) return null;
        if (result case Err<void>(failure: PinMismatchFailure())) {
          _goTo(_Step.fresh, error: context.l10n.pinMismatch);
          return null;
        }
        if (result case Err<void>(:final Failure failure)) {
          return _message(failure);
        }
        final AppLocalizations l10n = context.l10n;
        showResultSnackBar(
          messenger: ScaffoldMessenger.of(context),
          l10n: l10n,
          result: result,
          success: l10n.pinChanged,
        );
        context.pop();
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String instruction = switch (_step) {
      _Step.current => l10n.pinStepCurrent,
      _Step.fresh => l10n.pinStepNew(pinLength),
      _Step.confirm => l10n.pinStepConfirm,
    };
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                NexoSizes.gutter,
                NexoSizes.gap,
                NexoSizes.gutter,
                0,
              ),
              child: NexoAppBar(
                leading: NexoHeaderButton(
                  icon: FeatherIcons.x,
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => context.pop(),
                ),
                center: const SizedBox.shrink(),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(NexoSizes.gutter),
                  child: PinEntry(
                    key: ValueKey<_Step>(_step),
                    title: l10n.pinChangeTitle,
                    subtitle: instruction,
                    initialError: _carriedError,
                    onCompleted: _onCompleted,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
