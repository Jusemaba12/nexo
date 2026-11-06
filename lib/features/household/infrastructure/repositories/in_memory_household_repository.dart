import 'package:nexo/features/household/domain/entities/household.dart';
import 'package:nexo/features/household/domain/entities/household_invitation.dart';
import 'package:nexo/features/household/domain/entities/household_member.dart';
import 'package:nexo/features/household/domain/failures/household_failures.dart';
import 'package:nexo/features/household/domain/repositories/household_repository.dart';
import 'package:nexo/features/household/domain/services/invitation_code.dart';
import 'package:nexo/shared/domain/result.dart';

/// Hogar en memoria. En modo local empieza con un hogar de una persona;
/// en los tests se puede empezar sin hogar y unirse con [validCode].
class InMemoryHouseholdRepository implements HouseholdRepository {
  InMemoryHouseholdRepository({
    this.household,
    this.userId = 'local',
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// Cuenta que crea o se une (la de `InMemoryAuthRepository`).
  final String userId;

  /// Hogar del modo local.
  static final Household localHousehold = Household(
    id: 'local',
    name: 'Hogar',
    currency: 'COP',
    members: <HouseholdMember>[
      HouseholdMember(
        userId: 'local',
        displayName: '',
        role: HouseholdRole.owner,
        joinedAt: DateTime(2026),
      ),
    ],
  );

  /// Código de invitación que acepta [join] en los tests.
  static const String validCode = 'NXHG7K2Q';

  Household? household;
  final DateTime Function() _clock;

  @override
  Future<Result<Household?>> current() async => Ok<Household?>(household);

  @override
  Future<Result<void>> create(String name) async {
    if (household != null) {
      return const Err<void>(AlreadyInHouseholdFailure());
    }
    household = Household(
      id: 'test',
      name: name.trim(),
      currency: 'COP',
      members: <HouseholdMember>[
        HouseholdMember(
          userId: userId,
          displayName: '',
          role: HouseholdRole.owner,
          joinedAt: _clock(),
        ),
      ],
    );
    return ok;
  }

  @override
  Future<Result<HouseholdInvitation>> invite() async {
    final Household? current = household;
    if (current == null) {
      return const Err<HouseholdInvitation>(NotHouseholdMemberFailure());
    }
    if (current.members.length >= 2) {
      return const Err<HouseholdInvitation>(HouseholdFullFailure());
    }
    return Ok<HouseholdInvitation>(
      HouseholdInvitation(
        code: validCode,
        expiresAt: _clock().add(const Duration(hours: 48)),
      ),
    );
  }

  @override
  Future<Result<void>> rename(String name) async {
    final Household? current = household;
    if (current == null) return const Err<void>(NotHouseholdMemberFailure());
    household = Household(
      id: current.id,
      name: name.trim(),
      currency: current.currency,
      members: current.members,
    );
    return ok;
  }

  @override
  Future<Result<void>> join(String code) async {
    if (household != null) {
      return const Err<void>(AlreadyInHouseholdFailure());
    }
    if (normalizeInvitationCode(code) != validCode) {
      return const Err<void>(InvalidInvitationFailure());
    }
    household = Household(
      id: 'joined',
      name: 'Hogar',
      currency: 'COP',
      members: <HouseholdMember>[
        HouseholdMember(
          userId: 'owner',
          displayName: 'Pareja',
          role: HouseholdRole.owner,
          joinedAt: _clock(),
        ),
        HouseholdMember(
          userId: userId,
          displayName: '',
          role: HouseholdRole.member,
          joinedAt: _clock(),
        ),
      ],
    );
    return ok;
  }
}
