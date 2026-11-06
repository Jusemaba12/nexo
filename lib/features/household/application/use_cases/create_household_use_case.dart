import 'package:nexo/features/household/domain/failures/household_failures.dart';
import 'package:nexo/features/household/domain/repositories/household_repository.dart';
import 'package:nexo/features/household/domain/services/household_name.dart';
import 'package:nexo/features/household/infrastructure/di/household_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'create_household_use_case.g.dart';

/// Crea el hogar con quien lo pide como dueño.
class CreateHouseholdUseCase {
  const CreateHouseholdUseCase({required this._repository});

  final HouseholdRepository _repository;

  Future<Result<void>> call(String name) {
    if (!isValidHouseholdName(name)) {
      return Future<Result<void>>.value(
        const Err<void>(InvalidHouseholdNameFailure()),
      );
    }
    return _repository.create(name.trim());
  }
}

@Riverpod(keepAlive: true)
CreateHouseholdUseCase createHouseholdUseCase(Ref ref) =>
    CreateHouseholdUseCase(repository: ref.watch(householdRepositoryProvider));
