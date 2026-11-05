import 'package:nexo/features/auth/domain/entities/biometric_kind.dart';
import 'package:nexo/features/auth/domain/entities/lock_settings.dart';

/// Estado del bloqueo en esta sesión de la app.
class AppLockState {
  const AppLockState({
    required this.settings,
    required this.locked,
    this.biometricKind,
  });

  final LockSettings settings;

  /// Se muestra la pantalla del PIN encima de todo.
  final bool locked;

  /// La biometría del teléfono, o nula si no tiene.
  final BiometricKind? biometricKind;

  /// Se puede ofrecer la huella o el rostro al desbloquear.
  bool get biometricUnlock => settings.biometrics && biometricKind != null;

  AppLockState copyWith({LockSettings? settings, bool? locked}) => AppLockState(
    settings: settings ?? this.settings,
    locked: locked ?? this.locked,
    biometricKind: biometricKind,
  );
}
