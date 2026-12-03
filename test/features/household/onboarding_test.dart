import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/account/domain/entities/account_profile.dart';
import 'package:nexo/features/account/infrastructure/repositories/in_memory_account_repository.dart';
import 'package:nexo/features/auth/infrastructure/repositories/in_memory_auth_repository.dart';
import 'package:nexo/features/auth/infrastructure/repositories/in_memory_lock_repository.dart';
import 'package:nexo/features/household/infrastructure/repositories/in_memory_household_repository.dart';

import '../../helpers/app_harness.dart';

const String _email = 'ana@nexo.test';

/// Cuenta nueva en un teléfono sin PIN.
class _Backend {
  final InMemoryAuthRepository auth = InMemoryAuthRepository(
    signedIn: false,
    userIdValue: 'me',
  );
  final InMemoryAccountRepository account = InMemoryAccountRepository(
    profile: const AccountProfile(displayName: '', privacyAccepted: false),
  );
  final InMemoryHouseholdRepository household = InMemoryHouseholdRepository(
    userId: 'me',
  );
  final InMemoryLockRepository lock = InMemoryLockRepository();
}

Future<void> _pumpApp(WidgetTester tester, _Backend backend) => pumpNexoApp(
  tester,
  lock: backend.lock,
  auth: backend.auth,
  account: backend.account,
  household: backend.household,
  canInvite: true,
);

Future<void> _signIn(WidgetTester tester, {String code = '12345678'}) async {
  await tester.enterText(find.byType(TextFormField).first, _email);
  await tester.tap(find.text('Enviar código'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).last, code);
  await tester.tap(find.text('Entrar'));
  await tester.pumpAndSettle();
}

Future<void> _acceptPrivacy(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField), 'Ana');
  // Con el campo enfocado, la lista vuelve a él al desplazarse.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await scrollTo(tester, 'Acepto y continúo');
  await tester.tap(find.text('Acepto y continúo'));
  await tester.pumpAndSettle();
}

Future<void> _createPin(WidgetTester tester) async {
  expect(find.text('Creen su PIN'), findsOneWidget);
  await typePin(tester, testPin);
  await typePin(tester, testPin);
}

Future<void> _createHousehold(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField), 'Casa');
  await tester.tap(find.text('Crear hogar'));
  await tester.pumpAndSettle();
}

/// Hasta Inicio con un hogar recién creado.
Future<void> _onboard(WidgetTester tester, _Backend backend) async {
  await _pumpApp(tester, backend);
  await _signIn(tester);
  await _acceptPrivacy(tester);
  await _createPin(tester);
  await _createHousehold(tester);
}

Future<void> _openSettings(WidgetTester tester) async {
  await openSettings(tester);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('sin sesión abre la pantalla de acceso', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester, _Backend());
    expect(find.text('Entrar a NEXO'), findsOneWidget);
    expect(find.text('Su resumen financiero'), findsNothing);
  });

  testWidgets('un código incorrecto avisa y no entra', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester, _Backend());
    await _signIn(tester, code: InMemoryAuthRepository.rejectedCode);
    expect(
      find.text('El código no es correcto o caducó. Revísenlo o pidan otro.'),
      findsOneWidget,
    );
    expect(find.text('Entrar a NEXO'), findsOneWidget);
  });

  testWidgets('entrar, aviso, PIN obligatorio, crear el hogar e invitar', (
    WidgetTester tester,
  ) async {
    final _Backend backend = _Backend();
    await _pumpApp(tester, backend);

    await _signIn(tester);
    expect(find.text('Bienvenidos a NEXO'), findsOneWidget);

    // Sin nombre no se puede aceptar.
    await scrollTo(tester, 'Acepto y continúo');
    await tester.tap(find.text('Acepto y continúo'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Escriban su nombre.'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Escriban su nombre.'), findsOneWidget);

    await _acceptPrivacy(tester);
    expect(backend.account.profile.displayName, 'Ana');

    // El PIN va antes que el hogar y no se puede saltar.
    await _createPin(tester);
    expect(backend.lock.pin, testPin);
    expect(find.text('Su hogar'), findsOneWidget);

    await _createHousehold(tester);
    expect(find.text('Hola, Ana'), findsOneWidget);

    await _openSettings(tester);
    expect(find.text('Casa'), findsOneWidget);
    expect(find.text('1 miembro'), findsOneWidget);

    await tester.tap(find.text('Invitar a su pareja'));
    await tester.pumpAndSettle();
    expect(find.text('NXHG-7K2Q'), findsOneWidget);
  });

  testWidgets('unirse con el código de la pareja', (WidgetTester tester) async {
    final _Backend backend = _Backend();
    await _pumpApp(tester, backend);
    await _signIn(tester);
    await _acceptPrivacy(tester);
    await _createPin(tester);

    await tester.tap(find.text('Tengo un código'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'ABCD-EFGH');
    await tester.tap(find.text('Unirme'));
    await tester.pumpAndSettle();
    expect(
      find.text('El código no es válido, ya se usó o caducó. Pidan uno nuevo.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextFormField), 'nxhg-7k2q');
    await tester.tap(find.text('Unirme'));
    await tester.pumpAndSettle();
    expect(find.text('Hola, Ana'), findsOneWidget);

    await _openSettings(tester);
    expect(find.text('2 miembros'), findsOneWidget);
    expect(find.text('Pareja'), findsOneWidget);
    // Con el hogar lleno ya no se invita.
    expect(find.text('Invitar a su pareja'), findsNothing);
  });

  testWidgets('cambiar el nombre del hogar y el propio', (
    WidgetTester tester,
  ) async {
    final _Backend backend = _Backend();
    await _onboard(tester, backend);
    await _openSettings(tester);

    await tester.tap(find.text('Casa'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, '   ');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(
      find.text('Escriban un nombre de hasta 60 caracteres.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextFormField).last, 'Nuestro hogar');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(backend.household.household?.name, 'Nuestro hogar');
    expect(find.text('Nuestro hogar'), findsOneWidget);

    await scrollTo(tester, 'Su nombre');
    await tester.tap(find.text('Su nombre'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'Ana María');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(backend.account.profile.displayName, 'Ana María');

    await tester.tap(find.bySemanticsLabel('Inicio'));
    await tester.pumpAndSettle();
    expect(find.text('Hola, Ana María'), findsOneWidget);
  });

  testWidgets('cerrar sesión vuelve a pedir el PIN', (
    WidgetTester tester,
  ) async {
    final _Backend backend = _Backend();
    await _onboard(tester, backend);
    await _openSettings(tester);
    await scrollTo(tester, 'Cerrar sesión');
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Hola de nuevo'), findsOneWidget);
    // La cuenta sigue en el teléfono.
    expect(backend.auth.isSignedIn, isTrue);
    await typePin(tester, testPin);
    // Vuelve a la misma pantalla.
    expect(find.bySemanticsLabel('Hola de nuevo'), findsNothing);
    expect(find.text('Desvincular este teléfono'), findsOneWidget);
  });

  testWidgets('desvincular lleva a entrar con el correo y borra el PIN', (
    WidgetTester tester,
  ) async {
    final _Backend backend = _Backend();
    await _onboard(tester, backend);
    await _openSettings(tester);
    await scrollTo(tester, 'Desvincular este teléfono');
    await tester.tap(find.text('Desvincular este teléfono'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Desvincular'));
    await tester.pumpAndSettle();
    expect(find.text('Entrar a NEXO'), findsOneWidget);
    expect(backend.auth.isSignedIn, isFalse);
    expect(backend.lock.pin, isNull);
  });
}
