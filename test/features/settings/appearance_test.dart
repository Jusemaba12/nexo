import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/settings/domain/entities/appearance.dart';
import 'package:nexo/features/settings/infrastructure/di/settings_providers.dart';
import 'package:nexo/features/settings/infrastructure/repositories/in_memory_appearance_repository.dart';
import 'package:nexo/features/settings/infrastructure/repositories/preferences_appearance_repository.dart';
import 'package:nexo/features/settings/presentation/providers/appearance/appearance_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  test('sin elegir nada, la app es oscura', () {
    final ProviderContainer container = ProviderContainer.test(
      overrides: <Override>[
        appearanceRepositoryProvider.overrideWithValue(
          InMemoryAppearanceRepository(),
        ),
      ],
    );
    expect(container.read(appearanceControllerProvider), Appearance.dark);
  });

  test('elegir una apariencia la guarda y la aplica', () async {
    final InMemoryAppearanceRepository repository =
        InMemoryAppearanceRepository();
    final ProviderContainer container = ProviderContainer.test(
      overrides: <Override>[
        appearanceRepositoryProvider.overrideWithValue(repository),
      ],
    );
    await container
        .read(appearanceControllerProvider.notifier)
        .select(Appearance.light);
    expect(container.read(appearanceControllerProvider), Appearance.light);
    expect(repository.read().valueOrNull, Appearance.light);
  });

  group('en las preferencias del teléfono', () {
    setUp(() {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
    });

    test('guarda y vuelve a leer la apariencia', () async {
      final PreferencesAppearanceRepository first =
          PreferencesAppearanceRepository(
            preferences: await SharedPreferencesWithCache.create(
              cacheOptions: const SharedPreferencesWithCacheOptions(),
            ),
          );
      expect(first.read().valueOrNull, isNull);
      expect((await first.save(Appearance.system)).isOk, isTrue);

      // Como al abrir la app otra vez.
      final PreferencesAppearanceRepository second =
          PreferencesAppearanceRepository(
            preferences: await SharedPreferencesWithCache.create(
              cacheOptions: const SharedPreferencesWithCacheOptions(),
            ),
          );
      expect(second.read().valueOrNull, Appearance.system);
    });
  });
}
