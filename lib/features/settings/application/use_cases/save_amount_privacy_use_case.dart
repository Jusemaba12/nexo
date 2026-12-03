import 'package:nexo/features/settings/domain/repositories/amount_privacy_repository.dart';
import 'package:nexo/features/settings/infrastructure/di/settings_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'save_amount_privacy_use_case.g.dart';

class SaveAmountPrivacyUseCase {
  const SaveAmountPrivacyUseCase({required this._repository});

  final AmountPrivacyRepository _repository;

  Future<Result<void>> call({required bool hidden}) =>
      _repository.save(hidden: hidden);
}

@Riverpod(keepAlive: true)
SaveAmountPrivacyUseCase saveAmountPrivacyUseCase(Ref ref) =>
    SaveAmountPrivacyUseCase(
      repository: ref.watch(amountPrivacyRepositoryProvider),
    );
