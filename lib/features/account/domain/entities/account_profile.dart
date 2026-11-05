/// Perfil de la persona que usa la app (tabla `profiles`).
class AccountProfile {
  const AccountProfile({
    required this.displayName,
    required this.privacyAccepted,
  });

  /// Nombre con el que la ve el resto del hogar.
  final String displayName;

  /// Ya aceptó el aviso de privacidad (Ley 1581 de 2012).
  final bool privacyAccepted;

  @override
  bool operator ==(Object other) =>
      other is AccountProfile &&
      other.displayName == displayName &&
      other.privacyAccepted == privacyAccepted;

  @override
  int get hashCode => Object.hash(displayName, privacyAccepted);
}
