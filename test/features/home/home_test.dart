import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/home/presentation/widgets/home_spend_hero.dart';
import 'package:nexo/features/planning/domain/entities/available_money.dart';
import 'package:nexo/shared/domain/money.dart';

import '../../helpers/app_harness.dart';

AvailableMoney _available({NextIncome? next}) {
  final Money zero = Money.units(units: 0, currency: Currency.cop);
  return AvailableMoney(
    today: DateTime(2026, 11, 23, 10),
    horizonEnd: DateTime(2026, 12, 23),
    balance: zero,
    committed: zero,
    committedItems: const <CommittedItem>[],
    reserved: zero,
    available: zero,
    nextIncome: next,
  );
}

void main() {
  group('días que cubre «Pueden gastar»', () {
    test('sin ingreso esperado son los 30 del horizonte', () {
      expect(spendDays(available: _available()), 30);
    });

    test('con ingreso, de hoy al día anterior al ingreso', () {
      final NextIncome next = NextIncome(
        name: 'Nómina',
        date: DateTime(2026, 11, 30),
        amount: Money.units(units: 1, currency: Currency.cop),
      );
      expect(spendDays(available: _available(next: next)), 7);
    });
  });

  testWidgets('Inicio 2.0: cifra por día y «Para hoy» al día', (
    WidgetTester tester,
  ) async {
    await pumpUnlockedApp(tester, clock: () => DateTime(2026, 11, 23, 10));
    await tester.tap(find.text('Añadir cuenta'));
    await tester.pumpAndSettle();
    await enterField(tester, label: 'Nombre', text: 'Hogar');
    await enterField(tester, label: 'Saldo actual', text: '900000');
    await tapVisible(tester, find.text('Guardar cuenta', skipOffstage: false));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(find.text('Pueden gastar en los próximos 30 días'), findsOneWidget);
    expect(find.text(r'Unos $ 30.000 por día durante 30 días'), findsOneWidget);
    expect(find.text(r'Saldo $ 900.000'), findsOneWidget);
    expect(
      find.text('Todo al día: nada pendiente por hoy', skipOffstage: false),
      findsOneWidget,
    );
    // Tocar la cifra abre el detalle del disponible.
    await tester.tap(find.text('Pueden gastar en los próximos 30 días'));
    await tester.pumpAndSettle();
    expect(find.text('Pueden gastar'), findsOneWidget);
  });
}
