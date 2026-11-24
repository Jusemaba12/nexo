// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'forecast_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(forecastUseCase)
final forecastUseCaseProvider = ForecastUseCaseProvider._();

final class ForecastUseCaseProvider
    extends
        $FunctionalProvider<ForecastUseCase, ForecastUseCase, ForecastUseCase>
    with $Provider<ForecastUseCase> {
  ForecastUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'forecastUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$forecastUseCaseHash();

  @$internal
  @override
  $ProviderElement<ForecastUseCase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ForecastUseCase create(Ref ref) {
    return forecastUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ForecastUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ForecastUseCase>(value),
    );
  }
}

String _$forecastUseCaseHash() => r'5acf64d0b9cf9da32074e1813ad30739caf19968';
