// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reverse_transaction_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(reverseTransactionUseCase)
final reverseTransactionUseCaseProvider = ReverseTransactionUseCaseProvider._();

final class ReverseTransactionUseCaseProvider
    extends
        $FunctionalProvider<
          ReverseTransactionUseCase,
          ReverseTransactionUseCase,
          ReverseTransactionUseCase
        >
    with $Provider<ReverseTransactionUseCase> {
  ReverseTransactionUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reverseTransactionUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reverseTransactionUseCaseHash();

  @$internal
  @override
  $ProviderElement<ReverseTransactionUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReverseTransactionUseCase create(Ref ref) {
    return reverseTransactionUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReverseTransactionUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReverseTransactionUseCase>(value),
    );
  }
}

String _$reverseTransactionUseCaseHash() =>
    r'62463e0e18df19e1daa0df9b299177d7e61fb28d';
