import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/budgets/domain/entities/budget_overview.dart';
import 'package:nexo/features/budgets/infrastructure/repositories/in_memory_budget_repository.dart';
import 'package:nexo/features/transactions/application/use_cases/create_transfer_from_many_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/delete_transaction_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/split_transaction_use_case.dart';
import 'package:nexo/features/transactions/domain/entities/account_share.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/domain/entities/manual_transaction_draft.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/features/transactions/domain/services/transaction_filter.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/features/transactions/infrastructure/repositories/in_memory_finance_repository.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';

import '../../helpers/app_harness.dart';

final DateTime _now = DateTime(2026, 12, 9, 10);
final DateTime _today = DateTime(2026, 12, 9);

Money _pesos(int units) => Money.units(units: units, currency: Currency.cop);

/// Presupuesto mensual con $3.000.000, Ahorros con $5.000.000 y Bolsillo
/// con $2.000.000 (ADR-026).
Future<InMemoryFinanceRepository> _household() async {
  final InMemoryFinanceRepository repo = InMemoryFinanceRepository(
    clock: () => _now,
  );
  for (final (String name, int pesos, AccountCategory category)
      in <(String, int, AccountCategory)>[
        ('Presupuesto', 3000000, AccountCategory.monthlyBudget),
        ('Ahorros', 5000000, AccountCategory.savings),
        ('Bolsillo', 2000000, AccountCategory.other),
      ]) {
    await repo.createAccount(
      name: name,
      institution: 'Banco',
      kind: AccountKind.savings,
      balance: _pesos(pesos),
      category: category,
      categoryLabel: '',
    );
  }
  return repo;
}

Future<FinancialSnapshot> _snapshot(InMemoryFinanceRepository repo) async =>
    (await repo.snapshot()).valueOrNull!;

Future<String> _id(InMemoryFinanceRepository repo, String name) async =>
    (await _snapshot(repo)).accounts
        .firstWhere((FinancialAccount a) => a.name == name)
        .id;

/// Saldos en pesos por nombre de cuenta.
Future<Map<String, int>> _balances(InMemoryFinanceRepository repo) async =>
    <String, int>{
      for (final FinancialAccount a in (await _snapshot(repo)).accounts)
        a.name: a.balance.minor ~/ 100,
    };

Future<String> _expense(
  InMemoryFinanceRepository repo, {
  required int pesos,
  required String description,
  String account = 'Presupuesto',
}) async => (await repo.createManual(
  draft: ManualTransactionDraft(
    accountId: await _id(repo, account),
    isIncome: false,
    amount: _pesos(pesos),
    occurredOn: _today,
    description: description,
    category: TransactionCategory.food,
  ),
  idempotencyKey: 'clave-$description',
)).valueOrNull!;

Future<List<Transaction>> _list(InMemoryFinanceRepository repo) async =>
    (await repo.transactions()).valueOrNull!;

/// Lo gastado del presupuesto mensual en el mes.
Future<Money> _budgetSpent(InMemoryFinanceRepository repo) async {
  final BudgetOverview o = (await InMemoryBudgetRepository(
    finance: repo,
    clock: () => _now,
  ).overview()).valueOrNull!;
  return o.lines.fold<Money>(
    o.unbudgetedSpent,
    (Money total, BudgetLine l) => total + l.spent,
  );
}

Future<List<AccountShare>> _shares(
  InMemoryFinanceRepository repo,
  Map<String, int> pesos,
) async => <AccountShare>[
  for (final MapEntry<String, int> e in pesos.entries)
    AccountShare(accountId: await _id(repo, e.key), amount: _pesos(e.value)),
];

