import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/auth/application/use_cases/change_pin_use_case.dart';
import 'package:nexo/features/auth/application/use_cases/set_biometrics_use_case.dart';
import 'package:nexo/features/auth/application/use_cases/set_up_pin_use_case.dart';
import 'package:nexo/features/auth/application/use_cases/unlink_device_use_case.dart';
import 'package:nexo/features/auth/application/use_cases/verify_pin_use_case.dart';
import 'package:nexo/features/auth/domain/entities/biometric_kind.dart';
import 'package:nexo/features/auth/domain/entities/failed_attempts.dart';
import 'package:nexo/features/auth/domain/failures/lock_failures.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/features/auth/infrastructure/repositories/in_memory_auth_repository.dart';
import 'package:nexo/features/auth/infrastructure/repositories/in_memory_lock_repository.dart';
import 'package:nexo/features/auth/infrastructure/services/in_memory_biometric_authenticator.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';

const String _pin = '4829';

void main() {
  late InMemoryLockRepository repository;
  late InMemoryBiometricAuthenticator biometrics;
  late DateTime now;
  late ProviderContainer container;

  setUp(() {
    repository = InMemoryLockRepository();
    biometrics = InMemoryBiometricAuthenticator(kind: BiometricKind.face);
    now = DateTime(2026, 11, 4, 9);
    container = ProviderContainer.test(
      overrides: <Override>[
        lockRepositoryProvider.overrideWithValue(repository),
        biometricAuthenticatorProvider.overrideWithValue(biometrics),
        clockProvider.overrideWithValue(() => now),
      ],
    );
  });

  Failure? failureOf(Result<void> result) => result.failureOrNull;

  group('crear el PIN', () {
    test('lo guarda si es válido y la confirmación coincide', () async {
      final Result<void> result = await container
          .read(setUpPinUseCaseProvider)
          .call(pin: _pin, confirmation: _pin);
      expect(result.isOk, isTrue);
      expect(repository.pin, _pin);
    });

    test(
      'rechaza formatos raros, PIN débiles y confirmaciones distintas',
      () async {
        final SetUpPinUseCase setUp = container.read(setUpPinUseCaseProvider);
        expect(
          failureOf(await setUp(pin: '482', confirmation: '482')),
          const InvalidPinFailure(),
        );
        expect(
          failureOf(await setUp(pin: '1234', confirmation: '1234')),
          const WeakPinFailure(),
        );
        expect(
          failureOf(await setUp(pin: _pin, confirmation: '4830')),
          const PinMismatchFailure(),
        );
        expect(repository.pin, isNull);
      },
    );
  });

  test('al crearlo puede quedar activada la biometría', () async {
    expect(
      (await container
              .read(setUpPinUseCaseProvider)
              .call(pin: _pin, confirmation: _pin, biometrics: true))
          .isOk,
      isTrue,
    );
    expect(repository.biometrics, isTrue);
  });

  test('desvincular cierra la sesión y borra el PIN', () async {
    final InMemoryAuthRepository auth = InMemoryAuthRepository();
    repository
      ..pin = _pin
      ..biometrics = true;
    final UnlinkDeviceUseCase unlink = UnlinkDeviceUseCase(
      auth: auth,
      lock: repository,
    );
    expect((await unlink()).isOk, isTrue);
    expect(auth.isSignedIn, isFalse);
    expect(repository.pin, isNull);
    expect(repository.biometrics, isFalse);
  });

  group('comprobar el PIN', () {
    setUp(() => repository.pin = _pin);

    test('el correcto entra y reinicia los fallos', () async {
      repository.attempts = const FailedAttempts(count: 3);
      expect(
        (await container.read(verifyPinUseCaseProvider)(_pin)).isOk,
        isTrue,
      );
      expect(repository.attempts, FailedAttempts.none);
    });

    test('cuenta los intentos que quedan', () async {
      final VerifyPinUseCase verify = container.read(verifyPinUseCaseProvider);
      expect(
        failureOf(await verify('0001')),
        const WrongPinFailure(remaining: 4),
      );
      expect(
        failureOf(await verify('0002')),
        const WrongPinFailure(remaining: 3),
      );
    });

    test(
      'al quinto fallo hay que esperar, incluso con el PIN correcto',
      () async {
        final VerifyPinUseCase verify = container.read(
          verifyPinUseCaseProvider,
        );
        for (int i = 0; i < 4; i++) {
          await verify('0001');
        }
        final DateTime until = now.add(const Duration(seconds: 30));
        expect(failureOf(await verify('0001')), PinLockedFailure(until: until));
        expect(failureOf(await verify(_pin)), PinLockedFailure(until: until));

        now = now.add(const Duration(seconds: 31));
        expect((await verify(_pin)).isOk, isTrue);
      },
    );

    test('tras esperar, un nuevo fallo alarga la espera', () async {
      repository.attempts = FailedAttempts(
        count: 5,
        lockedUntil: now.subtract(const Duration(seconds: 1)),
      );
      expect(
        failureOf(await container.read(verifyPinUseCaseProvider)('0001')),
        PinLockedFailure(until: now.add(const Duration(minutes: 1))),
      );
    });
  });

  test('cambiar el PIN pide el actual', () async {
    repository.pin = _pin;
    final ChangePinUseCase change = container.read(changePinUseCaseProvider);
    expect(
      failureOf(
        await change(current: '0001', pin: '7150', confirmation: '7150'),
      ),
      const WrongPinFailure(remaining: 4),
    );
    expect(repository.pin, _pin);
    expect(
      (await change(current: _pin, pin: '7150', confirmation: '7150')).isOk,
      isTrue,
    );
    expect(repository.pin, '7150');
  });

  group('huella o rostro', () {
    setUp(() => repository.pin = _pin);

    test('para activarla la pide una vez', () async {
      final SetBiometricsUseCase set = container.read(
        setBiometricsUseCaseProvider,
      );
      biometrics.succeeds = false;
      expect(
        failureOf(await set(enabled: true, reason: 'x')),
        const BiometricsCancelledFailure(),
      );
      expect(repository.biometrics, isFalse);

      biometrics.succeeds = true;
      expect((await set(enabled: true, reason: 'x')).isOk, isTrue);
      expect(repository.biometrics, isTrue);
      expect(biometrics.requests, 2);
    });

    test('sin biometría en el teléfono no se puede activar', () async {
      final ProviderContainer without = ProviderContainer.test(
        overrides: <Override>[
          lockRepositoryProvider.overrideWithValue(repository),
          biometricAuthenticatorProvider.overrideWithValue(
            InMemoryBiometricAuthenticator(),
          ),
        ],
      );
      expect(
        failureOf(
          await without
              .read(setBiometricsUseCaseProvider)
              .call(enabled: true, reason: 'x'),
        ),
        const BiometricsUnavailableFailure(),
      );
    });
  });
}
