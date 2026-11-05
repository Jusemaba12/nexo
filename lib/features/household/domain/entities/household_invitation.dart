/// Código para unirse al hogar. El servidor solo guarda su hash: se ve una
/// sola vez, al crearlo.
class HouseholdInvitation {
  const HouseholdInvitation({required this.code, required this.expiresAt});

  final String code;
  final DateTime expiresAt;
}
