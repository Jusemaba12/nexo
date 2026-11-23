// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_bank_email_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(reviewBankEmailUseCase)
final reviewBankEmailUseCaseProvider = ReviewBankEmailUseCaseProvider._();

final class ReviewBankEmailUseCaseProvider
    extends
        $FunctionalProvider<
          ReviewBankEmailUseCase,
          ReviewBankEmailUseCase,
          ReviewBankEmailUseCase
        >
    with $Provider<ReviewBankEmailUseCase> {
  ReviewBankEmailUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reviewBankEmailUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reviewBankEmailUseCaseHash();

  @$internal
  @override
  $ProviderElement<ReviewBankEmailUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReviewBankEmailUseCase create(Ref ref) {
    return reviewBankEmailUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReviewBankEmailUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReviewBankEmailUseCase>(value),
    );
  }
}

String _$reviewBankEmailUseCaseHash() =>
    r'407b850808517c8c79fdbd79f0757b780cc9f331';
