import 'package:nexo/features/auth/application/use_cases/biometric_unlock_use_case.dart';
import 'package:nexo/features/auth/application/use_cases/change_pin_use_case.dart';
import 'package:nexo/features/auth/application/use_cases/read_lock_settings_use_case.dart';
import 'package:nexo/features/auth/application/use_cases/set_biometrics_use_case.dart';
import 'package:nexo/features/auth/application/use_cases/set_up_pin_use_case.dart';
import 'package:nexo/features/auth/application/use_cases/unlink_device_use_case.dart';
import 'package:nexo/features/auth/application/use_cases/verify_pin_use_case.dart';
import 'package:nexo/features/auth/domain/entities/biometric_kind.dart';
import 'package:nexo/features/auth/domain/entities/lock_settings.dart';
import 'package:nexo/features/auth/presentation/providers/app_lock/app_lock_state.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_lock_provider.g.dart';

/// Bloqueo de la app. El PIN es obligatorio: el router lleva a crearlo
/// (`PinSetupScreen`) si falta. Con PIN, la app empieza bloqueada y
/// `AppLockGate` la vuelve a bloquear tras un rato en segundo plano o al
/// cerrar sesión ([lock]).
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

  /// Vuelve a pedir el PIN, si hay («Cerrar sesión»).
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

  /// Crea el PIN y, con [biometrics], activa la huella o el rostro (ya
  /// comprobados con [confirmBiometrics]). La app queda desbloqueada.
  Future<Result<void>> setUpPin({
    required String pin,
    required String confirmation,
    bool biometrics = false,
  }) async => _settingsIfOk(
    await ref
        .read(setUpPinUseCaseProvider)
        .call(pin: pin, confirmation: confirmation, biometrics: biometrics),
    settings: LockSettings(enabled: true, biometrics: biometrics),
  );

  /// Pide la huella o el rostro una vez, sin cambiar nada: para ofrecerlos al
  /// crear el PIN.
  Future<Result<void>> confirmBiometrics({required String reason}) =>
      ref.read(biometricUnlockUseCaseProvider).call(reason: reason);

  /// Desvincula el teléfono: cierra la sesión y borra el PIN. El router
  /// lleva a la pantalla del correo.
  Future<Result<void>> unlink() async {
    final Result<void> result = await ref
        .read(unlinkDeviceUseCaseProvider)
        .call();
    if (result.isOk) _update(settings: LockSettings.off, locked: false);
    return result;
  }

  Future<Result<void>> changePin({
    required String current,
    required String pin,
    required String confirmation,
  }) => ref
      .read(changePinUseCaseProvider)
      .call(current: current, pin: pin, confirmation: confirmation);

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
