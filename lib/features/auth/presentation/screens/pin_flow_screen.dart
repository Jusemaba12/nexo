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

/// Qué se hace con el PIN.
enum PinFlow {
  /// Activar el bloqueo: PIN nuevo y confirmación.
  create,

  /// PIN actual, nuevo y confirmación.
  change,

  /// PIN actual para desactivar el bloqueo.
  disable,
}

enum _Step { current, fresh, confirm }

/// Crear, cambiar o quitar el PIN, paso a paso con el teclado de NEXO.
class PinFlowScreen extends ConsumerStatefulWidget {
  const PinFlowScreen({super.key, required this.flow});

  final PinFlow flow;

  @override
  ConsumerState<PinFlowScreen> createState() => _PinFlowScreenState();
}

class _PinFlowScreenState extends ConsumerState<PinFlowScreen> {
  late _Step _step = widget.flow == PinFlow.create
      ? _Step.fresh
      : _Step.current;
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
        return _onCurrent(pin);
      case _Step.fresh:
        if (_lock.checkNewPin(pin) case Err<void>(:final Failure failure)) {
          return _message(failure);
        }
        _fresh = pin;
        _goTo(_Step.confirm);
        return null;
      case _Step.confirm:
        return _onConfirm(pin);
    }
  }

  Future<String?> _onCurrent(String pin) async {
    final Result<void> result = widget.flow == PinFlow.disable
        ? await _lock.disable(pin)
        : await _lock.verifyPin(pin);
    if (!mounted) return null;
    if (widget.flow == PinFlow.disable) return _finish(result);
    if (result case Err<void>(:final Failure failure)) return _message(failure);
    _current = pin;
    _goTo(_Step.fresh);
    return null;
  }

  Future<String?> _onConfirm(String pin) async {
    final Result<void> result = widget.flow == PinFlow.change
        ? await _lock.changePin(
            current: _current,
            pin: _fresh,
            confirmation: pin,
          )
        : await _lock.setUpPin(pin: _fresh, confirmation: pin);
    if (!mounted) return null;
    if (result case Err<void>(failure: PinMismatchFailure())) {
      _goTo(_Step.fresh, error: context.l10n.pinMismatch);
      return null;
    }
    return _finish(result);
  }

  /// Cierra la pantalla con el aviso de éxito, o devuelve el error.
  String? _finish(Result<void> result) {
    if (result case Err<void>(:final Failure failure)) return _message(failure);
    final AppLocalizations l10n = context.l10n;
    showResultSnackBar(
      messenger: ScaffoldMessenger.of(context),
      l10n: l10n,
      result: result,
      success: switch (widget.flow) {
        PinFlow.create => l10n.pinCreated,
        PinFlow.change => l10n.pinChanged,
        PinFlow.disable => l10n.lockDisabled,
      },
    );
    context.pop();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String title = switch (widget.flow) {
      PinFlow.create => l10n.pinCreateTitle,
      PinFlow.change => l10n.pinChangeTitle,
      PinFlow.disable => l10n.pinDisableTitle,
    };
    final String prompt = switch (_step) {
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
                  icon: Icons.close_rounded,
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
                    title: title,
                    subtitle: prompt,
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
