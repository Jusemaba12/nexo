// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'record_balance_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(recordBalanceUseCase)
final recordBalanceUseCaseProvider = RecordBalanceUseCaseProvider._();

final class RecordBalanceUseCaseProvider
    extends
        $FunctionalProvider<
          RecordBalanceUseCase,
          RecordBalanceUseCase,
          RecordBalanceUseCase
        >
    with $Provider<RecordBalanceUseCase> {
  RecordBalanceUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recordBalanceUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recordBalanceUseCaseHash();

  @$internal
  @override
  $ProviderElement<RecordBalanceUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecordBalanceUseCase create(Ref ref) {
    return recordBalanceUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecordBalanceUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecordBalanceUseCase>(value),
    );
  }
}

String _$recordBalanceUseCaseHash() =>
    r'21a877cf9490bafd15d573e366950752034c3f8f';
