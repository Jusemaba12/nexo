import 'package:nexo/features/settings/domain/entities/appearance.dart';
import 'package:nexo/features/settings/domain/repositories/appearance_repository.dart';
import 'package:nexo/features/settings/infrastructure/di/settings_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'read_appearance_use_case.g.dart';

/// La apariencia elegida; si nunca se eligió o no se puede leer, la
/// inicial (oscuro).
class ReadAppearanceUseCase {
  const ReadAppearanceUseCase({required this._repository});

  final AppearanceRepository _repository;

  Appearance call() => _repository.read().valueOrNull ?? Appearance.initial;
}

@Riverpod(keepAlive: true)
ReadAppearanceUseCase readAppearanceUseCase(Ref ref) =>
    ReadAppearanceUseCase(repository: ref.watch(appearanceRepositoryProvider));
