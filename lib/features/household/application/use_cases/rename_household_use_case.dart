import 'package:nexo/features/household/domain/failures/household_failures.dart';
import 'package:nexo/features/household/domain/repositories/household_repository.dart';
import 'package:nexo/features/household/domain/services/household_name.dart';
import 'package:nexo/features/household/infrastructure/di/household_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'rename_household_use_case.g.dart';

/// Cambia el nombre del hogar; queda en la auditoría.
class RenameHouseholdUseCase {
  const RenameHouseholdUseCase({required this._repository});

  final HouseholdRepository _repository;

  Future<Result<void>> call(String name) {
    if (!isValidHouseholdName(name)) {
      return Future<Result<void>>.value(
        const Err<void>(InvalidHouseholdNameFailure()),
      );
    }
    return _repository.rename(name.trim());
  }
}

@Riverpod(keepAlive: true)
RenameHouseholdUseCase renameHouseholdUseCase(Ref ref) =>
    RenameHouseholdUseCase(repository: ref.watch(householdRepositoryProvider));
