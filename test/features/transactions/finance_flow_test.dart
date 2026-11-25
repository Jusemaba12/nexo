import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/presentation/widgets/account_card.dart';
import 'package:nexo/features/transactions/presentation/widgets/home_finance.dart';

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

/// [text] dentro de la tarjeta de saldo de Inicio (la de disponible también
/// muestra cifras).
Finder _inBalance(String text) => find.descendant(
  of: find.byType(HomeBalanceCard),
  matching: find.text(text, findRichText: true),
);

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
  await tester.tap(find.text('Registrar un movimiento'));
  await tester.pumpAndSettle();
  await tester.enterText(find.widgetWithText(TextFormField, 'Valor'), amount);
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Descripción'),
    description,
  );
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.ensureVisible(find.text('Guardar gasto'));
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
    expect(_inBalance(r'$ 1.000.000'), findsOneWidget);
    await _waitForSnackBar(tester);

    await _addExpense(tester, amount: '150000', description: 'Mercado Éxito');
    expect(find.text('Gasto registrado'), findsOneWidget);
    await _waitForSnackBar(tester);
    expect(_inBalance(r'$ 850.000'), findsOneWidget);
    expect(
      find.text(r'Este mes entraron $ 0 y salieron $ 150.000'),
      findsOneWidget,
    );

    await tester.tap(find.bySemanticsLabel('Actividad'));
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
    expect(_inBalance(r'$ 1.000.000'), findsOneWidget);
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
    // El saldo está arriba en Inicio (lista perezosa): se vuelve arriba.
    await tester.fling(
      find.byType(Scrollable).first,
      const Offset(0, 3000),
      3000,
    );
    await tester.pumpAndSettle();
    expect(_inBalance(r'$ 1.200.000'), findsOneWidget);
  });

  testWidgets('tarjeta de crédito y pagarla con una transferencia', (
    WidgetTester tester,
  ) async {
    await pumpUnlockedApp(tester);
    await _addAccount(tester);
    await _waitForSnackBar(tester);

    // La tarjeta se añade desde Ajustes → Cuentas.
    await tester.tap(find.bySemanticsLabel('Ajustes'));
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
    expect(find.text('Neto del hogar'), findsOneWidget);
    expect(_inBalance(r'$ 700.000'), findsOneWidget);
    expect(_inBalance(r'$ 300.000'), findsOneWidget);

    // Pagar parte de la tarjeta desde la cuenta del hogar.
    await tester.tap(find.text('Registrar un movimiento'));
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
    expect(_inBalance(r'$ 700.000'), findsOneWidget);
    expect(_inBalance(r'$ 200.000'), findsOneWidget);
    expect(find.text('Este mes todavía no hay movimientos'), findsOneWidget);
  });
}
