// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'read_amount_privacy_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(readAmountPrivacyUseCase)
final readAmountPrivacyUseCaseProvider = ReadAmountPrivacyUseCaseProvider._();

final class ReadAmountPrivacyUseCaseProvider
    extends
        $FunctionalProvider<
          ReadAmountPrivacyUseCase,
          ReadAmountPrivacyUseCase,
          ReadAmountPrivacyUseCase
        >
    with $Provider<ReadAmountPrivacyUseCase> {
  ReadAmountPrivacyUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readAmountPrivacyUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readAmountPrivacyUseCaseHash();

  @$internal
  @override
  $ProviderElement<ReadAmountPrivacyUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReadAmountPrivacyUseCase create(Ref ref) {
    return readAmountPrivacyUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReadAmountPrivacyUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReadAmountPrivacyUseCase>(value),
    );
  }
}

String _$readAmountPrivacyUseCaseHash() =>
    r'e28cc1bdf15173b956ba6c0ef5b8163f55651d31';
