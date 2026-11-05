import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/auth/domain/entities/failed_attempts.dart';
import 'package:nexo/features/auth/domain/entities/lock_settings.dart';
import 'package:nexo/features/auth/infrastructure/repositories/secure_lock_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const FlutterSecureStorage storage = FlutterSecureStorage();

  Future<SecureLockRepository> open() async => SecureLockRepository(
    storage: storage,
    preferences: await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    ),
  );

  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('guarda un hash con sal, nunca el PIN', () async {
    final SecureLockRepository repository = await open();
    await repository.savePin('482915');
    final Map<String, String> stored = await storage.readAll(
      iOptions: SecureLockRepository.iosOptions,
    );
    expect(stored.values.join(), isNot(contains('482915')));
    expect((await repository.matches('482915')).valueOrNull, isTrue);
    expect((await repository.matches('482916')).valueOrNull, isFalse);
  });

  test('dos PIN iguales dan hashes distintos (sal aleatoria)', () async {
    final SecureLockRepository repository = await open();
    await repository.savePin('482915');
    final String? first = await storage.read(
      key: 'lock.pin',
      iOptions: SecureLockRepository.iosOptions,
    );
    await repository.savePin('482915');
    final String? second = await storage.read(
      key: 'lock.pin',
      iOptions: SecureLockRepository.iosOptions,
    );
    expect(first, isNot(second));
  });

  test('lee los ajustes y los intentos al volver a abrir', () async {
    final SecureLockRepository first = await open();
    expect((await first.read()).valueOrNull, LockSettings.off);
    await first.savePin('482915');
    await first.saveBiometrics(true);
    final FailedAttempts attempts = FailedAttempts(
      count: 5,
      lockedUntil: DateTime(2026, 11, 4, 9, 0, 30),
    );
    await first.saveAttempts(attempts);

    final SecureLockRepository second = await open();
    expect(
      (await second.read()).valueOrNull,
      const LockSettings(enabled: true, biometrics: true),
    );
    expect((await second.readAttempts()).valueOrNull, attempts);

    await second.clear();
    expect((await second.read()).valueOrNull, LockSettings.off);
    expect((await second.readAttempts()).valueOrNull, FailedAttempts.none);
  });

  test(
    'tras reinstalar (llavero con PIN, preferencias vacías) lo borra',
    () async {
      FlutterSecureStorage.setMockInitialValues(<String, String>{
        'lock.pin': '{"salt":"AA==","hash":"AA=="}',
      });
      final SecureLockRepository repository = await open();
      expect((await repository.read()).valueOrNull, LockSettings.off);
    },
  );
}
