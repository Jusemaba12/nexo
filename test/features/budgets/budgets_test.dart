import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/budgets/application/use_cases/budgets_use_case.dart';
import 'package:nexo/features/budgets/domain/entities/budget_overview.dart';
import 'package:nexo/features/budgets/infrastructure/di/budget_providers.dart';
import 'package:nexo/features/budgets/infrastructure/mappers/budget_mapper.dart';
import 'package:nexo/features/budgets/infrastructure/repositories/in_memory_budget_repository.dart';
import 'package:nexo/features/transactions/application/use_cases/create_account_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/create_manual_transaction_use_case.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/manual_transaction_draft.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/features/transactions/infrastructure/repositories/in_memory_finance_repository.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';

import '../../helpers/app_harness.dart';

Money _pesos(int units) => Money.units(units: units, currency: Currency.cop);

void main() {
  test('la barra avisa al 80 % y cuando se pasan', () {
    BudgetLine line(int spent) => BudgetLine(
      category: TransactionCategory.food,
      limit: _pesos(100000),
      spent: _pesos(spent),
      previousSpent: _pesos(0),
    );
    expect(line(50000).isNear, isFalse);
    expect(line(80000).isNear, isTrue);
    expect(line(120000).isOver, isTrue);
    expect(line(120000).remaining, _pesos(-20000));
  });

  test('gastado por categoría, sin presupuesto y quitar', () async {
    final DateTime now = DateTime(2026, 11, 23, 10);
    final InMemoryFinanceRepository finance = InMemoryFinanceRepository(
      clock: () => now,
    );
    final ProviderContainer container = ProviderContainer.test(
      overrides: <Override>[
        financeRepositoryProvider.overrideWithValue(finance),
        budgetRepositoryProvider.overrideWithValue(
          InMemoryBudgetRepository(finance: finance, clock: () => now),
        ),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    await container
        .read(createAccountUseCaseProvider)
        .call(
          name: 'Bancolombia',
          institution: '',
          kind: AccountKind.savings,
          balance: _pesos(1000000),
        );
    final String account =
        (await finance.snapshot()).valueOrNull!.accounts.single.id;
    Future<void> spend(int pesos, TransactionCategory category, String key) =>
        container
            .read(createManualTransactionUseCaseProvider)
            .call(
              draft: ManualTransactionDraft(
                accountId: account,
                isIncome: false,
                amount: _pesos(pesos),
                occurredOn: DateTime(2026, 11, 20),
                description: key,
                category: category,
              ),
              idempotencyKey: 'clave-$key',
            );
    await spend(250000, TransactionCategory.food, 'mercado');
    await spend(70000, TransactionCategory.entertainment, 'cine');

    final BudgetsUseCase budgets = container.read(budgetsUseCaseProvider);
    expect(
      await budgets.setBudget(
        category: TransactionCategory.salary,
        limit: _pesos(1),
      ),
      const Err<void>(InvalidCategoryFailure()),
    );
    await budgets.setBudget(
      category: TransactionCategory.food,
      limit: _pesos(800000),
    );
    BudgetOverview overview = (await budgets.overview()).valueOrNull!;
    expect(overview.lines.single.spent, _pesos(250000));
    expect(overview.unbudgetedSpent, _pesos(70000));
    expect(overview.totalLimit, _pesos(800000));

    await budgets.remove(TransactionCategory.food);
    overview = (await budgets.overview()).valueOrNull!;
    expect(overview.lines, isEmpty);
  });

  test('la respuesta del servidor se lee bien', () {
    final BudgetOverview overview = budgetOverviewFromJson(<String, dynamic>{
      'month': '2026-11-01',
      'lines': <Object>[
        <String, dynamic>{
          'category': 'restaurants',
          'limit_cents': 20000000,
          'spent_cents': 5000000,
          'previous_spent_cents': 3000000,
        },
        <String, dynamic>{'category': 'desconocida', 'limit_cents': 1},
      ],
      'unbudgeted_spent_cents': 7000000,
    });
    expect(overview.month, DateTime(2026, 11));
    expect(overview.lines.single.category, TransactionCategory.restaurants);
    expect(overview.lines.single.previousSpent, _pesos(30000));
    expect(overview.unbudgetedSpent, _pesos(70000));
  });

  testWidgets('crear un presupuesto desde Inicio', (WidgetTester tester) async {
    await pumpUnlockedApp(tester);
    await tester.tap(find.text('Añadir cuenta'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nombre'),
      'Ahorros',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Saldo actual'),
      '1000000',
    );
    await tester.tap(find.text('Guardar cuenta'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await scrollTo(tester, 'Presupuestos');
    await tester.tap(find.text('Presupuestos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Añadir presupuesto'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alimentación'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, '800000');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Presupuesto guardado'), findsOneWidget);
    expect(find.text(r'$ 0 de $ 800.000'), findsOneWidget);
    expect(find.text(r'Quedan $ 800.000'), findsOneWidget);
  });
}
