import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/features/planning/domain/entities/available_money.dart';
import 'package:nexo/features/planning/domain/entities/expected_income.dart';
import 'package:nexo/features/planning/domain/services/available_calculator.dart';
import 'package:nexo/features/planning/domain/services/income_templates.dart';
import 'package:nexo/features/planning/infrastructure/mappers/planning_mapper.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/shared/domain/money.dart';

import '../../helpers/app_harness.dart';

Money _pesos(int units) => Money.units(units: units, currency: Currency.cop);

FinancialAccount _account(
  String id, {
  required int pesos,
  AccountKind kind = AccountKind.savings,
  bool exempt = false,
}) => FinancialAccount(
  id: id,
  name: id,
  institution: '',
  kind: kind,
  balance: _pesos(pesos),
  confirmedBalance: _pesos(pesos),
  confirmedAt: DateTime(2026, 11, 1),
  gmfExempt: exempt,
);

Obligation _obligation(
  String name, {
  required int pesos,
  required DateTime due,
  ObligationFrequency frequency = ObligationFrequency.monthly,
  String? accountId,
}) => Obligation(
  id: name,
  name: name,
  amount: _pesos(pesos),
  category: TransactionCategory.otherExpense,
  frequency: frequency,
  firstDue: due,
  nextDue: due,
  accountId: accountId,
);

void main() {
  // Los mismos casos que supabase/tests/available_money_test.sql.
  final DateTime today = DateTime(2026, 11, 23);
  final List<FinancialAccount> accounts = <FinancialAccount>[
    _account('ahorros', pesos: 5000000),
    _account('exenta', pesos: 1000000, exempt: true),
    _account('tarjeta', pesos: -300000, kind: AccountKind.creditCard),
  ];
  final List<Obligation> obligations = <Obligation>[
    _obligation(
      'Arriendo',
      pesos: 1000000,
      due: today.subtract(const Duration(days: 3)),
      accountId: 'ahorros',
    ),
    _obligation(
      'Internet',
      pesos: 100000,
      due: today.add(const Duration(days: 10)),
      accountId: 'exenta',
    ),
    _obligation(
      'Netflix',
      pesos: 40000,
      due: today.add(const Duration(days: 5)),
      accountId: 'tarjeta',
    ),
    _obligation(
      'Mercado',
      pesos: 200000,
      due: today,
      frequency: ObligationFrequency.weekly,
    ),
    _obligation(
      'SOAT',
      pesos: 900000,
      due: today.add(const Duration(days: 60)),
      frequency: ObligationFrequency.yearly,
    ),
  ];

  test('4x1000: no aplica a tarjetas ni a cuentas exentas', () {
    expect(gmfFor(_pesos(1000000)), _pesos(4000));
    expect(gmfFor(_pesos(1000000), account: accounts[1]), _pesos(0));
    expect(gmfFor(_pesos(1000000), account: accounts[2]), _pesos(0));
    expect(gmfFor(_pesos(1000000), account: accounts[0]), _pesos(4000));
  });

  test('sin ingresos esperados se cuentan 30 días', () {
    final AvailableMoney m = computeAvailable(
      today: today,
      accounts: accounts,
      obligations: obligations,
      incomes: const <ExpectedIncome>[],
      reserved: _pesos(500000),
    );
    expect(m.balance, _pesos(6000000));
    expect(m.committed, _pesos(3152000));
    expect(m.committedItems, hasLength(9));
    expect(m.available, _pesos(2348000));
    expect(m.horizonEnd, DateTime(2026, 12, 23));
    expect(m.nextIncome, isNull);
  });

  test('con un sueldo en 8 días se cuenta hasta el día anterior', () {
    final AvailableMoney m = computeAvailable(
      today: today,
      accounts: accounts,
      obligations: obligations,
      incomes: <ExpectedIncome>[
        ExpectedIncome(
          id: 'i1',
          name: 'Sueldo',
          amount: _pesos(4000000),
          frequency: ObligationFrequency.monthly,
          firstDate: DateTime(2026, 12, 1),
          nextDate: DateTime(2026, 12, 1),
        ),
      ],
      reserved: _pesos(0),
    );
    expect(m.horizonEnd, DateTime(2026, 11, 30));
    expect(m.nextIncome?.name, 'Sueldo');
    expect(m.committed, _pesos(1004000 + 40000 + 2 * 200800));
  });

  test('plantillas de ingresos con su fecha colombiana', () {
    expect(
      IncomeTemplate.juneBonus.suggestedDate(today: today),
      DateTime(2027, 6, 30),
    );
    expect(
      IncomeTemplate.decemberBonus.suggestedDate(today: today),
      DateTime(2026, 12, 20),
    );
    expect(
      IncomeTemplate.severance.suggestedDate(today: today),
      DateTime(2027, 2, 14),
    );
    expect(
      IncomeTemplate.salary.suggestedDate(today: today),
      DateTime(2026, 12),
    );
  });

  test('la respuesta del servidor se lee bien', () {
    final AvailableMoney m = availableFromJson(<String, dynamic>{
      'today': '2026-11-23',
      'horizon_end': '2026-11-30',
      'next_income': <String, dynamic>{
        'name': 'Sueldo',
        'date': '2026-12-01',
        'amount_cents': 400000000,
      },
      'balance_cents': 600000000,
      'committed_cents': 104000000,
      'committed_items': <Object>[
        <String, dynamic>{
          'obligation_id': 'o1',
          'name': 'Arriendo',
          'due_date': '2026-11-20',
          'amount_cents': 100000000,
          'gmf_cents': 400000,
        },
      ],
      'reserved_cents': 50000000,
      'available_cents': 446000000,
    });
    expect(m.nextIncome?.date, DateTime(2026, 12));
    expect(m.committedItems.single.total, _pesos(1004000));
    expect(m.available, _pesos(4460000));
  });

  testWidgets('Inicio muestra cuánto pueden gastar y se añade un ingreso', (
    WidgetTester tester,
  ) async {
    await pumpUnlockedApp(tester, clock: () => DateTime(2026, 11, 23, 10));
    await tester.tap(find.text('Añadir cuenta'));
    await tester.pumpAndSettle();
    await enterField(tester, label: 'Nombre', text: 'Ahorros');
    await enterField(tester, label: 'Saldo actual', text: '1000000');
    await tapVisible(tester, find.text('Guardar cuenta', skipOffstage: false));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Las tarjetas de las cuentas van antes: hay que bajar hasta la tarjeta.
    await scrollTo(tester, 'Pueden gastar');
    expect(find.text('Pueden gastar', skipOffstage: false), findsOneWidget);
    expect(
      find.text('en los próximos 30 días', skipOffstage: false),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Pueden gastar', skipOffstage: false));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pueden gastar'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Añadir ingreso esperado'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Prima de diciembre'));
    await tester.pumpAndSettle();
    await enterField(tester, label: 'Valor', text: '2000000');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -800));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Ingreso esperado guardado'), findsOneWidget);
    expect(find.text('hasta el 20 dic (Prima de diciembre)'), findsOneWidget);
  });
}
