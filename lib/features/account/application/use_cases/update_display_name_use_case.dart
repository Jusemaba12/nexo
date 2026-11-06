import 'package:nexo/features/account/domain/failures/account_failures.dart';
import 'package:nexo/features/account/domain/repositories/account_repository.dart';
import 'package:nexo/features/account/domain/services/display_name.dart';
import 'package:nexo/features/account/infrastructure/di/account_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'update_display_name_use_case.g.dart';

/// Cambia el nombre con el que el resto del hogar ve a esta persona.
class UpdateDisplayNameUseCase {
  const UpdateDisplayNameUseCase({required this._repository});

  final AccountRepository _repository;

  Future<Result<void>> call(String name) {
    if (!isValidDisplayName(name)) {
      return Future<Result<void>>.value(
        const Err<void>(InvalidDisplayNameFailure()),
      );
    }
    return _repository.updateDisplayName(name.trim());
  }
}

@Riverpod(keepAlive: true)
UpdateDisplayNameUseCase updateDisplayNameUseCase(Ref ref) =>
    UpdateDisplayNameUseCase(repository: ref.watch(accountRepositoryProvider));
