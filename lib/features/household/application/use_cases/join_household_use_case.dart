import 'package:nexo/features/household/domain/failures/household_failures.dart';
import 'package:nexo/features/household/domain/repositories/household_repository.dart';
import 'package:nexo/features/household/domain/services/invitation_code.dart';
import 'package:nexo/features/household/infrastructure/di/household_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'join_household_use_case.g.dart';

/// Se une al hogar del código. Acepta minúsculas, espacios y guiones.
class JoinHouseholdUseCase {
  const JoinHouseholdUseCase({required this._repository});

  final HouseholdRepository _repository;

  Future<Result<void>> call(String code) {
    if (!isWellFormedInvitationCode(code)) {
      return Future<Result<void>>.value(
        const Err<void>(InvalidInvitationFailure()),
      );
    }
    return _repository.join(normalizeInvitationCode(code));
  }
}

@Riverpod(keepAlive: true)
JoinHouseholdUseCase joinHouseholdUseCase(Ref ref) =>
    JoinHouseholdUseCase(repository: ref.watch(householdRepositoryProvider));