void main() {
  group('dividir entre cuentas (ADR-026)', () {
    test('un gasto de una sola cuenta baja solo esa cuenta', () async {
      final InMemoryFinanceRepository repo = await _household();
      await _expense(repo, pesos: 100000, description: 'Panadería');
      expect(await _balances(repo), <String, int>{
        'Presupuesto': 2900000,
        'Ahorros': 5000000,
        'Bolsillo': 2000000,
      });
      expect((await _snapshot(repo)).expense, _pesos(100000));
    });

    test('cada cuenta baja su parte; el presupuesto solo cuenta la suya y '
        'el mes no se duplica', () async {
      final InMemoryFinanceRepository repo = await _household();
      final String id = await _expense(
        repo,
        pesos: 2000000,
        description: 'Mercado grande',
      );
      final Transaction tx = (await _list(repo))
          .firstWhere((Transaction t) => t.id == id);
      // La suma tiene que cuadrar (sin tocar nada si no).
      final Result<void> short = await SplitTransactionUseCase(repository: repo)
          .call(
            transaction: tx,
            total: tx.amount,
            shares: await _shares(repo, <String, int>{
              'Bolsillo': 1000000,
              'Ahorros': 500000,
            }),
            idempotencyKey: 'dividir-corto',
          );
      expect(short.failureOrNull, isA<SplitMismatchFailure>());
      expect((await _balances(repo))['Presupuesto'], 1000000);

      final Result<void> ok = await SplitTransactionUseCase(repository: repo)
          .call(
            transaction: tx,
            total: tx.amount,
            shares: await _shares(repo, <String, int>{
              'Bolsillo': 1000000,
              'Ahorros': 500000,
              'Presupuesto': 500000,
            }),
            idempotencyKey: 'dividir-bien',
          );
      expect(ok.isOk, isTrue);
      expect(await _balances(repo), <String, int>{
        'Presupuesto': 2500000,
        'Ahorros': 4500000,
        'Bolsillo': 1000000,
      });
      expect((await _snapshot(repo)).expense, _pesos(2000000));
      expect(await _budgetSpent(repo), _pesos(500000));

      // En la lista es un solo movimiento: el total y tres cuentas.
      final List<TransactionEntry> entries = collapseSplits(await _list(repo));
      expect(entries, hasLength(1));
      expect(entries.single.total, _pesos(2000000));
      expect(entries.single.accounts, 3);
      expect(entries.single.transaction.category, TransactionCategory.food);
    });

    test('cambiar la división reemplaza las partes', () async {
      final InMemoryFinanceRepository repo = await _household();
      final String id = await _expense(
        repo,
        pesos: 2000000,
        description: 'Mercado grande',
      );
      Transaction tx = (await _list(repo))
          .firstWhere((Transaction t) => t.id == id);
      await repo.split(
        transactionId: tx.id,
        shares: await _shares(repo, <String, int>{
          'Bolsillo': 1000000,
          'Presupuesto': 1000000,
        }),
        idempotencyKey: 'primera',
      );
      tx = (await _list(repo)).first;
      expect(tx.canEdit, isFalse);
      await repo.split(
        transactionId: tx.id,
        shares: await _shares(repo, <String, int>{
          'Bolsillo': 1500000,
          'Ahorros': 500000,
        }),
        idempotencyKey: 'segunda',
      );
      expect(await _balances(repo), <String, int>{
        'Presupuesto': 3000000,
        'Ahorros': 4500000,
        'Bolsillo': 500000,
      });
      expect((await _snapshot(repo)).expense, _pesos(2000000));
      expect(await _budgetSpent(repo), _pesos(0));
      expect(collapseSplits(await _list(repo)).single.accounts, 2);
    });
  });

  group('eliminar (ADR-026)', () {
    test('un movimiento dividido se elimina con todas sus partes', () async {
      final InMemoryFinanceRepository repo = await _household();
      final String id = await _expense(
        repo,
        pesos: 2000000,
        description: 'Mercado grande',
      );
      await repo.split(
        transactionId: id,
        shares: await _shares(repo, <String, int>{
          'Bolsillo': 1000000,
          'Ahorros': 500000,
          'Presupuesto': 500000,
        }),
        idempotencyKey: 'dividir',
      );
      final Transaction part = (await _list(repo)).first;
      final Result<void> result = await DeleteTransactionUseCase(
        repository: repo,
      ).call(part);
      expect(result.isOk, isTrue);
      expect(await _balances(repo), <String, int>{
        'Presupuesto': 3000000,
        'Ahorros': 5000000,
        'Bolsillo': 2000000,
      });
      expect((await _snapshot(repo)).expense, _pesos(0));
      expect(await _budgetSpent(repo), _pesos(0));
      expect(await _list(repo), isEmpty);
      // Otra vez no hace nada ni duplica el ajuste.
      expect((await repo.delete(part.id)).isOk, isTrue);
      expect((await _balances(repo))['Bolsillo'], 2000000);
    });

    test('un movimiento de un préstamo no se elimina', () async {
      final InMemoryFinanceRepository repo = await _household();
      repo.addLoanMovement(
        accountId: await _id(repo, 'Bolsillo'),
        amount: _pesos(100000),
        incoming: false,
        occurredOn: _today,
        description: 'Préstamo a Ana',
      );
      final Transaction loan = (await _list(repo)).single;
      expect(loan.canDelete, isFalse);
      final Result<void> result = await DeleteTransactionUseCase(
        repository: repo,
      ).call(loan);
      expect(result.failureOrNull, isA<LoanMovementFailure>());
      expect((await _balances(repo))['Bolsillo'], 1900000);
    });
  });

  group('transferencia desde varias cuentas (ADR-026)', () {
    test('cada origen baja lo suyo, el destino sube la suma y no es gasto; '
        'eliminarla revierte todas las partes', () async {
      final InMemoryFinanceRepository repo = await _household();
      final CreateTransferFromManyUseCase transfer =
          CreateTransferFromManyUseCase(repository: repo, clock: () => _now);
      final Result<void> same = await transfer.call(
        sources: await _shares(repo, <String, int>{'Presupuesto': 1000}),
        toAccountId: await _id(repo, 'Presupuesto'),
        occurredOn: _today,
        description: '',
        note: '',
        idempotencyKey: 'misma',
      );
      expect(same.failureOrNull, isA<SameAccountFailure>());

      for (int i = 0; i < 2; i++) {
        final Result<void> ok = await transfer.call(
          sources: await _shares(repo, <String, int>{
            'Bolsillo': 300000,
            'Ahorros': 200000,
          }),
          toAccountId: await _id(repo, 'Presupuesto'),
          occurredOn: _today,
          description: 'Para el mes',
          note: '',
          idempotencyKey: 'varios-origenes',
        );
        expect(ok.isOk, isTrue);
      }
      expect(await _balances(repo), <String, int>{
        'Presupuesto': 3500000,
        'Ahorros': 4800000,
        'Bolsillo': 1700000,
      });
      final FinancialSnapshot snap = await _snapshot(repo);
      expect(snap.expense, _pesos(0));
      expect(snap.income, _pesos(0));
      final List<Transaction> legs = await _list(repo);
      expect(legs, hasLength(3));

      await repo.delete(
        legs.firstWhere((Transaction t) => t.direction.name == 'incoming').id,
      );
      expect(await _balances(repo), <String, int>{
        'Presupuesto': 3000000,
        'Ahorros': 5000000,
        'Bolsillo': 2000000,
      });
      expect(await _list(repo), isEmpty);
    });
  });

  group('hora (ADR-026)', () {
    Transaction tx({
      TransactionSource source = TransactionSource.manual,
      DateTime? createdAt,
      DateTime? occurredAt,
    }) => Transaction(
      id: 't',
      accountId: 'a',
      source: source,
      description: '',
      merchant: '',
      amount: _pesos(1000),
      type: TransactionType.expense,
      direction: TransactionDirection.outgoing,
      occurredOn: DateTime(2026, 12, 9),
      status: TransactionStatus.posted,
      category: null,
      classification: Classification.unclassified,
      note: '',
      createdAt: createdAt ?? DateTime.utc(2026, 12, 9, 20, 15),
      occurredAt: occurredAt,
    );

    test('a mano el mismo día: la hora del registro en Bogotá', () {
      expect(tx().time, DateTime(2026, 12, 9, 15, 15));
    });

    test('a mano con fecha anterior: sin hora, no se inventa', () {
      expect(tx(createdAt: DateTime.utc(2026, 12, 10, 14)).time, isNull);
    });

    test('del banco: la hora del movimiento, no la de llegada', () {
      expect(
        tx(
          source: TransactionSource.emailAlert,
          occurredAt: DateTime.utc(2026, 12, 9, 13, 5),
        ).time,
        DateTime(2026, 12, 9, 8, 5),
      );
      expect(tx(source: TransactionSource.emailAlert).time, isNull);
    });
  });

  testWidgets('dividir un gasto desde su detalle y verlo como uno solo', (
    WidgetTester tester,
  ) async {
    final InMemoryFinanceRepository repo = await _household();
    await _expense(repo, pesos: 2000000, description: 'Mercado grande');
    await pumpUnlockedApp(
      tester,
      clock: () => _now,
      overrides: <Override>[financeRepositoryProvider.overrideWithValue(repo)],
    );
    await tester.tap(find.bySemanticsLabel('Movimientos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mercado grande'));
    await tester.pumpAndSettle();
    await tapVisible(
      tester,
      find.text('Dividir entre cuentas', skipOffstage: false),
    );
    await tester.pumpAndSettle();
    // Presupuesto ya pone todo: se baja a 500.000 y se suman las demás.
    await tester.tap(find.text('Presupuesto').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '500000');
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Falta repartir'), findsOneWidget);
    await tester.tap(find.text('Ahorros').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ahorros').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '500000');
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bolsillo').last);
    await tester.pumpAndSettle();
    expect(find.text('Ya está repartido todo el valor.'), findsOneWidget);
    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();
    expect(find.text('División guardada'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(await _balances(repo), <String, int>{
      'Presupuesto': 2500000,
      'Ahorros': 4500000,
      'Bolsillo': 1000000,
    });
    // En Actividad es una sola fila, con el total.
    expect(find.text('Mercado grande'), findsOneWidget);
    expect(find.textContaining('3 cuentas'), findsOneWidget);
  });

  testWidgets('registrar un gasto y una transferencia divididos entre '
      'cuentas', (WidgetTester tester) async {
    final InMemoryFinanceRepository repo = await _household();
    await pumpUnlockedApp(
      tester,
      clock: () => _now,
      overrides: <Override>[financeRepositoryProvider.overrideWithValue(repo)],
    );

    Future<void> openWith(String kind, String amount) async {
      await tester.tap(find.bySemanticsLabel('Registrar un movimiento'));
      await tester.pumpAndSettle();
      final Finder sheet = find.byType(BottomSheet).first;
      if (kind != 'Gasto') {
        await tester.tap(
          find.descendant(of: sheet, matching: find.text(kind)).first,
        );
        await tester.pumpAndSettle();
      }
      for (final String digit in amount.split('')) {
        await tapVisible(
          tester,
          find.descendant(of: sheet, matching: find.text(digit)).first,
        );
        await tester.pump();
      }
      await tapVisible(tester, find.text('Dividir'));
      await tester.pumpAndSettle();
    }

    // Gasto de 300.000: la cuenta propuesta pone todo; se baja a 100.000
    // y Bolsillo toma lo que falta.
    await openWith('Gasto', '300000');
    await tester.tap(find.text('Presupuesto').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '100000');
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bolsillo').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();
    expect(find.text('2 cuentas'), findsOneWidget);
    await tapVisible(tester, find.text('Guardar gasto'));
    await tester.pumpAndSettle();
    expect(find.text('Gasto registrado'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(await _balances(repo), <String, int>{
      'Presupuesto': 2900000,
      'Ahorros': 5000000,
      'Bolsillo': 1800000,
    });
    expect((await _snapshot(repo)).expense, _pesos(300000));

    // Transferencia de 500.000 desde Presupuesto y Bolsillo hacia Ahorros
    // (el destino propuesto, que no aparece entre los orígenes).
    await openWith('Transferencia', '500000');
    await tester.tap(find.text('Presupuesto').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '200000');
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bolsillo').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Guardar transferencia'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(await _balances(repo), <String, int>{
      'Presupuesto': 2700000,
      'Ahorros': 5500000,
      'Bolsillo': 1500000,
    });
    expect((await _snapshot(repo)).expense, _pesos(300000));
  });
}
