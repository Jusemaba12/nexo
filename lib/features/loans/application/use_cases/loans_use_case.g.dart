// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loans_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(loansUseCase)
final loansUseCaseProvider = LoansUseCaseProvider._();

final class LoansUseCaseProvider
    extends $FunctionalProvider<LoansUseCase, LoansUseCase, LoansUseCase>
    with $Provider<LoansUseCase> {
  LoansUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'loansUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$loansUseCaseHash();

  @$internal
  @override
  $ProviderElement<LoansUseCase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LoansUseCase create(Ref ref) {
    return loansUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LoansUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LoansUseCase>(value),
    );
  }
}

String _$loansUseCaseHash() => r'5772a87b6065bb71f223e7387455cb0aed1320f7';
