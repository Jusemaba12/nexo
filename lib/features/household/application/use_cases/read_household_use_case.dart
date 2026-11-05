import 'package:nexo/features/household/domain/entities/household.dart';
import 'package:nexo/features/household/domain/repositories/household_repository.dart';
import 'package:nexo/features/household/infrastructure/di/household_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'read_household_use_case.g.dart';

class ReadHouseholdUseCase {
  const ReadHouseholdUseCase({required this._repository});

  final HouseholdRepository _repository;

  Future<Result<Household?>> call() => _repository.current();
}

@Riverpod(keepAlive: true)
ReadHouseholdUseCase readHouseholdUseCase(Ref ref) =>
    ReadHouseholdUseCase(repository: ref.watch(householdRepositoryProvider));
