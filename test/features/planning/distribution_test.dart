import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/goals/application/use_cases/goals_use_case.dart';
import 'package:nexo/features/goals/domain/entities/goal.dart';
import 'package:nexo/features/goals/infrastructure/di/goal_providers.dart';
import 'package:nexo/features/goals/infrastructure/repositories/in_memory_goal_repository.dart';
import 'package:nexo/features/obligations/application/use_cases/obligations_use_case.dart';
import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/features/obligations/infrastructure/di/obligation_providers.dart';
import 'package:nexo/features/obligations/infrastructure/repositories/in_memory_obligation_repository.dart';
import 'package:nexo/features/planning/application/use_cases/planning_use_case.dart';
import 'package:nexo/features/planning/domain/entities/distribution.dart';
import 'package:nexo/features/planning/domain/failures/planning_failures.dart';
import 'package:nexo/features/planning/infrastructure/di/planning_providers.dart';
import 'package:nexo/features/planning/infrastructure/mappers/planning_mapper.dart';
import 'package:nexo/features/planning/infrastructure/repositories/in_memory_planning_repository.dart';
import 'package:nexo/features/transactions/application/use_cases/create_account_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/create_manual_transaction_use_case.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/manual_transaction_draft.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/features/transactions/infrastructure/repositories/in_memory_finance_repository.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';

import '../../helpers/app_harness.dart';

Money _pesos(int units) => Money.units(units: units, currency: Currency.cop);

DistributionLine _line(String id, DistributionKind kind, int pesos) =>
    DistributionLine(id: id, kind: kind, amount: _pesos(pesos));

