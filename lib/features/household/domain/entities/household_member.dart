enum HouseholdRole { owner, member }

/// Persona del hogar. Pertenecer al hogar no la hace titular de las cuentas
/// bancarias (§3): eso va en cada cuenta.
class HouseholdMember {
  const HouseholdMember({
    required this.userId,
    required this.displayName,
    required this.role,
    required this.joinedAt,
  });

  final String userId;
  final String displayName;
  final HouseholdRole role;
  final DateTime joinedAt;

  @override
  bool operator ==(Object other) =>
      other is HouseholdMember &&
      other.userId == userId &&
      other.displayName == displayName &&
      other.role == role &&
      other.joinedAt == joinedAt;

  @override
  int get hashCode => Object.hash(userId, displayName, role, joinedAt);
}
