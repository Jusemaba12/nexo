/// Intentos fallidos de PIN seguidos. Se guardan en el teléfono para que
/// cerrar la app no reinicie la espera.
class FailedAttempts {
  const FailedAttempts({required this.count, this.lockedUntil});

  static const FailedAttempts none = FailedAttempts(count: 0);

  final int count;

  /// Hasta cuándo no se acepta ningún PIN, ni siquiera el correcto.
  final DateTime? lockedUntil;

  @override
  bool operator ==(Object other) =>
      other is FailedAttempts &&
      other.count == count &&
      other.lockedUntil == lockedUntil;

  @override
  int get hashCode => Object.hash(count, lockedUntil);
}
