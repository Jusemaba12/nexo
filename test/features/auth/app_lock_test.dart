import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/auth/domain/entities/biometric_kind.dart';
import 'package:nexo/features/auth/infrastructure/repositories/in_memory_auth_repository.dart';
import 'package:nexo/features/auth/infrastructure/repositories/in_memory_lock_repository.dart';
import 'package:nexo/features/auth/infrastructure/services/in_memory_biometric_authenticator.dart';

import '../../helpers/app_harness.dart';

const String _home = 'Su resumen financiero';
const String _locked = 'NEXO está bloqueado';

late DateTime _now;

DateTime _clock() => _now;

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

  testWidgets('sin PIN en el teléfono pide crearlo', (
    WidgetTester tester,
  ) async {
    final InMemoryLockRepository lock = InMemoryLockRepository();
    await pumpNexoApp(tester, lock: lock);
    expect(find.text('Creen su PIN'), findsOneWidget);
    expect(find.text(_home), findsNothing);

    await typePin(tester, '1234');
    expect(
      find.text(
        'Ese PIN es fácil de adivinar. Eviten los números repetidos o '
        'seguidos.',
      ),
      findsOneWidget,
    );
    await typePin(tester, testPin);
    expect(find.text('Repitan el PIN nuevo'), findsOneWidget);
    await typePin(tester, '7150');
    expect(
      find.text('Los PIN no coinciden. Escriban el nuevo otra vez.'),
      findsOneWidget,
    );
    await typePin(tester, testPin);
    await typePin(tester, testPin);
    // Sin biometría en el teléfono no hay oferta: directo a Inicio.
    expect(find.text(_home), findsOneWidget);
    expect(lock.pin, testPin);
  });

  testWidgets('al crear el PIN ofrece la huella y la deja activada', (
    WidgetTester tester,
  ) async {
    final InMemoryLockRepository lock = InMemoryLockRepository();
    final InMemoryBiometricAuthenticator biometrics =
        InMemoryBiometricAuthenticator(kind: BiometricKind.fingerprint);
    await pumpNexoApp(tester, lock: lock, biometrics: biometrics);
    await typePin(tester, testPin);
    await typePin(tester, testPin);
    // En el test la plataforma es Android: «huella».
    expect(find.text('¿Desbloquear con huella?'), findsOneWidget);
    await tester.tap(find.text('Usar huella'));
    await tester.pumpAndSettle();
    expect(biometrics.requests, 1);
    expect(lock.pin, testPin);
    expect(lock.biometrics, isTrue);
    expect(find.text(_home), findsOneWidget);
  });

  testWidgets('«Ahora no» crea el PIN sin biometría', (
    WidgetTester tester,
  ) async {
    final InMemoryLockRepository lock = InMemoryLockRepository();
    await pumpNexoApp(
      tester,
      lock: lock,
      biometrics: InMemoryBiometricAuthenticator(kind: BiometricKind.face),
    );
    await typePin(tester, testPin);
    await typePin(tester, testPin);
    await tester.tap(find.text('Ahora no'));
    await tester.pumpAndSettle();
    expect(lock.pin, testPin);
    expect(lock.biometrics, isFalse);
    expect(find.text(_home), findsOneWidget);
  });

  testWidgets('con PIN abre bloqueada y el PIN correcto entra', (
    WidgetTester tester,
  ) async {
    await pumpNexoApp(tester);
    expect(find.bySemanticsLabel(_locked), findsOneWidget);
    expect(find.text(_home), findsNothing);
    expect(find.bySemanticsLabel('0 de 4 dígitos'), findsOneWidget);

    await typePin(tester, testPin);
    expect(find.bySemanticsLabel(_locked), findsNothing);
    expect(find.text(_home), findsOneWidget);
  });

  testWidgets('un PIN incorrecto avisa cuántos intentos quedan', (
    WidgetTester tester,
  ) async {
    await pumpNexoApp(tester);
    await typePin(tester, '0001');
    expect(
      find.text(
        'PIN incorrecto. Quedan 4 intentos antes de tener que esperar.',
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(_locked), findsOneWidget);
  });

  testWidgets('con Face ID activado no lo pide solo: espera al botón', (
    WidgetTester tester,
  ) async {
    final InMemoryBiometricAuthenticator biometrics =
        InMemoryBiometricAuthenticator(kind: BiometricKind.face);
    await pumpNexoApp(
      tester,
      lock: InMemoryLockRepository(pin: testPin, biometrics: true),
      biometrics: biometrics,
    );
    expect(biometrics.requests, 0);
    expect(find.bySemanticsLabel(_locked), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(RegExp('^Usar ')));
    await tester.pumpAndSettle();
    expect(biometrics.requests, 1);
    expect(find.text(_home), findsOneWidget);
  });

  testWidgets('«Cerrar sesión» de Ajustes vuelve a pedir el PIN', (
    WidgetTester tester,
  ) async {
    await pumpNexoApp(tester, lock: InMemoryLockRepository(pin: testPin));
    await typePin(tester, testPin);
    expect(find.bySemanticsLabel(_locked), findsNothing);
    await openSettings(tester);
    await tester.pumpAndSettle();
    await scrollTo(tester, 'Cerrar sesión');
    await tester.ensureVisible(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(_locked), findsOneWidget);
  });

  testWidgets('si se cancela la biometría queda el PIN y el botón', (
    WidgetTester tester,
  ) async {
    final InMemoryBiometricAuthenticator biometrics =
        InMemoryBiometricAuthenticator(
          kind: BiometricKind.fingerprint,
          succeeds: false,
        );
    await pumpNexoApp(
      tester,
      lock: InMemoryLockRepository(pin: testPin, biometrics: true),
      biometrics: biometrics,
    );
    expect(find.bySemanticsLabel(_locked), findsOneWidget);
    biometrics.succeeds = true;
    await tester.tap(find.bySemanticsLabel('Usar huella'));
    await tester.pumpAndSettle();
    expect(find.text(_home), findsOneWidget);
  });

  testWidgets('vuelve a pedir el PIN tras un minuto en segundo plano', (
    WidgetTester tester,
  ) async {
    await pumpNexoApp(tester, clock: _clock);
    await typePin(tester, testPin);

    await _background(tester, away: const Duration(seconds: 30));
    expect(find.text(_home), findsOneWidget);

    await _background(tester, away: const Duration(minutes: 2));
    expect(find.bySemanticsLabel(_locked), findsOneWidget);
  });

  testWidgets('fuera de primer plano tapa la app', (WidgetTester tester) async {
    await pumpUnlockedApp(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.text('NEXO'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text('NEXO'), findsNothing);
  });

  testWidgets('cambiar el PIN pide el actual', (WidgetTester tester) async {
    final InMemoryLockRepository lock = InMemoryLockRepository(pin: testPin);
    await pumpNexoApp(tester, lock: lock);
    await typePin(tester, testPin);
    await openSettings(tester);
    await tester.pumpAndSettle();
    await scrollTo(tester, 'Cambiar PIN');
    await tester.tap(find.text('Cambiar PIN'));
    await tester.pumpAndSettle();

    await typePin(tester, '0001');
    expect(find.textContaining('PIN incorrecto'), findsOneWidget);
    await typePin(tester, testPin);
    await typePin(tester, '7150');
    await typePin(tester, '7150');
    expect(find.text('PIN cambiado'), findsOneWidget);
    expect(lock.pin, '7150');
  });

  testWidgets('olvidar el PIN permite desvincular y volver a entrar', (
    WidgetTester tester,
  ) async {
    final InMemoryLockRepository lock = InMemoryLockRepository(pin: testPin);
    final InMemoryAuthRepository auth = InMemoryAuthRepository(
      email: 'ana@nexo.test',
    );
    await pumpNexoApp(tester, lock: lock, auth: auth);
    await tester.ensureVisible(find.text('¿Olvidaron el PIN?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('¿Olvidaron el PIN?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Desvincular este teléfono'));
    await tester.pumpAndSettle();
    expect(lock.pin, isNull);
    expect(auth.isSignedIn, isFalse);
    expect(find.text('Entrar a NEXO'), findsOneWidget);
  });
}
