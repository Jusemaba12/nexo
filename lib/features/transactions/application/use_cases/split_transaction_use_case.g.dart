// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'split_transaction_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(splitTransactionUseCase)
final splitTransactionUseCaseProvider = SplitTransactionUseCaseProvider._();

final class SplitTransactionUseCaseProvider
    extends
        $FunctionalProvider<
          SplitTransactionUseCase,
          SplitTransactionUseCase,
          SplitTransactionUseCase
        >
    with $Provider<SplitTransactionUseCase> {
  SplitTransactionUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'splitTransactionUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$splitTransactionUseCaseHash();

  @$internal
  @override
  $ProviderElement<SplitTransactionUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SplitTransactionUseCase create(Ref ref) {
    return splitTransactionUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SplitTransactionUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SplitTransactionUseCase>(value),
    );
  }
}

String _$splitTransactionUseCaseHash() =>
    r'6e9df274b1265b5158266e245087432988e845b8';
