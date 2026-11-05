import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/app.dart';
import 'package:nexo/features/auth/domain/entities/biometric_kind.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/features/auth/infrastructure/repositories/in_memory_lock_repository.dart';
import 'package:nexo/features/auth/infrastructure/services/in_memory_biometric_authenticator.dart';
import 'package:nexo/features/settings/infrastructure/di/settings_providers.dart';
import 'package:nexo/features/settings/infrastructure/repositories/in_memory_appearance_repository.dart';
import 'package:nexo/shared/application/services/clock.dart';

const String _pin = '482915';
const String _home = 'Su resumen financiero';
const String _locked = 'NEXO está bloqueado';

late DateTime _now;

Future<void> _pumpApp(
  WidgetTester tester, {
  required InMemoryLockRepository lock,
  InMemoryBiometricAuthenticator? biometrics,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        appearanceRepositoryProvider.overrideWithValue(
          InMemoryAppearanceRepository(),
        ),
        lockRepositoryProvider.overrideWithValue(lock),
        biometricAuthenticatorProvider.overrideWithValue(
          biometrics ?? InMemoryBiometricAuthenticator(),
        ),
        clockProvider.overrideWithValue(() => _now),
      ],
      child: const NexoApp(locale: Locale('es')),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String pin) async {
  for (final String digit in pin.split('')) {
    await tester.tap(find.bySemanticsLabel(digit));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// Lleva la app a segundo plano y la trae de vuelta tras [away].
Future<void> _background(WidgetTester tester, {required Duration away}) async {
  for (final AppLifecycleState state in <AppLifecycleState>[
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
  await tester.pump();
  _now = _now.add(away);
  for (final AppLifecycleState state in <AppLifecycleState>[
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => _now = DateTime(2026, 11, 4, 9));

  testWidgets('sin PIN la app abre directamente', (WidgetTester tester) async {
    await _pumpApp(tester, lock: InMemoryLockRepository());
    expect(find.text(_home), findsOneWidget);
    expect(find.text(_locked), findsNothing);
  });

  testWidgets('con PIN abre bloqueada y el PIN correcto entra', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester, lock: InMemoryLockRepository(pin: _pin));
    expect(find.text(_locked), findsOneWidget);
    expect(find.text(_home), findsNothing);

    await _type(tester, _pin);
    expect(find.text(_locked), findsNothing);
    expect(find.text(_home), findsOneWidget);
  });

  testWidgets('un PIN incorrecto avisa cuántos intentos quedan', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester, lock: InMemoryLockRepository(pin: _pin));
    await _type(tester, '000001');
    expect(
      find.text(
        'PIN incorrecto. Quedan 4 intentos antes de tener que esperar.',
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('0 de 6 dígitos'), findsOneWidget);
    expect(find.text(_locked), findsOneWidget);
  });

  testWidgets('con Face ID activado lo pide al abrir', (
    WidgetTester tester,
  ) async {
    final InMemoryBiometricAuthenticator biometrics =
        InMemoryBiometricAuthenticator(kind: BiometricKind.face);
    await _pumpApp(
      tester,
      lock: InMemoryLockRepository(pin: _pin, biometrics: true),
      biometrics: biometrics,
    );
    expect(biometrics.requests, 1);
    expect(find.text(_home), findsOneWidget);
  });

  testWidgets('si se cancela la biometría queda el PIN y el botón', (
    WidgetTester tester,
  ) async {
    final InMemoryBiometricAuthenticator biometrics =
        InMemoryBiometricAuthenticator(
          kind: BiometricKind.fingerprint,
          succeeds: false,
        );
    await _pumpApp(
      tester,
      lock: InMemoryLockRepository(pin: _pin, biometrics: true),
      biometrics: biometrics,
    );
    expect(find.text(_locked), findsOneWidget);
    // En el test la plataforma es Android: «huella».
    biometrics.succeeds = true;
    await tester.tap(find.bySemanticsLabel('Usar huella'));
    await tester.pumpAndSettle();
    expect(find.text(_home), findsOneWidget);
  });

  testWidgets('vuelve a pedir el PIN tras un minuto en segundo plano', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester, lock: InMemoryLockRepository(pin: _pin));
    await _type(tester, _pin);

    await _background(tester, away: const Duration(seconds: 30));
    expect(find.text(_home), findsOneWidget);

    await _background(tester, away: const Duration(minutes: 2));
    expect(find.text(_locked), findsOneWidget);
  });

  testWidgets('fuera de primer plano tapa la app', (WidgetTester tester) async {
    await _pumpApp(tester, lock: InMemoryLockRepository());
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.text('NEXO'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text('NEXO'), findsNothing);
  });

  testWidgets('se activa desde Ajustes con PIN y confirmación', (
    WidgetTester tester,
  ) async {
    final InMemoryLockRepository lock = InMemoryLockRepository();
    await _pumpApp(tester, lock: lock);
    await tester.tap(find.bySemanticsLabel('Ajustes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bloqueo con PIN'));
    await tester.pumpAndSettle();

    await _type(tester, '123456');
    expect(
      find.text(
        'Ese PIN es fácil de adivinar. Eviten los números repetidos o '
        'seguidos.',
      ),
      findsOneWidget,
    );

    await _type(tester, _pin);
    expect(find.text('Repitan el PIN nuevo'), findsOneWidget);
    await _type(tester, '715038');
    expect(
      find.text('Los PIN no coinciden. Escriban el nuevo otra vez.'),
      findsOneWidget,
    );

    await _type(tester, _pin);
    await _type(tester, _pin);
    expect(find.text('Bloqueo activado'), findsOneWidget);
    expect(find.text('Cambiar PIN'), findsOneWidget);
    expect(lock.pin, _pin);
  });

  testWidgets('desactivar el bloqueo pide el PIN', (WidgetTester tester) async {
    final InMemoryLockRepository lock = InMemoryLockRepository(pin: _pin);
    await _pumpApp(tester, lock: lock);
    await _type(tester, _pin);
    await tester.tap(find.bySemanticsLabel('Ajustes'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Desactivar bloqueo'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Desactivar bloqueo'));
    await tester.pumpAndSettle();
    await _type(tester, _pin);
    expect(find.text('Bloqueo desactivado'), findsOneWidget);
    expect(lock.pin, isNull);
  });
}
