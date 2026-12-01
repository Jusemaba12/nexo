import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/presentation/widgets/account_card.dart';
import 'package:nexo/features/transactions/presentation/widgets/home_accounts.dart';

import '../../helpers/app_harness.dart';

/// Modo local con PIN: la app abre en Inicio tras desbloquear.
Future<void> _addAccount(WidgetTester tester) async {
  await tester.tap(find.text('Añadir cuenta'));
  await tester.pumpAndSettle();
  await enterField(tester, label: 'Nombre', text: 'Cuenta del hogar');
  await enterField(tester, label: 'Saldo actual', text: '1000000');
  await tapVisible(tester, find.text('Guardar cuenta', skipOffstage: false));
  await tester.pumpAndSettle();
}

/// [text] dentro de «Cuentas» de Inicio: el total (con varias cuentas o
/// tarjetas) o las tarjetas de cada cuenta.
Finder _inBalance(String text) => find.descendant(
  of: find.byType(HomeAccounts),
  matching: find.text(text, findRichText: true),
);

/// Baja hasta la tarjeta de saldo de Inicio (va después de las cuentas, en
/// una lista perezosa), comprueba [texts] en ella y vuelve arriba.
Future<void> _expectBalance(WidgetTester tester, List<String> texts) async {
  await tester.scrollUntilVisible(
    find.byType(HomeAccounts),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  for (final String text in texts) {
    // La misma cifra puede salir en el total y en la tarjeta de la cuenta.
    expect(_inBalance(text), findsWidgets, reason: text);
  }
  await tester.fling(
    find.byType(Scrollable).first,
    const Offset(0, 3000),
    3000,
  );
  await tester.pumpAndSettle();
}

/// Deja que se vaya el aviso inferior, que tapa los botones de abajo.
Future<void> _waitForSnackBar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

Future<void> _addExpense(
  WidgetTester tester, {
  required String amount,
  required String description,
}) async {
  await openTransactionForm(tester);
  await tester.pumpAndSettle();
  await tester.enterText(find.widgetWithText(TextFormField, 'Valor'), amount);
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Descripción'),
    description,
  );
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  // El botón queda al final del formulario (lista perezosa).
  await tester.scrollUntilVisible(
    find.text('Guardar gasto'),
    200,
    scrollable: find
        .descendant(
          of: find.byType(ListView).last,
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Guardar gasto'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('sin cuenta, Inicio invita a añadirla', (
    WidgetTester tester,
  ) async {
    await pumpUnlockedApp(tester);
    expect(find.text('Su resumen financiero'), findsOneWidget);
    expect(find.text('Añadir cuenta'), findsOneWidget);
  });

  testWidgets('cuenta, gasto, saldo, Actividad y anular', (
    WidgetTester tester,
  ) async {
    await pumpUnlockedApp(tester);
    await _addAccount(tester);
    expect(find.text('Cuenta guardada'), findsOneWidget);
    await _expectBalance(tester, <String>[r'$ 1.000.000']);
    await _waitForSnackBar(tester);

    await _addExpense(tester, amount: '150000', description: 'Mercado Éxito');
    expect(find.text('Gasto registrado'), findsOneWidget);
    await _waitForSnackBar(tester);
    await _expectBalance(tester, <String>[r'$ 850.000']);
    expect(
      find.text(r'Este mes entraron $ 0 y salieron $ 150.000'),
      findsOneWidget,
    );

    await tester.tap(find.bySemanticsLabel('Movimientos'));
    await tester.pumpAndSettle();
    expect(find.text('Mercado Éxito'), findsOneWidget);
    expect(find.text('Hoy'), findsOneWidget);

    // Buscar sin tildes.
    await tester.enterText(find.byType(TextField).first, 'exito');
    await tester.pumpAndSettle();
    expect(find.text('Mercado Éxito'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'taxi');
    await tester.pumpAndSettle();
    expect(find.text('Nada coincide'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();

    // Detalle: categoría y anular.
    await tester.tap(find.text('Mercado Éxito'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Categoría'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alimentación'));
    await tester.pumpAndSettle();
    expect(
      find.text('Categoría cambiada. NEXO la usará para este comercio.'),
      findsOneWidget,
    );
    await _waitForSnackBar(tester);
    expect(find.textContaining('Alimentación ·'), findsOneWidget);

    await tapVisible(
      tester,
      find.text('Anular movimiento', skipOffstage: false),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Anular'));
    await tester.pumpAndSettle();
    expect(find.text('Movimiento anulado'), findsOneWidget);
    expect(find.text('Anular movimiento'), findsNothing);

    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Inicio'));
    await tester.pumpAndSettle();
    await _expectBalance(tester, <String>[r'$ 1.000.000']);
  });

  testWidgets('actualizar el saldo con el del banco', (
    WidgetTester tester,
  ) async {
    await pumpUnlockedApp(tester);
    await _addAccount(tester);
    await _waitForSnackBar(tester);
    // Desde las acciones de la tarjeta de la cuenta.
    await scrollTo(tester, 'Cuenta del hogar');
    await tapVisible(
      tester,
      find.widgetWithText(AccountCard, 'Cuenta del hogar'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Actualizar con el saldo del banco'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, '1200000');
    await tester.ensureVisible(find.text('Guardar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Saldo actualizado'), findsOneWidget);
    await _expectBalance(tester, <String>[r'$ 1.200.000']);
  });

  testWidgets('tarjeta de crédito y pagarla con una transferencia', (
    WidgetTester tester,
  ) async {
    await pumpUnlockedApp(tester);
    await _addAccount(tester);
    await _waitForSnackBar(tester);

    // La tarjeta se añade desde Ajustes → Cuentas.
    await openSettings(tester);
    await tester.pumpAndSettle();
    await scrollTo(tester, 'Añadir cuenta');
    await tester.tap(find.text('Añadir cuenta'));
    await tester.pumpAndSettle();
    await enterField(tester, label: 'Nombre', text: 'Visa');
    await tapVisible(tester, find.byType(DropdownButtonFormField<AccountKind>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tarjeta de crédito').last);
    await tester.pumpAndSettle();
    await enterField(tester, label: 'Deuda actual', text: '300000');
    await enterField(tester, label: 'Cupo', text: '1000000');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -400));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Guardar cuenta', skipOffstage: false));
    await tester.pumpAndSettle();
    await _waitForSnackBar(tester);
    expect(find.textContaining(r'Disponible: $ 700.000'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Inicio'));
    await tester.pumpAndSettle();
    await _expectBalance(tester, <String>[
      'Neto del hogar',
      r'$ 700.000',
      r'$ 300.000',
    ]);

    // Pagar parte de la tarjeta desde la cuenta del hogar.
    await openTransactionForm(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transferencia'));
    await tester.pumpAndSettle();
    expect(find.text('Categoría'), findsNothing);
    expect(find.text('Desde'), findsOneWidget);
    expect(find.text('Hacia'), findsOneWidget);
    await enterField(tester, label: 'Valor', text: '100000');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar transferencia'));
    await tester.pumpAndSettle();
    expect(find.text('Transferencia guardada'), findsOneWidget);
    await _waitForSnackBar(tester);

    // El neto no cambia; baja la deuda y no hay gasto del mes.
    await _expectBalance(tester, <String>[r'$ 700.000', r'$ 200.000']);
    expect(find.text('Este mes todavía no hay movimientos'), findsOneWidget);
  });
}
