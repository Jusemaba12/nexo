import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_harness.dart';

void main() {
  testWidgets('Análisis muestra el mes, en qué se fue y las herramientas', (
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

    await registerMovement(tester, amount: '1000000', kind: 'Ingreso');
    await registerMovement(tester, amount: '300000', category: 'Alimentación');
    await registerMovement(tester, amount: '100000', category: 'Transporte');

    await tester.tap(find.bySemanticsLabel('Análisis'));
    await tester.pumpAndSettle();
    for (final String label in <String>[
      'Entró',
      'Salió',
      'Quedó',
      'En qué se fue',
      'Alimentación',
      'Transporte',
      '¿Nos alcanza?',
      'Pregúntenle a NEXO',
      'Pronto',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.text(r'$ 300.000 · 75 %'), findsOneWidget);
    expect(find.text(r'$ 100.000 · 25 %'), findsOneWidget);

    // El botón del mes abre el selector con los meses con movimientos.
    await tester.tap(find.text('Noviembre'));
    await tester.pumpAndSettle();
    expect(find.text('Noviembre 2026'), findsOneWidget);
  });
}
