// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'save_amount_privacy_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(saveAmountPrivacyUseCase)
final saveAmountPrivacyUseCaseProvider = SaveAmountPrivacyUseCaseProvider._();

final class SaveAmountPrivacyUseCaseProvider
    extends
        $FunctionalProvider<
          SaveAmountPrivacyUseCase,
          SaveAmountPrivacyUseCase,
          SaveAmountPrivacyUseCase
        >
    with $Provider<SaveAmountPrivacyUseCase> {
  SaveAmountPrivacyUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'saveAmountPrivacyUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$saveAmountPrivacyUseCaseHash();

  @$internal
  @override
  $ProviderElement<SaveAmountPrivacyUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SaveAmountPrivacyUseCase create(Ref ref) {
    return saveAmountPrivacyUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SaveAmountPrivacyUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SaveAmountPrivacyUseCase>(value),
    );
  }
}

String _$saveAmountPrivacyUseCaseHash() =>
    r'ed2b8bd19fa1b05e96282dac402e886e2c623498';
