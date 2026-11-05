import 'package:nexo/features/household/domain/failures/household_failures.dart';
import 'package:nexo/features/household/domain/repositories/household_repository.dart';
import 'package:nexo/features/household/infrastructure/di/household_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'create_household_use_case.g.dart';

/// Crea el hogar con quien lo pide como dueño.
class CreateHouseholdUseCase {
  const CreateHouseholdUseCase({required this._repository});

  /// Igual que la restricción de la tabla `households`.
  static const int maxNameLength = 60;

  final HouseholdRepository _repository;

  Future<Result<void>> call(String name) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.length > maxNameLength) {
      return Future<Result<void>>.value(
        const Err<void>(InvalidHouseholdNameFailure()),
      );
    }
    return _repository.create(trimmed);
  }
}

@Riverpod(keepAlive: true)
CreateHouseholdUseCase createHouseholdUseCase(Ref ref) =>
    CreateHouseholdUseCase(repository: ref.watch(householdRepositoryProvider));
