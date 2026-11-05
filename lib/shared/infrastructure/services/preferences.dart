import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'preferences.g.dart';

/// Preferencias del teléfono, ya cargadas. `main` las abre antes de pintar
/// la primera pantalla (así el tema no parpadea) y sobrescribe este
/// provider; en los tests se usa `SharedPreferences.setMockInitialValues`.
@Riverpod(keepAlive: true)
SharedPreferencesWithCache sharedPreferences(Ref ref) =>
    throw StateError('sharedPreferencesProvider se sobrescribe en main');

/// Abre las preferencias del teléfono.
Future<SharedPreferencesWithCache> openPreferences() =>
    SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    );
