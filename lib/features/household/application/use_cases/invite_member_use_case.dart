import 'package:nexo/features/household/domain/entities/household_invitation.dart';
import 'package:nexo/features/household/domain/repositories/household_repository.dart';
import 'package:nexo/features/household/infrastructure/di/household_providers.dart';
import 'package:nexo/shared/configurations/environment/env.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'invite_member_use_case.g.dart';

/// Crea un código para que otra persona se una al hogar (válido 48 h).
class InviteMemberUseCase {
  const InviteMemberUseCase({
    required this._repository,
    required this.isAvailable,
  });

  final HouseholdRepository _repository;

  /// En modo local no hay con quién compartir.
  final bool isAvailable;

  Future<Result<HouseholdInvitation>> call() => isAvailable
      ? _repository.invite()
      : Future<Result<HouseholdInvitation>>.value(
          const Err<HouseholdInvitation>(BackendUnavailableFailure()),
        );
}

@Riverpod(keepAlive: true)
InviteMemberUseCase inviteMemberUseCase(Ref ref) => InviteMemberUseCase(
  repository: ref.watch(householdRepositoryProvider),
  isAvailable: Env.hasBackend,
);
