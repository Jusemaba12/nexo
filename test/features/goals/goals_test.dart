import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/goals/application/use_cases/goals_use_case.dart';
import 'package:nexo/features/goals/domain/entities/goal.dart';
import 'package:nexo/features/goals/domain/failures/goal_failures.dart';
import 'package:nexo/features/goals/domain/services/goal_planning.dart';
import 'package:nexo/features/goals/infrastructure/di/goal_providers.dart';
import 'package:nexo/features/goals/infrastructure/mappers/goal_mapper.dart';
import 'package:nexo/features/goals/infrastructure/repositories/in_memory_goal_repository.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';

import '../../helpers/app_harness.dart';

Money _pesos(int units) => Money.units(units: units, currency: Currency.cop);

void main() {
  test('meses y aporte mensual como en SQL', () {
    final DateTime today = DateTime(2026, 11, 23);
    expect(goalMonthsLeft(today: today, targetDate: DateTime(2027, 5, 23)), 6);
    expect(goalMonthsLeft(today: today, targetDate: DateTime(2027, 5, 24)), 7);
    expect(goalMonthsLeft(today: today, targetDate: DateTime(2026, 11, 30)), 1);
    expect(
      goalMonthlyNeeded(
        target: _pesos(3000000),
        saved: _pesos(600000),
        months: 6,
      ),
      _pesos(400000),
    );
    // Se redondea hacia arriba para no quedarse corto.
    expect(
      goalMonthlyNeeded(
        target: _pesos(1000000),
        saved: _pesos(0),
        months: 3,
      )!.minor,
      33333334,
    );
    expect(
      goalMonthlyNeeded(target: _pesos(100), saved: _pesos(100), months: 3),
      isNull,
    );
  });

  group('caso de uso', () {
    late DateTime now;
    late ProviderContainer container;

    setUp(() {
      now = DateTime(2026, 11, 23, 10);
      container = ProviderContainer.test(
        overrides: <Override>[
          goalRepositoryProvider.overrideWithValue(
            InMemoryGoalRepository(clock: () => now),
          ),
          clockProvider.overrideWithValue(() => now),
        ],
      );
    });

    test('validar, aportar, retirar y alcanzar', () async {
      final GoalsUseCase goals = container.read(goalsUseCaseProvider);
      GoalDraft draft({
        String name = 'Viaje',
        int pesos = 3000000,
        DateTime? date,
      }) => GoalDraft(
        name: name,
        kind: GoalKind.travel,
        target: _pesos(pesos),
        targetDate: date ?? DateTime(2027, 5, 23),
      );
      expect(
        await goals.save(draft(name: '')),
        const Err<String>(InvalidGoalNameFailure()),
      );
      expect(
        await goals.save(draft(pesos: 0)),
        const Err<String>(InvalidAmountFailure()),
      );
      expect(
        await goals.save(draft(date: DateTime(2026, 11, 23))),
        const Err<String>(InvalidDateFailure()),
      );
      await goals.save(draft());
      Goal trip = (await goals.goals()).valueOrNull!.single;
      expect(trip.monthlyNeeded, _pesos(500000));

      await goals.contribute(goal: trip, amount: _pesos(600000));
      trip = (await goals.goals()).valueOrNull!.single;
      expect(trip.saved, _pesos(600000));
      expect(trip.monthlyNeeded, _pesos(400000));
      expect(trip.progress, closeTo(0.2, 0.0001));

      expect(
        await goals.contribute(
          goal: trip,
          amount: _pesos(700000),
          withdraw: true,
        ),
        const Err<void>(InsufficientGoalBalanceFailure()),
      );
      await goals.contribute(
        goal: trip,
        amount: _pesos(100000),
        withdraw: true,
      );
      trip = (await goals.goals()).valueOrNull!.single;
      expect(trip.saved, _pesos(500000));
      expect(trip.contributions.first.amount, _pesos(-100000));

      await goals.contribute(goal: trip, amount: _pesos(2500000));
      trip = (await goals.goals()).valueOrNull!.single;
      expect(trip.isAchieved, isTrue);
      expect(trip.monthlyNeeded, isNull);
      expect(trip.remaining, const Money.zero(currency: Currency.cop));
    });
  });

  test('la respuesta del servidor se lee bien', () {
    final Goal goal = goalFromJson(<String, dynamic>{
      'id': 'g1',
      'name': 'Viaje',
      'kind': 'travel',
      'target_cents': 300000000,
      'target_date': '2027-05-23',
      'saved_cents': 60000000,
      'achieved_at': null,
      'months_left': 6,
      'monthly_needed_cents': 40000000,
      'contributions': <Object>[
        <String, dynamic>{
          'amount_cents': 60000000,
          'note': '',
          'contributed_on': '2026-11-23',
        },
      ],
    });
    expect(goal.kind, GoalKind.travel);
    expect(goal.monthlyNeeded, _pesos(400000));
    expect(goal.contributions.single.date, DateTime(2026, 11, 23));
    expect(
      goalFailureFromMessage('insufficient_goal_balance'),
      const InsufficientGoalBalanceFailure(),
    );
  });

  testWidgets('crear una meta y aportar desde Plan → Metas', (
    WidgetTester tester,
  ) async {
    await pumpUnlockedApp(tester, clock: () => DateTime(2026, 11, 23, 10));
    await tester.tap(find.bySemanticsLabel('Plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Metas'));
    await tester.pumpAndSettle();
    expect(find.text('Sin metas por ahora'), findsOneWidget);

    // «Nueva meta» es la última fila de la lista.
    await tester.tap(find.text('Nueva meta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Viaje'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, '¿Cuánto necesitan?'),
      '3000000',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -800));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Meta guardada'), findsOneWidget);
    expect(find.text(r'$ 0 de $ 3.000.000'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Aportar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, '600000');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Aporte registrado'), findsOneWidget);
    expect(find.text(r'$ 600.000 de $ 3.000.000'), findsOneWidget);
  });
}
