import 'package:nexo/features/auth/application/use_cases/biometric_unlock_use_case.dart';
import 'package:nexo/features/auth/application/use_cases/change_pin_use_case.dart';
import 'package:nexo/features/auth/application/use_cases/disable_lock_use_case.dart';
import 'package:nexo/features/auth/application/use_cases/read_lock_settings_use_case.dart';
import 'package:nexo/features/auth/application/use_cases/set_biometrics_use_case.dart';
import 'package:nexo/features/auth/application/use_cases/set_up_pin_use_case.dart';
import 'package:nexo/features/auth/application/use_cases/verify_pin_use_case.dart';
import 'package:nexo/features/auth/domain/entities/biometric_kind.dart';
import 'package:nexo/features/auth/domain/entities/lock_settings.dart';
import 'package:nexo/features/auth/presentation/providers/app_lock/app_lock_state.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_lock_provider.g.dart';

/// Bloqueo de la app: al abrirla con PIN empieza bloqueada, y `AppLockGate`
/// la vuelve a bloquear tras un rato en segundo plano.
@Riverpod(keepAlive: true)
class AppLockController extends _$AppLockController {
  @override
  Future<AppLockState> build() async {
    final LockSettings settings =
        (await ref.watch(readLockSettingsUseCaseProvider).call()).getOrThrow();
    final BiometricKind? kind = await ref
        .watch(biometricUnlockUseCaseProvider)
        .availableKind();
    return AppLockState(
      settings: settings,
      locked: settings.enabled,
      biometricKind: kind,
    );
  }

  /// Vuelve a pedir el PIN, si hay.
  void lock() {
    if (state.value case final AppLockState current?
        when current.settings.enabled && !current.locked) {
      state = AsyncData<AppLockState>(current.copyWith(locked: true));
    }
  }

  Future<Result<void>> unlockWithPin(String pin) async =>
      _unlockIfOk(await ref.read(verifyPinUseCaseProvider).call(pin));

  Future<Result<void>> unlockWithBiometrics({required String reason}) async =>
      _unlockIfOk(
        await ref.read(biometricUnlockUseCaseProvider).call(reason: reason),
      );

  Result<void> _unlockIfOk(Result<void> result) {
    if (result.isOk) _update(locked: false);
    return result;
  }

  /// Comprueba el PIN actual sin cambiar nada (cuenta como intento).
  Future<Result<void>> verifyPin(String pin) =>
      ref.read(verifyPinUseCaseProvider).call(pin);

  /// Comprueba el PIN nuevo antes de pedir la confirmación.
  Result<void> checkNewPin(String pin) =>
      ref.read(setUpPinUseCaseProvider).check(pin);

  Future<Result<void>> setUpPin({
    required String pin,
    required String confirmation,
  }) async => _settingsIfOk(
    await ref
        .read(setUpPinUseCaseProvider)
        .call(pin: pin, confirmation: confirmation),
    settings: const LockSettings(enabled: true, biometrics: false),
  );

  Future<Result<void>> changePin({
    required String current,
    required String pin,
    required String confirmation,
  }) => ref
      .read(changePinUseCaseProvider)
      .call(current: current, pin: pin, confirmation: confirmation);

  Future<Result<void>> disable(String pin) async => _settingsIfOk(
    await ref.read(disableLockUseCaseProvider).call(pin),
    settings: LockSettings.off,
  );

  Future<Result<void>> setBiometrics({
    required bool enabled,
    required String reason,
  }) async {
    final Result<void> result = await ref
        .read(setBiometricsUseCaseProvider)
        .call(enabled: enabled, reason: reason);
    if (result.isOk) {
      final LockSettings? current = state.value?.settings;
      if (current != null) {
        _update(settings: current.copyWith(biometrics: enabled));
      }
    }
    return result;
  }

  Result<void> _settingsIfOk(
    Result<void> result, {
    required LockSettings settings,
  }) {
    if (result.isOk) _update(settings: settings);
    return result;
  }

  void _update({LockSettings? settings, bool? locked}) {
    if (state.value case final AppLockState current?) {
      state = AsyncData<AppLockState>(
        current.copyWith(settings: settings, locked: locked),
      );
    }
  }
}
