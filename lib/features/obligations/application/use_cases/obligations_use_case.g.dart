// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'obligations_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(obligationsUseCase)
final obligationsUseCaseProvider = ObligationsUseCaseProvider._();

final class ObligationsUseCaseProvider
    extends
        $FunctionalProvider<
          ObligationsUseCase,
          ObligationsUseCase,
          ObligationsUseCase
        >
    with $Provider<ObligationsUseCase> {
  ObligationsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'obligationsUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$obligationsUseCaseHash();

  @$internal
  @override
  $ProviderElement<ObligationsUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ObligationsUseCase create(Ref ref) {
    return obligationsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ObligationsUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ObligationsUseCase>(value),
    );
  }
}

String _$obligationsUseCaseHash() =>
    r'530df00e0b6e8b6a9fcc5ce3db9bf8c365b818f6';
