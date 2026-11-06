import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/features/household/application/use_cases/create_household_use_case.dart';
import 'package:nexo/features/household/application/use_cases/join_household_use_case.dart';
import 'package:nexo/features/household/application/use_cases/read_household_use_case.dart';
import 'package:nexo/features/household/application/use_cases/rename_household_use_case.dart';
import 'package:nexo/features/household/domain/entities/household.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'household_provider.g.dart';

/// El hogar de la cuenta con sesión; nulo sin sesión o si aún no tiene. Se
/// vuelve a leer al entrar o salir.
@Riverpod(keepAlive: true)
class HouseholdController extends _$HouseholdController {
  @override
  Future<Household?> build() async {
    ref.watch(sessionChangesProvider);
    if (!ref.watch(authRepositoryProvider).isSignedIn) return null;
    return (await ref.watch(readHouseholdUseCaseProvider).call()).getOrThrow();
  }

  Future<Result<void>> create(String name) async =>
      _reloadIfOk(await ref.read(createHouseholdUseCaseProvider).call(name));

  Future<Result<void>> join(String code) async =>
      _reloadIfOk(await ref.read(joinHouseholdUseCaseProvider).call(code));

  Future<Result<void>> rename(String name) async =>
      _reloadIfOk(await ref.read(renameHouseholdUseCaseProvider).call(name));

  /// Vuelve a leer el hogar (p. ej. para ver a quien se acaba de unir).
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<Result<void>> _reloadIfOk(Result<void> result) async {
    if (result.isOk) await refresh();
    return result;
  }
}
