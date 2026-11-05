import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/app.dart';
import 'package:nexo/features/account/domain/entities/account_profile.dart';
import 'package:nexo/features/account/infrastructure/di/account_providers.dart';
import 'package:nexo/features/account/infrastructure/repositories/in_memory_account_repository.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/features/auth/infrastructure/repositories/in_memory_auth_repository.dart';
import 'package:nexo/features/auth/infrastructure/repositories/in_memory_lock_repository.dart';
import 'package:nexo/features/auth/infrastructure/services/in_memory_biometric_authenticator.dart';
import 'package:nexo/features/household/application/use_cases/invite_member_use_case.dart';
import 'package:nexo/features/household/infrastructure/di/household_providers.dart';
import 'package:nexo/features/household/infrastructure/repositories/in_memory_household_repository.dart';
import 'package:nexo/features/settings/infrastructure/di/settings_providers.dart';
import 'package:nexo/features/settings/infrastructure/repositories/in_memory_appearance_repository.dart';

const String _email = 'ana@nexo.test';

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
}

Future<void> _pumpApp(WidgetTester tester, _Backend backend) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        appearanceRepositoryProvider.overrideWithValue(
          InMemoryAppearanceRepository(),
        ),
        lockRepositoryProvider.overrideWithValue(InMemoryLockRepository()),
        biometricAuthenticatorProvider.overrideWithValue(
          InMemoryBiometricAuthenticator(),
        ),
        authRepositoryProvider.overrideWithValue(backend.auth),
        accountRepositoryProvider.overrideWithValue(backend.account),
        householdRepositoryProvider.overrideWithValue(backend.household),
        // Como con servidor: se puede invitar.
        inviteMemberUseCaseProvider.overrideWithValue(
          InviteMemberUseCase(repository: backend.household, isAvailable: true),
        ),
      ],
      child: const NexoApp(locale: Locale('es')),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _signIn(WidgetTester tester, {String code = '12345678'}) async {
  await tester.enterText(find.byType(TextFormField).first, _email);
  await tester.tap(find.text('Enviar código'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).last, code);
  await tester.tap(find.text('Entrar'));
  await tester.pumpAndSettle();
}

/// Desplaza la lista hasta [text] (las de más abajo aún no están construidas).
Future<void> _scrollTo(WidgetTester tester, String text) async {
  await tester.scrollUntilVisible(
    find.text(text),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

Future<void> _acceptPrivacy(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField), 'Ana');
  FocusManager.instance.primaryFocus?.unfocus();
  await _scrollTo(tester, 'Acepto y continúo');
  await tester.tap(find.text('Acepto y continúo'));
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

  testWidgets('entrar, aceptar el aviso, crear el hogar e invitar', (
    WidgetTester tester,
  ) async {
    final _Backend backend = _Backend();
    await _pumpApp(tester, backend);

    await _signIn(tester);
    expect(find.text('Bienvenidos a NEXO'), findsOneWidget);

    // Sin nombre no se puede aceptar.
    await _scrollTo(tester, 'Acepto y continúo');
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
    expect(find.text('Su hogar'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Casa');
    await tester.tap(find.text('Crear hogar'));
    await tester.pumpAndSettle();
    expect(find.text('Hola, Ana'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Ajustes'));
    await tester.pumpAndSettle();
    expect(find.text('Casa'), findsOneWidget);
    expect(find.text('1 miembro'), findsOneWidget);
    expect(find.text(_email), findsOneWidget);

    await tester.tap(find.text('Invitar a su pareja'));
    await tester.pumpAndSettle();
    expect(find.text('NXHG-7K2Q'), findsOneWidget);
  });

  testWidgets('unirse con el código de la pareja', (WidgetTester tester) async {
    final _Backend backend = _Backend();
    await _pumpApp(tester, backend);
    await _signIn(tester);
    await _acceptPrivacy(tester);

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

    await tester.tap(find.bySemanticsLabel('Ajustes'));
    await tester.pumpAndSettle();
    expect(find.text('2 miembros'), findsOneWidget);
    expect(find.text('Pareja'), findsOneWidget);
    // Con el hogar lleno ya no se invita.
    expect(find.text('Invitar a su pareja'), findsNothing);
  });

  testWidgets('cerrar sesión vuelve a la pantalla de acceso', (
    WidgetTester tester,
  ) async {
    final _Backend backend = _Backend();
    await _pumpApp(tester, backend);
    await _signIn(tester);
    await _acceptPrivacy(tester);
    await tester.enterText(find.byType(TextFormField), 'Casa');
    await tester.tap(find.text('Crear hogar'));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Ajustes'));
    await tester.pumpAndSettle();
    await _scrollTo(tester, 'Cerrar sesión');
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('Entrar a NEXO'), findsOneWidget);
  });
}
