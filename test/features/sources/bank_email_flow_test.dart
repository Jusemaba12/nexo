import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/sources/domain/entities/pending_bank_email.dart';
import 'package:nexo/features/sources/infrastructure/repositories/in_memory_bank_email_repository.dart';
import 'package:nexo/shared/domain/money.dart';

import '../../helpers/app_harness.dart';

PendingBankEmail _unreadable() => PendingBankEmail(
  id: 'e1',
  receivedAt: DateTime(2026, 11, 22, 18, 21),
  sentence: 'Tu clave dinámica es 000000',
  reason: PendingReason.unreadable,
);

PendingBankEmail _noAccount() => PendingBankEmail(
  id: 'e2',
  receivedAt: DateTime(2026, 11, 22, 18, 30),
  sentence: 'Transferiste \$25000.00 desde tu cuenta *9999',
  reason: PendingReason.noAccount,
  amount: const Money(minor: 2500000, currency: Currency.cop),
  incoming: false,
  description: 'Transferencia a *3001234567',
  digits: '9999',
);

Future<void> _addAccount(WidgetTester tester) async {
  await tester.tap(find.text('Añadir cuenta'));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Nombre'),
    'Bancolombia',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Saldo actual'),
    '1000000',
  );
  await tester.tap(find.text('Guardar cuenta'));
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('generar el script de Gmail desde Ajustes', (
    WidgetTester tester,
  ) async {
    await pumpUnlockedApp(tester, bankEmails: InMemoryBankEmailRepository());
    await tester.tap(find.bySemanticsLabel('Ajustes'));
    await tester.pumpAndSettle();
    await scrollTo(tester, 'Correo de Bancolombia');
    expect(find.text('Sin conectar'), findsOneWidget);
    await tester.tap(find.text('Correo de Bancolombia'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Generar script'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Generar script'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(find.text('Script instalado'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('Copiar script'), findsOneWidget);
    expect(find.textContaining('const NEXO_KEY = "nexo_'), findsOneWidget);
    expect(find.text('Desconectar'), findsOneWidget);
  });

  testWidgets('la bandeja: asignar la cuenta e ignorar', (
    WidgetTester tester,
  ) async {
    final InMemoryBankEmailRepository emails = InMemoryBankEmailRepository(
      seed: <PendingBankEmail>[_noAccount(), _unreadable()],
    );
    await pumpUnlockedApp(tester, bankEmails: emails);
    await _addAccount(tester);

    await tester.tap(find.bySemanticsLabel('Actividad'));
    await tester.pumpAndSettle();
    expect(find.text('2 correos del banco por revisar'), findsOneWidget);
    await tester.tap(find.text('2 correos del banco por revisar'));
    await tester.pumpAndSettle();
    expect(find.text('Transferencia a *3001234567'), findsOneWidget);
    expect(find.text('Correo sin entender'), findsOneWidget);

    await tester.tap(find.text('Elegir cuenta'));
    await tester.pumpAndSettle();
    expect(find.textContaining('9999'), findsWidgets);
    await tester.tap(find.text('Bancolombia').last);
    await tester.pumpAndSettle();
    expect(find.text('Movimiento registrado'), findsOneWidget);
    expect(emails.assigned.keys, <String>['e2']);

    await tester.tap(find.text('Ignorar'));
    await tester.pumpAndSettle();
    expect(find.text('Nada por revisar'), findsOneWidget);
  });

  testWidgets('Inicio avisa si hace días que no llegan correos', (
    WidgetTester tester,
  ) async {
    final InMemoryBankEmailRepository emails = InMemoryBankEmailRepository(
      lastEmailAt: DateTime(2026, 11, 10),
    );
    await emails.createKey();
    await pumpUnlockedApp(
      tester,
      bankEmails: emails,
      clock: () => DateTime(2026, 11, 23, 10),
    );
    await _addAccount(tester);
    expect(
      find.text(
        'Hace 13 días que no llegan correos del banco. Revisen el script.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('al escribir los dígitos, los correos que esperaban se asignan', (
    WidgetTester tester,
  ) async {
    final InMemoryBankEmailRepository emails = InMemoryBankEmailRepository(
      seed: <PendingBankEmail>[_noAccount()],
    );
    await pumpUnlockedApp(tester, bankEmails: emails);
    await _addAccount(tester);
    await tester.tap(find.bySemanticsLabel('Actividad'));
    await tester.pumpAndSettle();
    expect(find.text('1 correo del banco por revisar'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Ajustes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bancolombia'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Últimos 4 dígitos'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, '9999');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(emails.assigned.keys, <String>['e2']);

    await tester.tap(find.bySemanticsLabel('Actividad'));
    await tester.pumpAndSettle();
    expect(find.text('1 correo del banco por revisar'), findsNothing);
  });
}
