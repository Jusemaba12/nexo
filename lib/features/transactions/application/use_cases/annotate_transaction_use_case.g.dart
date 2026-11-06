// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'annotate_transaction_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(annotateTransactionUseCase)
final annotateTransactionUseCaseProvider =
    AnnotateTransactionUseCaseProvider._();

final class AnnotateTransactionUseCaseProvider
    extends
        $FunctionalProvider<
          AnnotateTransactionUseCase,
          AnnotateTransactionUseCase,
          AnnotateTransactionUseCase
        >
    with $Provider<AnnotateTransactionUseCase> {
  AnnotateTransactionUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'annotateTransactionUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$annotateTransactionUseCaseHash();

  @$internal
  @override
  $ProviderElement<AnnotateTransactionUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AnnotateTransactionUseCase create(Ref ref) {
    return annotateTransactionUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AnnotateTransactionUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AnnotateTransactionUseCase>(value),
    );
  }
}

String _$annotateTransactionUseCaseHash() =>
    r'fcc3360dab5a28cedceefb56bf8f2ccedcea537e';
