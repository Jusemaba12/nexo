import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_harness.dart';

/// Registra con el «+»: [digits] en el teclado y, si [income], como ingreso.
Future<void> _quickAdd(
  WidgetTester tester, {
  required List<String> digits,
  bool income = false,
}) async {
  await tester.tap(find.bySemanticsLabel('Registrar un movimiento'));
  await tester.pumpAndSettle();
  final Finder sheet = find.byType(BottomSheet);
  Finder inSheet(String text) =>
      find.descendant(of: sheet, matching: find.text(text));
  if (income) {
    await tester.tap(inSheet('Ingreso'));
    await tester.pump();
  }
  for (final String key in digits) {
    await tester.tap(inSheet(key));
    await tester.pump();
  }
  final Finder save = inSheet(income ? 'Guardar ingreso' : 'Guardar gasto');
  await tester.ensureVisible(save);
  await tester.pumpAndSettle();
  await tester.tap(save);
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Movimientos: resumen del mes, total del día y filtros', (
    WidgetTester tester,
  ) async {
    await pumpUnlockedApp(tester, clock: () => DateTime(2026, 11, 23, 10));
    await tester.tap(find.text('Añadir cuenta'));
    await tester.pumpAndSettle();
    await enterField(tester, label: 'Nombre', text: 'Hogar');
    await enterField(tester, label: 'Saldo actual', text: '500000');
    await tapVisible(tester, find.text('Guardar cuenta', skipOffstage: false));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await _quickAdd(tester, digits: <String>['4', '5', '000']);
    await _quickAdd(
      tester,
      digits: <String>['1', '0', '0', '000'],
      income: true,
    );

    await tester.tap(find.bySemanticsLabel('Movimientos'));
    await tester.pumpAndSettle();
    expect(find.text('Entró en noviembre'), findsOneWidget);
    expect(find.text('Salió en noviembre'), findsOneWidget);
    // Hoy: entraron 100.000 y salieron 45.000.
    expect(find.text('HOY'), findsOneWidget);
    expect(find.text(r'+$ 55.000'), findsOneWidget);

    // Sin tipo elegido no hay filtro de categoría.
    expect(find.text('Categoría'), findsNothing);
    await tester.tap(find.text('Gastos'));
    await tester.pumpAndSettle();
    expect(find.text('Categoría'), findsOneWidget);
    expect(find.text(r'−$ 45.000'), findsWidgets);
    expect(find.text(r'+$ 100.000', findRichText: true), findsNothing);
  });
}
