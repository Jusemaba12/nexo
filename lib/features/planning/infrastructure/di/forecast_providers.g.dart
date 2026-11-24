// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'forecast_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(forecastRepository)
final forecastRepositoryProvider = ForecastRepositoryProvider._();

final class ForecastRepositoryProvider
    extends
        $FunctionalProvider<
          ForecastRepository,
          ForecastRepository,
          ForecastRepository
        >
    with $Provider<ForecastRepository> {
  ForecastRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'forecastRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$forecastRepositoryHash();

  @$internal
  @override
  $ProviderElement<ForecastRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ForecastRepository create(Ref ref) {
    return forecastRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ForecastRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ForecastRepository>(value),
    );
  }
}

String _$forecastRepositoryHash() =>
    r'bc0bbfe71dbc08d1e2e006e7c0250f10061e4c40';