void main() {
  test('asignado, reservado y lo que falta', () {
    final Distribution d = Distribution(
      id: 'd1',
      transactionId: 't1',
      income: _pesos(4000000),
      status: DistributionStatus.proposed,
      description: 'Nómina',
      occurredOn: DateTime(2026, 11, 23),
      lines: <DistributionLine>[
        _line('l1', DistributionKind.obligations, 1000000),
        _line('l2', DistributionKind.goal, 400000),
        _line('l3', DistributionKind.personal, 200000),
        _line('l4', DistributionKind.flexible, 2400000),
      ],
    );
    expect(d.assigned, _pesos(4000000));
    expect(d.reserving, _pesos(600000));
    expect(d.unassigned, _pesos(0));
    final Distribution over = Distribution(
      id: 'd1',
      transactionId: 't1',
      income: d.income,
      status: d.status,
      description: d.description,
      occurredOn: d.occurredOn,
      lines: <DistributionLine>[
        ...d.lines,
        _line('l5', DistributionKind.flexible, 1),
      ],
    );
    expect(over.unassigned.isNegative, isTrue);
  });

  group('con datos en memoria', () {
    late DateTime now;
    late InMemoryFinanceRepository finance;
    late InMemoryGoalRepository goals;
    late ProviderContainer container;
    late String account;

    setUp(() async {
      now = DateTime(2026, 11, 23, 10);
      finance = InMemoryFinanceRepository(clock: () => now);
      goals = InMemoryGoalRepository(clock: () => now);
      final InMemoryObligationRepository obligations =
          InMemoryObligationRepository(finance: finance);
      container = ProviderContainer.test(
        overrides: <Override>[
          financeRepositoryProvider.overrideWithValue(finance),
          goalRepositoryProvider.overrideWithValue(goals),
          obligationRepositoryProvider.overrideWithValue(obligations),
          planningRepositoryProvider.overrideWithValue(
            InMemoryPlanningRepository(
              finance: finance,
              obligations: obligations,
              goals: goals,
              clock: () => now,
            ),
          ),
          clockProvider.overrideWithValue(() => now),
        ],
      );
      await container
          .read(createAccountUseCaseProvider)
          .call(
            name: 'Ahorros',
            institution: '',
            kind: AccountKind.savings,
            balance: _pesos(0),
          );
      account = (await finance.snapshot()).valueOrNull!.accounts.single.id;
    });

    test('proponer, editar y aprobar registra el aporte a la meta', () async {
      await container
          .read(obligationsUseCaseProvider)
          .save(
            ObligationDraft(
              name: 'Arriendo',
              amount: _pesos(1000000),
              category: TransactionCategory.housing,
              frequency: ObligationFrequency.monthly,
              firstDue: DateTime(2026, 11, 28),
              accountId: account,
            ),
          );
      await container
          .read(goalsUseCaseProvider)
          .save(
            GoalDraft(
              name: 'Fondo de emergencias',
              kind: GoalKind.emergency,
              target: _pesos(10000000),
            ),
          );
      await container
          .read(createManualTransactionUseCaseProvider)
          .call(
            draft: ManualTransactionDraft(
              accountId: account,
              isIncome: true,
              amount: _pesos(4000000),
              occurredOn: DateTime(2026, 11, 23),
              description: 'Nómina',
            ),
            idempotencyKey: 'clave-nomina',
          );
      final Transaction income =
          (await finance.transactions()).valueOrNull!.single;
      final PlanningUseCase planning = container.read(planningUseCaseProvider);

      final String id = (await planning.prepareDistribution(income.id))
          .valueOrNull!;
      expect((await planning.prepareDistribution(income.id)).valueOrNull, id);
      Distribution d = (await planning.distributions()).valueOrNull!.single;
      expect(d.lines.map((DistributionLine l) => l.kind), <DistributionKind>[
        DistributionKind.obligations,
        DistributionKind.goal,
        DistributionKind.flexible,
      ]);
      expect(d.lines[0].amount, _pesos(1004000));
      expect(d.lines[1].amount, _pesos(400000));

      // Pasarse del ingreso no se aprueba.
      final DistributionLine flexible = d.lines.last;
      final Distribution tooMuch = Distribution(
        id: d.id,
        transactionId: d.transactionId,
        income: d.income,
        status: d.status,
        description: d.description,
        occurredOn: d.occurredOn,
        lines: <DistributionLine>[
          ...d.lines.take(2),
          flexible.withAmount(_pesos(9000000)),
        ],
      );
      expect(
        await planning.approveDistribution(tooMuch),
        const Err<void>(OverIncomeFailure()),
      );

      // Suben el fondo a $600.000 y aprueban.
      final Distribution edited = Distribution(
        id: d.id,
        transactionId: d.transactionId,
        income: d.income,
        status: d.status,
        description: d.description,
        occurredOn: d.occurredOn,
        lines: <DistributionLine>[
          d.lines[0],
          d.lines[1].withAmount(_pesos(600000)),
          flexible.withAmount(_pesos(2396000)),
        ],
      );
      expect((await planning.approveDistribution(edited)).isOk, isTrue);
      expect((await goals.goals()).valueOrNull!.single.saved, _pesos(600000));
      d = (await planning.distributions()).valueOrNull!.single;
      expect(d.status, DistributionStatus.approved);
      expect(
        await planning.approveDistribution(d),
        const Err<void>(DistributionNotPendingFailure()),
      );
    });

    test('un gasto no se reparte', () async {
      await container
          .read(createManualTransactionUseCaseProvider)
          .call(
            draft: ManualTransactionDraft(
              accountId: account,
              isIncome: false,
              amount: _pesos(1000),
              occurredOn: DateTime(2026, 11, 23),
              description: 'Café',
            ),
            idempotencyKey: 'clave-cafe',
          );
      final Transaction expense =
          (await finance.transactions()).valueOrNull!.single;
      expect(
        await container
            .read(planningUseCaseProvider)
            .prepareDistribution(expense.id),
        const Err<String>(NotDistributableFailure()),
      );
    });
  });

  test('la respuesta del servidor se lee bien', () {
    final Distribution d = distributionFromJson(<String, dynamic>{
      'id': 'd1',
      'transaction_id': 't1',
      'income_cents': 400000000,
      'status': 'proposed',
      'created_at': '2026-11-23T15:00:00+00:00',
      'decided_at': null,
      'decided_by_name': null,
      'description': 'Nómina',
      'occurred_on': '2026-11-23',
      'lines': <Object>[
        <String, dynamic>{
          'id': 'l1',
          'kind': 'obligations',
          'amount_cents': 100000000,
          'goal_id': null,
          'goal_name': null,
          'member_id': null,
          'member_name': null,
          'basis_cents': 100000000,
          'basis_date': '2026-12-23',
        },
        <String, dynamic>{
          'id': 'l2',
          'kind': 'personal',
          'amount_cents': 20000000,
          'member_name': 'Persona',
        },
      ],
    });
    expect(d.isPending, isTrue);
    expect(d.lines.first.basisDate, DateTime(2026, 12, 23));
    expect(d.lines.last.kind.reserves, isTrue);
    expect(d.lines.last.memberName, 'Persona');
    expect(
      planningFailureFromMessage('over_available'),
      const OverAvailableFailure(),
    );
    expect(
      planningFailureFromMessage('not_pending'),
      const DistributionNotPendingFailure(),
    );
  });

  testWidgets('repartir un ingreso desde su detalle y aprobar', (
    WidgetTester tester,
  ) async {
    await pumpUnlockedApp(tester, clock: () => DateTime(2026, 11, 23, 10));
    await tester.tap(find.text('Añadir cuenta'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nombre'),
      'Ahorros',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Saldo actual'),
      '0',
    );
    await tester.tap(find.text('Guardar cuenta'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Registrar un movimiento'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ingreso'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Valor'),
      '4000000',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Descripción'),
      'Nómina',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar ingreso'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await scrollTo(tester, 'Nómina');
    await tester.tap(find.text('Nómina').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Repartir este ingreso'));
    await tester.pumpAndSettle();
    expect(find.text('Reparto del ingreso'), findsOneWidget);
    expect(find.text('Flexible'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aprobar reparto'));
    await tester.pumpAndSettle();
    expect(find.text('Reparto aprobado'), findsOneWidget);
  });
}
