import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/app.dart';
import 'package:nexo/features/account/infrastructure/di/account_providers.dart';
import 'package:nexo/features/account/infrastructure/repositories/in_memory_account_repository.dart';
import 'package:nexo/features/account/presentation/widgets/profile_photo.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/features/auth/infrastructure/repositories/in_memory_auth_repository.dart';
import 'package:nexo/features/auth/infrastructure/repositories/in_memory_lock_repository.dart';
import 'package:nexo/features/auth/infrastructure/services/in_memory_biometric_authenticator.dart';
import 'package:nexo/features/home/presentation/widgets/home_header.dart';
import 'package:nexo/features/household/application/use_cases/invite_member_use_case.dart';
import 'package:nexo/features/household/infrastructure/di/household_providers.dart';
import 'package:nexo/features/household/infrastructure/repositories/in_memory_household_repository.dart';
import 'package:nexo/features/settings/infrastructure/di/settings_providers.dart';
import 'package:nexo/features/settings/infrastructure/repositories/in_memory_amount_privacy_repository.dart';
import 'package:nexo/features/settings/infrastructure/repositories/in_memory_appearance_repository.dart';
import 'package:nexo/features/sources/infrastructure/di/bank_email_providers.dart';
import 'package:nexo/features/sources/infrastructure/repositories/in_memory_bank_email_repository.dart';
import 'package:nexo/shared/application/services/clock.dart';

/// PIN que usan los tests de la app.
const String testPin = '4829';

/// Abre NEXO con todo en memoria. Sin argumentos es el modo local con un
/// PIN ya creado (la app abre bloqueada). Con [canInvite] se comporta como
/// con servidor al invitar.
Future<void> pumpNexoApp(
  WidgetTester tester, {
  InMemoryLockRepository? lock,
  InMemoryBiometricAuthenticator? biometrics,
  InMemoryAuthRepository? auth,
  InMemoryAccountRepository? account,
  InMemoryHouseholdRepository? household,
  InMemoryBankEmailRepository? bankEmails,
  DateTime Function()? clock,
  bool canInvite = false,
  Locale locale = const Locale('es'),
  List<Override> overrides = const <Override>[],
}) async {
  final InMemoryHouseholdRepository households =
      household ??
      InMemoryHouseholdRepository(
        household: InMemoryHouseholdRepository.localHousehold,
      );
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        appearanceRepositoryProvider.overrideWithValue(
          InMemoryAppearanceRepository(),
        ),
        amountPrivacyRepositoryProvider.overrideWithValue(
          InMemoryAmountPrivacyRepository(),
        ),
        lockRepositoryProvider.overrideWithValue(
          lock ?? InMemoryLockRepository(pin: testPin),
        ),
        biometricAuthenticatorProvider.overrideWithValue(
          biometrics ?? InMemoryBiometricAuthenticator(),
        ),
        authRepositoryProvider.overrideWithValue(
          auth ?? InMemoryAuthRepository(),
        ),
        accountRepositoryProvider.overrideWithValue(
          account ?? InMemoryAccountRepository(),
        ),
        householdRepositoryProvider.overrideWithValue(households),
        if (bankEmails != null)
          bankEmailRepositoryProvider.overrideWithValue(bankEmails),
        if (clock != null) clockProvider.overrideWithValue(clock),
        if (canInvite)
          inviteMemberUseCaseProvider.overrideWithValue(
            InviteMemberUseCase(repository: households, isAvailable: true),
          ),
        ...overrides,
      ],
      child: NexoApp(locale: locale),
    ),
  );
  await tester.pumpAndSettle();
}

/// Escribe [pin] en el teclado de NEXO.
Future<void> typePin(WidgetTester tester, String pin) async {
  for (final String digit in pin.split('')) {
    await tester.tap(find.bySemanticsLabel(digit));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// Abre la app en modo local y la desbloquea con [testPin].
Future<void> pumpUnlockedApp(
  WidgetTester tester, {
  Locale locale = const Locale('es'),
  InMemoryBankEmailRepository? bankEmails,
  DateTime Function()? clock,
  List<Override> overrides = const <Override>[],
}) async {
  await pumpNexoApp(
    tester,
    locale: locale,
    bankEmails: bankEmails,
    clock: clock,
    overrides: overrides,
  );
  await typePin(tester, testPin);
}

/// Desplaza la lista principal hasta [text] (las filas de más abajo aún no
/// están construidas).
Future<void> scrollTo(WidgetTester tester, String text) async {
  await tester.scrollUntilVisible(
    find.text(text),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  // La lista construye un poco más allá del borde: lo encontrado puede
  // quedar justo fuera de la pantalla, así que se trae del todo.
  await tester.ensureVisible(find.text(text).first);
  await tester.pumpAndSettle();
}

/// Escribe [text] en el campo [label] de un formulario, desplazándose hasta
/// él si está fuera de la pantalla.
Future<void> enterField(
  WidgetTester tester, {
  required String label,
  required String text,
}) async {
  // Con un campo enfocado, la lista vuelve a él al desplazarse.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(
    find.widgetWithText(TextFormField, label, skipOffstage: false),
  );
  await tester.pumpAndSettle();
  await tester.enterText(find.widgetWithText(TextFormField, label), text);
}

/// Toca [finder] después de desplazarse hasta él. Usar un finder con
/// `skipOffstage: false` si puede estar fuera de la pantalla.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

/// Abre Ajustes con la foto del encabezado de Inicio (no hay menú
/// lateral): primero vuelve a Inicio.
Future<void> openSettings(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Inicio'));
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(
      of: find.byType(HomeHeader),
      matching: find.byType(ProfilePhoto),
    ),
  );
}

/// Registra un movimiento con la hoja del «+»: elige [kind] (Gasto,
/// Ingreso o Transferencia), escribe [amount] con el teclado propio y, si
/// se dan, la descripción y la categoría. Termina con la hoja cerrada.
Future<void> registerMovement(
  WidgetTester tester, {
  required String amount,
  String kind = 'Gasto',
  String? description,
  String? category,
}) async {
  await tester.tap(find.bySemanticsLabel('Registrar un movimiento'));
  await tester.pumpAndSettle();
  final Finder sheet = find.byType(BottomSheet).first;
  Finder inSheet(String text) =>
      find.descendant(of: sheet, matching: find.text(text)).first;
  if (kind != 'Gasto') {
    await tester.tap(inSheet(kind));
    await tester.pumpAndSettle();
  }
  for (final String digit in amount.split('')) {
    await tapVisible(tester, inSheet(digit));
    await tester.pump();
  }
  if (category != null) {
    await tapVisible(tester, inSheet('Categoría'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text(category).last);
    await tester.pumpAndSettle();
  }
  if (description != null) {
    await tapVisible(tester, inSheet('Descripción'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, description);
    await tester.tap(find.text('Guardar').last);
    await tester.pumpAndSettle();
  }
  final String save = switch (kind) {
    'Ingreso' => 'Guardar ingreso',
    'Transferencia' => 'Guardar transferencia',
    _ => 'Guardar gasto',
  };
  await tapVisible(tester, inSheet(save));
  await tester.pumpAndSettle();
}
