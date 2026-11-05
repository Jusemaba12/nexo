// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'set_biometrics_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(setBiometricsUseCase)
final setBiometricsUseCaseProvider = SetBiometricsUseCaseProvider._();

final class SetBiometricsUseCaseProvider
    extends
        $FunctionalProvider<
          SetBiometricsUseCase,
          SetBiometricsUseCase,
          SetBiometricsUseCase
        >
    with $Provider<SetBiometricsUseCase> {
  SetBiometricsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'setBiometricsUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$setBiometricsUseCaseHash();

  @$internal
  @override
  $ProviderElement<SetBiometricsUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SetBiometricsUseCase create(Ref ref) {
    return setBiometricsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SetBiometricsUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SetBiometricsUseCase>(value),
    );
  }
}

String _$setBiometricsUseCaseHash() =>
    r'32ee4ab6e9accc511fc26d82c45e56cdf4196dd1';
