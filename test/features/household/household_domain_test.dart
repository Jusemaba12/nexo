import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/household/application/use_cases/create_household_use_case.dart';
import 'package:nexo/features/household/application/use_cases/invite_member_use_case.dart';
import 'package:nexo/features/household/application/use_cases/join_household_use_case.dart';
import 'package:nexo/features/household/application/use_cases/rename_household_use_case.dart';
import 'package:nexo/features/household/domain/entities/household.dart';
import 'package:nexo/features/household/domain/entities/household_member.dart';
import 'package:nexo/features/household/domain/failures/household_failures.dart';
import 'package:nexo/features/household/domain/services/invitation_code.dart';
import 'package:nexo/features/household/infrastructure/di/household_providers.dart';
import 'package:nexo/features/household/infrastructure/mappers/household_mapper.dart';
import 'package:nexo/features/household/infrastructure/repositories/in_memory_household_repository.dart';
import 'package:nexo/shared/domain/failures/failure.dart';

void main() {
  group('códigos de invitación', () {
    test('se normalizan como en el servidor', () {
      expect(normalizeInvitationCode(' abcd-efgh '), 'ABCDEFGH');
      expect(formatInvitationCode('abcdefgh'), 'ABCD-EFGH');
    });

    test('solo valen 8 símbolos del alfabeto sin O, 0, I ni 1', () {
      expect(isWellFormedInvitationCode('NXHG-7K2Q'), isTrue);
      expect(isWellFormedInvitationCode('nxhg7k2q'), isTrue);
      expect(isWellFormedInvitationCode('NXHG7K2'), isFalse);
      expect(isWellFormedInvitationCode('NXHG7K2O'), isFalse);
      expect(isWellFormedInvitationCode('NXHG7K21'), isFalse);
    });
  });

  group('respuestas del servidor', () {
    test('my_household se lee con sus miembros', () {
      final Household household = householdFromJson(<String, dynamic>{
        'id': 'h1',
        'name': 'Casa',
        'currency': 'COP',
        'members': <Object>[
          <String, dynamic>{
            'user_id': 'u1',
            'display_name': 'Ana',
            'role': 'owner',
            'joined_at': '2026-11-04T14:00:00+00:00',
          },
          <String, dynamic>{
            'user_id': 'u2',
            'display_name': '',
            'role': 'member',
            'joined_at': '2026-11-05T10:00:00+00:00',
          },
        ],
      });
      expect(household.name, 'Casa');
      expect(household.members.map((HouseholdMember m) => m.role), <Object>[
        HouseholdRole.owner,
        HouseholdRole.member,
      ]);
      expect(household.members.first.joinedAt, DateTime.utc(2026, 11, 4, 14));
    });

    test('los errores de las funciones se traducen a fallos', () {
      expect(
        householdFailureFromMessage('household_full'),
        const HouseholdFullFailure(),
      );
      expect(
        householdFailureFromMessage('invalid_invitation'),
        const InvalidInvitationFailure(),
      );
      expect(
        householdFailureFromMessage('already_in_household'),
        const AlreadyInHouseholdFailure(),
      );
      expect(householdFailureFromMessage('otra cosa'), isNull);
    });
  });

  group('casos de uso', () {
    late InMemoryHouseholdRepository repository;
    late ProviderContainer container;

    setUp(() {
      repository = InMemoryHouseholdRepository();
      container = ProviderContainer.test(
        overrides: <Override>[
          householdRepositoryProvider.overrideWithValue(repository),
        ],
      );
    });

    test('el nombre del hogar no puede ir vacío ni pasar de 60', () async {
      final CreateHouseholdUseCase create = container.read(
        createHouseholdUseCaseProvider,
      );
      expect(
        (await create('   ')).failureOrNull,
        const InvalidHouseholdNameFailure(),
      );
      expect(
        (await create('x' * 61)).failureOrNull,
        const InvalidHouseholdNameFailure(),
      );
      expect((await create('  Casa  ')).isOk, isTrue);
      expect(repository.household?.name, 'Casa');
    });

    test('un código mal escrito no llega al servidor', () async {
      final JoinHouseholdUseCase join = container.read(
        joinHouseholdUseCaseProvider,
      );
      expect(
        (await join('ABC')).failureOrNull,
        const InvalidInvitationFailure(),
      );
      expect((await join('nxhg-7k2q')).isOk, isTrue);
      expect(repository.household?.members, hasLength(2));
    });

    test('cambiar el nombre valida igual que al crear', () async {
      await repository.create('Casa');
      final RenameHouseholdUseCase rename = container.read(
        renameHouseholdUseCaseProvider,
      );
      expect(
        (await rename('  ')).failureOrNull,
        const InvalidHouseholdNameFailure(),
      );
      expect((await rename('  Nuestro hogar ')).isOk, isTrue);
      expect(repository.household?.name, 'Nuestro hogar');
    });

    test('en modo local no se puede invitar', () async {
      await repository.create('Casa');
      expect(
        (await container.read(inviteMemberUseCaseProvider).call())
            .failureOrNull,
        const BackendUnavailableFailure(),
      );
    });
  });
}
