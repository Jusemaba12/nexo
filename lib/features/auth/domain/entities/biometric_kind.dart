/// Biometría que ofrece el teléfono, para nombrarla en pantalla.
enum BiometricKind {
  /// Face ID o desbloqueo facial.
  face,

  /// Touch ID o huella.
  fingerprint,

  /// El sistema no dice cuál (Android solo informa «fuerte» o «débil»).
  other,
}
