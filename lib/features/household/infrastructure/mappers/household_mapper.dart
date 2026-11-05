import 'package:nexo/features/household/domain/entities/household.dart';
import 'package:nexo/features/household/domain/entities/household_invitation.dart';
import 'package:nexo/features/household/domain/entities/household_member.dart';
import 'package:nexo/features/household/domain/failures/household_failures.dart';
import 'package:nexo/shared/domain/failures/failure.dart';

/// Respuesta de la función `my_household`.
Household householdFromJson(Map<String, dynamic> json) => Household(
  id: json['id'] as String,
  name: json['name'] as String,
  currency: json['currency'] as String,
  members: <HouseholdMember>[
    for (final Object? member in json['members'] as List<Object?>)
      _memberFromJson(member! as Map<String, dynamic>),
  ],
);

HouseholdMember _memberFromJson(Map<String, dynamic> json) => HouseholdMember(
  userId: json['user_id'] as String,
  displayName: json['display_name'] as String? ?? '',
  role: json['role'] == 'owner' ? HouseholdRole.owner : HouseholdRole.member,
  joinedAt: DateTime.parse(json['joined_at'] as String),
);

/// Fila que devuelve `create_household_invitation`.
HouseholdInvitation invitationFromJson(Map<String, dynamic> json) =>
    HouseholdInvitation(
      code: json['code'] as String,
      expiresAt: DateTime.parse(json['expires_at'] as String),
    );

/// Las funciones del hogar lanzan el motivo como mensaje
/// (`raise exception 'household_full'`); nulo si es otro error.
Failure? householdFailureFromMessage(String message) => switch (message) {
  'already_in_household' => const AlreadyInHouseholdFailure(),
  'household_full' => const HouseholdFullFailure(),
  'invalid_invitation' => const InvalidInvitationFailure(),
  'invalid_name' => const InvalidHouseholdNameFailure(),
  'not_a_member' => const NotHouseholdMemberFailure(),
  _ => null,
};
