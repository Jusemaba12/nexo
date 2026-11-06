import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_harness.dart';

/// Modo local con PIN: la app abre en Inicio tras desbloquear.
Future<void> _addAccount(WidgetTester tester) async {
  await tester.tap(find.text('Añadir cuenta'));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Nombre'),
    'Cuenta del hogar',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Saldo actual'),
    '1000000',
  );
  await tester.tap(find.text('Guardar cuenta'));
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
    expect(find.text(r'$ 1.000.000', findRichText: true), findsOneWidget);
    await _waitForSnackBar(tester);

    await _addExpense(tester, amount: '150000', description: 'Mercado Éxito');
    expect(find.text('Gasto registrado'), findsOneWidget);
    await _waitForSnackBar(tester);
    expect(find.text(r'$ 850.000', findRichText: true), findsOneWidget);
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

    await tester.tap(find.text('Anular movimiento'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Anular'));
    await tester.pumpAndSettle();
    expect(find.text('Movimiento anulado'), findsOneWidget);
    expect(find.text('Anular movimiento'), findsNothing);

    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Inicio'));
    await tester.pumpAndSettle();
    expect(find.text(r'$ 1.000.000', findRichText: true), findsOneWidget);
  });

  testWidgets('actualizar el saldo con el del banco', (
    WidgetTester tester,
  ) async {
    await pumpUnlockedApp(tester);
    await _addAccount(tester);
    await _waitForSnackBar(tester);
    await scrollTo(tester, 'Actualizar con el saldo del banco');
    await tester.tap(find.text('Actualizar con el saldo del banco'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, '1200000');
    await tester.ensureVisible(find.text('Guardar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Saldo actualizado'), findsOneWidget);
    expect(find.text(r'$ 1.200.000', findRichText: true), findsOneWidget);
  });
}
