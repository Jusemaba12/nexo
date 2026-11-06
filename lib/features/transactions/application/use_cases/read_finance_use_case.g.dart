// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'read_finance_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(readFinanceUseCase)
final readFinanceUseCaseProvider = ReadFinanceUseCaseProvider._();

final class ReadFinanceUseCaseProvider
    extends
        $FunctionalProvider<
          ReadFinanceUseCase,
          ReadFinanceUseCase,
          ReadFinanceUseCase
        >
    with $Provider<ReadFinanceUseCase> {
  ReadFinanceUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readFinanceUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readFinanceUseCaseHash();

  @$internal
  @override
  $ProviderElement<ReadFinanceUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReadFinanceUseCase create(Ref ref) {
    return readFinanceUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReadFinanceUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReadFinanceUseCase>(value),
    );
  }
}

String _$readFinanceUseCaseHash() =>
    r'4f215b9c1cbbed9702b5736c8606e2e29cec7c51';
