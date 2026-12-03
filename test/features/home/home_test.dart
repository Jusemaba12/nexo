import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/budgets/domain/entities/budget_overview.dart';
import 'package:nexo/features/home/presentation/widgets/home_spend_hero.dart';
import 'package:nexo/features/planning/domain/entities/available_money.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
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

BudgetOverview _budgets({required int limit, required int spent}) =>
    BudgetOverview(
      month: DateTime(2026, 11),
      lines: <BudgetLine>[
        BudgetLine(
          category: TransactionCategory.values.first,
          limit: Money.units(units: limit, currency: Currency.cop),
          spent: Money.units(units: spent, currency: Currency.cop),
          previousSpent: Money.units(units: 0, currency: Currency.cop),
        ),
      ],
      unbudgetedSpent: Money.units(units: 0, currency: Currency.cop),
    );

void main() {
  group('ritmo del mes frente a los presupuestos', () {
    // El 15 de noviembre ya pasó la mitad del mes.
    final DateTime midMonth = DateTime(2026, 11, 15);

    test('gastar al ritmo del mes es buen ritmo', () {
      expect(
        spendPace(budgets: _budgets(limit: 1000, spent: 550), now: midMonth),
        SpendPace.good,
      );
    });

    test('gastar bastante más que la parte del mes es ir rápido', () {
      expect(
        spendPace(budgets: _budgets(limit: 1000, spent: 700), now: midMonth),
        SpendPace.ahead,
      );
    });

    test('pasar del total es pasarse', () {
      expect(
        spendPace(budgets: _budgets(limit: 1000, spent: 1001), now: midMonth),
        SpendPace.over,
      );
    });

    test('la marca de hoy es la parte del mes que ya pasó', () {
      expect(monthElapsed(midMonth), 0.5);
      expect(monthElapsed(DateTime(2026, 11, 30)), 1);
    });
  });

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
    // Sin presupuestos no hay barra de ritmo.
    expect(find.textContaining('Gastado'), findsNothing);
    expect(
      find.text('Todo al día: nada pendiente por hoy', skipOffstage: false),
      findsOneWidget,
    );
    // Tocar la cifra abre el detalle del disponible.
    await tester.tap(find.text('Pueden gastar en los próximos 30 días'));
    await tester.pumpAndSettle();
    expect(find.text('Pueden gastar'), findsOneWidget);
  });

  testWidgets('el ojo oculta las cifras de Inicio y las vuelve a mostrar', (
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

    Finder amount(String text) =>
        find.text(text, findRichText: true, skipOffstage: false);
    expect(amount(r'$ 900.000'), findsWidgets);
    await tester.tap(find.byTooltip('Ocultar cifras'));
    await tester.pumpAndSettle();
    expect(amount(r'$ 900.000'), findsNothing);
    expect(amount(r'$ ••••••'), findsWidgets);
    expect(find.textContaining('30.000', skipOffstage: false), findsNothing);
    await tester.tap(find.byTooltip('Mostrar cifras'));
    await tester.pumpAndSettle();
    expect(amount(r'$ 900.000'), findsWidgets);
  });
}
