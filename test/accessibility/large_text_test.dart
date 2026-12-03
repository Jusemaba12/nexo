import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_harness.dart';

/// Recorre la app en un teléfono (402 × 874 pt) con el texto al [scale] y
/// comprueba que nada se desborde (un desborde hace fallar la prueba) y
/// que las zonas táctiles tengan tamaño y nombre.
Future<void> _tour(WidgetTester tester, {required double scale}) async {
  tester.view
    ..physicalSize = const Size(1206, 2622)
    ..devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await pumpUnlockedApp(tester, clock: () => DateTime(2026, 11, 23, 10));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

  // Una cuenta y un gasto, para ver las pantallas con datos.
  await tapVisible(tester, find.text('Añadir cuenta', skipOffstage: false));
  await tester.pumpAndSettle();
  await enterField(tester, label: 'Nombre', text: 'Hogar');
  await enterField(tester, label: 'Saldo actual', text: '500000');
  await tapVisible(tester, find.text('Guardar cuenta', skipOffstage: false));
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
  await registerMovement(tester, amount: '32000', category: 'Alimentación');

  for (final String tab in <String>['Inicio', 'Movimientos', 'Análisis']) {
    await tester.tap(find.bySemanticsLabel(tab));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  }

  await tester.tap(find.bySemanticsLabel('Plan'));
  await tester.pumpAndSettle();
  for (final String section in <String>[
    'Presupuestos',
    'Pagos',
    'Metas',
    'Préstamos',
  ]) {
    await tester.tap(find.text(section).first);
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  }

  // Inicio quedó desplazado: se vuelve arriba para ver los avatares.
  await tester.tap(find.bySemanticsLabel('Inicio'));
  await tester.pumpAndSettle();
  await tester.fling(
    find.byType(Scrollable).first,
    const Offset(0, 3000),
    3000,
  );
  await tester.pumpAndSettle();
  await openSettings(tester);
  await tester.pumpAndSettle();
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
}

void main() {
  testWidgets('texto normal: sin desbordes y con zonas táctiles', (
    WidgetTester tester,
  ) async {
    await _tour(tester, scale: 1);
  });

  testWidgets('texto al 200 %: nada se desborda', (WidgetTester tester) async {
    await _tour(tester, scale: 2);
  });
}
