import 'package:nexo/features/account/domain/repositories/account_repository.dart';
import 'package:nexo/features/account/infrastructure/di/account_providers.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'accept_privacy_use_case.g.dart';

/// Acepta el aviso de privacidad y guarda el nombre con el que el resto del
/// hogar verá a esta persona.
class AcceptPrivacyUseCase {
  const AcceptPrivacyUseCase({required this._repository, required this._clock});

  /// Igual que la columna `display_name`.
  static const int maxNameLength = 60;

  final AccountRepository _repository;
  final DateTime Function() _clock;

  Future<Result<void>> call({required String displayName}) => _repository
      .acceptPrivacy(displayName: displayName.trim(), acceptedAt: _clock());
}

@Riverpod(keepAlive: true)
AcceptPrivacyUseCase acceptPrivacyUseCase(Ref ref) => AcceptPrivacyUseCase(
  repository: ref.watch(accountRepositoryProvider),
  clock: ref.watch(clockProvider),
);
