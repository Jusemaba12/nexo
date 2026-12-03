import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_harness.dart';

Future<void> _addAccount(WidgetTester tester) async {
  await tester.tap(find.text('Añadir cuenta'));
  await tester.pumpAndSettle();
  await enterField(tester, label: 'Nombre', text: 'Hogar');
  await enterField(tester, label: 'Saldo actual', text: '500000');
  await tapVisible(tester, find.text('Guardar cuenta', skipOffstage: false));
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('registrar un gasto de ayer con nota desde la hoja', (
    WidgetTester tester,
  ) async {
    await pumpUnlockedApp(tester, clock: () => DateTime(2026, 11, 23, 10));
    await _addAccount(tester);

    await tester.tap(find.bySemanticsLabel('Registrar un movimiento'));
    await tester.pumpAndSettle();
    final Finder sheet = find.byType(BottomSheet).first;
    Finder inSheet(String text) =>
        find.descendant(of: sheet, matching: find.text(text)).first;

    // Sin «Más opciones»: todo está en la hoja.
    expect(find.text('Más opciones'), findsNothing);
    expect(inSheet('Gasto'), findsOneWidget);
    expect(inSheet('Ingreso'), findsOneWidget);
    expect(inSheet('Transferencia'), findsOneWidget);
    expect(inSheet('Hoy'), findsOneWidget);
    expect(inSheet('Automática'), findsOneWidget);

    for (final String key in <String>['3', '2', '000']) {
      await tapVisible(tester, inSheet(key));
      await tester.pump();
    }
    expect(inSheet('Pesos colombianos'), findsOneWidget);

    // Otra fecha: ayer.
    await tapVisible(tester, inSheet('Fecha'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('22'));
    await tester.tap(
      find.textContaining(RegExp('acept', caseSensitive: false)).last,
    );
    await tester.pumpAndSettle();
    expect(inSheet('Ayer'), findsOneWidget);

    // La nota aparece como fila al guardarla.
    await tapVisible(tester, inSheet('+ Nota'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'Para el asado');
    await tester.tap(find.text('Guardar').last);
    await tester.pumpAndSettle();
    expect(inSheet('Para el asado'), findsOneWidget);
    expect(find.text('+ Nota'), findsNothing);

    await tapVisible(tester, inSheet('Guardar gasto'));
    await tester.pumpAndSettle();
    expect(find.text('Gasto registrado'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Movimientos'));
    await tester.pumpAndSettle();
    expect(find.text('AYER'), findsOneWidget);
  });

  testWidgets('con una sola cuenta, la transferencia pide otra', (
    WidgetTester tester,
  ) async {
    await pumpUnlockedApp(tester, clock: () => DateTime(2026, 11, 23, 10));
    await _addAccount(tester);

    await tester.tap(find.bySemanticsLabel('Registrar un movimiento'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transferencia'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1'));
    await tester.pump();
    expect(find.text('Añadan otra cuenta'), findsOneWidget);
    final Finder save = find.ancestor(
      of: find.text('Guardar transferencia'),
      matching: find.byType(FilledButton),
    );
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
  });
}
