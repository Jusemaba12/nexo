import 'package:nexo/features/settings/domain/repositories/amount_privacy_repository.dart';
import 'package:nexo/features/settings/infrastructure/di/settings_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'read_amount_privacy_use_case.g.dart';

/// Si las cifras de Inicio están ocultas; si no se puede leer, se ven.
class ReadAmountPrivacyUseCase {
  const ReadAmountPrivacyUseCase({required this._repository});

  final AmountPrivacyRepository _repository;

  bool call() => _repository.read().valueOrNull ?? false;
}

@Riverpod(keepAlive: true)
ReadAmountPrivacyUseCase readAmountPrivacyUseCase(Ref ref) =>
    ReadAmountPrivacyUseCase(
      repository: ref.watch(amountPrivacyRepositoryProvider),
    );
