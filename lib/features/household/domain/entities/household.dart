import 'package:nexo/features/household/domain/entities/household_member.dart';

/// El hogar financiero: el tenant de todos los datos (especificación §10).
class Household {
  const Household({
    required this.id,
    required this.name,
    required this.currency,
    required this.members,
  });

  final String id;
  final String name;

  /// Código ISO 4217; por ahora siempre COP.
  final String currency;

  /// Miembros activos, por orden de llegada.
  final List<HouseholdMember> members;

  @override
  bool operator ==(Object other) =>
      other is Household &&
      other.id == id &&
      other.name == name &&
      other.currency == currency &&
      _sameMembers(other.members);

  bool _sameMembers(List<HouseholdMember> others) {
    if (others.length != members.length) return false;
    for (int i = 0; i < members.length; i++) {
      if (others[i] != members[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(id, name, currency, Object.hashAll(members));
}
