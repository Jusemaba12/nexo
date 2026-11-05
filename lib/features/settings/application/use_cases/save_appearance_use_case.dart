import 'package:nexo/features/settings/domain/entities/appearance.dart';
import 'package:nexo/features/settings/domain/repositories/appearance_repository.dart';
import 'package:nexo/features/settings/infrastructure/di/settings_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'save_appearance_use_case.g.dart';

class SaveAppearanceUseCase {
  const SaveAppearanceUseCase({required this._repository});

  final AppearanceRepository _repository;

  Future<Result<void>> call(Appearance appearance) =>
      _repository.save(appearance);
}

@Riverpod(keepAlive: true)
SaveAppearanceUseCase saveAppearanceUseCase(Ref ref) =>
    SaveAppearanceUseCase(repository: ref.watch(appearanceRepositoryProvider));
