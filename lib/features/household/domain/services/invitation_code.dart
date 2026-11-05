/// Códigos de invitación: 8 símbolos sin O, 0, I ni 1, como los crea
/// `create_household_invitation` en la base de datos.
library;

const int invitationCodeLength = 8;

/// Caracteres posibles, en mayúscula.
const String invitationAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

/// Mayúsculas sin espacios ni guiones, como lo compara el servidor.
String normalizeInvitationCode(String code) =>
    code.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');

/// Tiene la forma de un código válido (no dice si existe).
bool isWellFormedInvitationCode(String code) {
  final String normalized = normalizeInvitationCode(code);
  return normalized.length == invitationCodeLength &&
      normalized.split('').every(invitationAlphabet.contains);
}

/// En dos bloques para dictarlo o copiarlo: «ABCD-EFGH».
String formatInvitationCode(String code) {
  final String normalized = normalizeInvitationCode(code);
  if (normalized.length != invitationCodeLength) return normalized;
  const int half = invitationCodeLength ~/ 2;
  return '${normalized.substring(0, half)}-${normalized.substring(half)}';
}
