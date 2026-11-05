// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'preferences.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Preferencias del teléfono, ya cargadas. `main` las abre antes de pintar
/// la primera pantalla (así el tema no parpadea) y sobrescribe este
/// provider; en los tests se usa `SharedPreferences.setMockInitialValues`.

@ProviderFor(sharedPreferences)
final sharedPreferencesProvider = SharedPreferencesProvider._();

/// Preferencias del teléfono, ya cargadas. `main` las abre antes de pintar
/// la primera pantalla (así el tema no parpadea) y sobrescribe este
/// provider; en los tests se usa `SharedPreferences.setMockInitialValues`.

final class SharedPreferencesProvider
    extends
        $FunctionalProvider<
          SharedPreferencesWithCache,
          SharedPreferencesWithCache,
          SharedPreferencesWithCache
        >
    with $Provider<SharedPreferencesWithCache> {
  /// Preferencias del teléfono, ya cargadas. `main` las abre antes de pintar
  /// la primera pantalla (así el tema no parpadea) y sobrescribe este
  /// provider; en los tests se usa `SharedPreferences.setMockInitialValues`.
  SharedPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharedPreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sharedPreferencesHash();

  @$internal
  @override
  $ProviderElement<SharedPreferencesWithCache> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SharedPreferencesWithCache create(Ref ref) {
    return sharedPreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SharedPreferencesWithCache value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SharedPreferencesWithCache>(value),
    );
  }
}

String _$sharedPreferencesHash() => r'd00809c38b84097d472ad061ea402a9bfe800551';
