import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_harness.dart';

void main() {
  testWidgets('Ajustes sin cuenta: perfil, grupos y cerrar sesión', (
    WidgetTester tester,
  ) async {
    await pumpUnlockedApp(tester);
    await openSettings(tester);
    await tester.pumpAndSettle();

    expect(find.text('Nombre, foto y correo'), findsOneWidget);
    for (final String text in <String>[
      'HOGAR',
      'DINERO',
      'Añadir cuenta',
      'Correo del banco',
      'Sin conectar',
      'APP',
      'Apariencia',
      'Bloqueo con PIN',
      'Cambiar PIN',
      'Cerrar sesión',
    ]) {
      await scrollTo(tester, text);
      expect(find.text(text), findsOneWidget, reason: text);
    }
    // Sin cuenta no hay grupo Cuenta.
    expect(find.text('CUENTA'), findsNothing);
  });
}
