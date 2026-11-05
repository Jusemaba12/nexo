/// Bloqueo de la app en este teléfono. Es del dispositivo, no del hogar:
/// cada miembro elige su PIN en su teléfono.
class LockSettings {
  const LockSettings({required this.enabled, required this.biometrics});

  /// Sin PIN guardado: la app no se bloquea.
  static const LockSettings off = LockSettings(
    enabled: false,
    biometrics: false,
  );

  /// Hay un PIN guardado y la app se bloquea al abrirla.
  final bool enabled;

  /// Además del PIN, se puede desbloquear con huella o rostro.
  final bool biometrics;

  LockSettings copyWith({bool? enabled, bool? biometrics}) => LockSettings(
    enabled: enabled ?? this.enabled,
    biometrics: biometrics ?? this.biometrics,
  );

  @override
  bool operator ==(Object other) =>
      other is LockSettings &&
      other.enabled == enabled &&
      other.biometrics == biometrics;

  @override
  int get hashCode => Object.hash(enabled, biometrics);
}
