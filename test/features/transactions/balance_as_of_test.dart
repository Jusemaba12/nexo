import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/domain/entities/manual_transaction_draft.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/features/transactions/domain/services/confirmed_balance.dart';
import 'package:nexo/features/transactions/domain/services/transaction_filter.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/features/transactions/infrastructure/repositories/in_memory_finance_repository.dart';
import 'package:nexo/features/transactions/presentation/widgets/home_accounts.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';

import '../../helpers/app_harness.dart';

final DateTime _now = DateTime(2026, 12, 3, 10);
final DateTime _today = DateTime(2026, 12, 3);

Money _pesos(int units) => Money.units(units: units, currency: Currency.cop);

DateTime _daysAgo(int days) =>
    DateTime(_today.year, _today.month, _today.day - days);

/// El caso del hogar: las cuentas se crean hoy con su saldo inicial y
/// después se registran (o se asignan) movimientos de días anteriores.
Future<InMemoryFinanceRepository> _household() async {
  final InMemoryFinanceRepository repo = InMemoryFinanceRepository(
    clock: () => _now,
  );
  for (final (String name, int pesos, AccountCategory category)
      in <(String, int, AccountCategory)>[
        ('Presupuesto', 2000000, AccountCategory.monthlyBudget),
        ('Ahorros', 5000000, AccountCategory.savings),
        ('Efectivo', 300000, AccountCategory.other),
      ]) {
    await repo.createAccount(
      name: name,
      institution: '',
      kind: AccountKind.savings,
      balance: _pesos(pesos),
      category: category,
      categoryLabel: '',
    );
  }
  Future<void> add(
    String account,
    int pesos,
    int daysAgo,
    String description, {
    bool income = false,
  }) async => repo.createManual(
    draft: ManualTransactionDraft(
      accountId: await _id(repo, account),
      isIncome: income,
      amount: _pesos(pesos),
      occurredOn: _daysAgo(daysAgo),
      description: description,
      category: income
          ? TransactionCategory.otherIncome
          : TransactionCategory.food,
    ),
    idempotencyKey: 'clave-$description',
  );
  await add('Presupuesto', 200000, 10, 'Mercado');
  await add('Ahorros', 300000, 8, 'Compra');
  await add('Presupuesto', 100000, 5, 'Transporte');
  await add('Efectivo', 50000, 3, 'Almuerzo');
  await add('Ahorros', 100000, 2, 'Intereses', income: true);
  return repo;
}

Future<FinancialSnapshot> _snapshot(InMemoryFinanceRepository repo) async =>
    (await repo.snapshot()).valueOrNull!;

Future<String> _id(InMemoryFinanceRepository repo, String name) async =>
    (await _snapshot(repo)).accounts
        .firstWhere((FinancialAccount a) => a.name == name)
        .id;

Future<Money> _balance(InMemoryFinanceRepository repo, String name) async =>
    (await _snapshot(repo)).accounts
        .firstWhere((FinancialAccount a) => a.name == name)
        .balance;

Future<Transaction> _tx(InMemoryFinanceRepository repo, String name) async =>
    (await repo.transactions()).valueOrNull!.firstWhere(
      (Transaction t) => t.description == name,
    );

/// Fecha el saldo inicial de las tres cuentas un mes atrás (y el efectivo
/// el mismo día del almuerzo, que debe contar).
Future<void> _dateStartingBalances(InMemoryFinanceRepository repo) async {
  for (final (String name, int pesos, int daysAgo) in <(String, int, int)>[
    ('Presupuesto', 2000000, 30),
    ('Ahorros', 5000000, 30),
    ('Efectivo', 300000, 3),
  ]) {
    final Result<void> r = await repo.recordBalance(
      accountId: await _id(repo, name),
      balance: _pesos(pesos),
      asOf: _daysAgo(daysAgo),
    );
    expect(r.isOk, isTrue);
  }
}

void main() {
  group('saldo confirmado con fecha', () {
    test('con el saldo de hoy, los movimientos anteriores se dan por '
        'incluidos (lo que se veía)', () async {
      final InMemoryFinanceRepository repo = await _household();
      expect(await _balance(repo, 'Presupuesto'), _pesos(2000000));
      expect(await _balance(repo, 'Ahorros'), _pesos(5000000));
    });

    test('al fechar el saldo inicial, cada movimiento cambia solo su '
        'cuenta', () async {
      final InMemoryFinanceRepository repo = await _household();
      await _dateStartingBalances(repo);
      expect(await _balance(repo, 'Presupuesto'), _pesos(1700000));
      expect(await _balance(repo, 'Ahorros'), _pesos(4800000));
      expect(await _balance(repo, 'Efectivo'), _pesos(250000));
      expect((await _snapshot(repo)).total, _pesos(6750000));
    });

    test('cambiar de cuenta, anular, transferir y prestar después de '
        'fechar', () async {
      final InMemoryFinanceRepository repo = await _household();
      await _dateStartingBalances(repo);
      final Transaction compra = await _tx(repo, 'Compra');
      await repo.editTransaction(
        transactionId: compra.id,
        accountId: await _id(repo, 'Presupuesto'),
        amount: compra.amount,
        occurredOn: compra.occurredOn,
        description: compra.description,
      );
      expect(await _balance(repo, 'Presupuesto'), _pesos(1400000));
      expect(await _balance(repo, 'Ahorros'), _pesos(5100000));

      await repo.reverse((await _tx(repo, 'Mercado')).id);
      expect(await _balance(repo, 'Presupuesto'), _pesos(1600000));

      await repo.createTransfer(
        fromAccountId: await _id(repo, 'Ahorros'),
        toAccountId: await _id(repo, 'Presupuesto'),
        amount: _pesos(100000),
        occurredOn: _today,
        description: 'Paso',
        note: '',
        idempotencyKey: 'clave-paso',
      );
      repo.addLoanMovement(
        accountId: await _id(repo, 'Presupuesto'),
        amount: _pesos(50000),
        incoming: false,
        occurredOn: _today,
        description: 'Préstamo',
      );
      expect(await _balance(repo, 'Presupuesto'), _pesos(1650000));
      expect(await _balance(repo, 'Ahorros'), _pesos(5000000));
      // Transferencia y préstamo no son gasto ni ingreso.
      final List<Transaction> all = (await repo.transactions()).valueOrNull!;
      expect(
        monthFlows(all, month: DateTime(2026, 11)).expense,
        _pesos(450000),
      );
      expect(monthFlows(all, month: DateTime(2026, 12)).income, _pesos(100000));
      expect(monthFlows(all, month: DateTime(2026, 12)).expense, _pesos(0));
    });

    test('una fecha futura no vale y la de hoy es como antes', () async {
      final InMemoryFinanceRepository repo = await _household();
      final String id = await _id(repo, 'Presupuesto');
      expect(
        (await repo.recordBalance(
          accountId: id,
          balance: _pesos(1),
          asOf: DateTime(2026, 12, 4),
        )).failureOrNull,
        isA<InvalidDateFailure>(),
      );
      await repo.recordBalance(
        accountId: id,
        balance: _pesos(1000000),
        asOf: _today,
      );
      expect(await _balance(repo, 'Presupuesto'), _pesos(1000000));
    });
  });

  group('aviso de lo incluido en el saldo confirmado', () {
    FinancialAccount account(DateTime? confirmedAt) => FinancialAccount(
      id: 'a',
      name: 'Presupuesto',
      institution: '',
      kind: AccountKind.savings,
      balance: _pesos(0),
      confirmedBalance: _pesos(0),
      confirmedAt: confirmedAt,
    );
    Transaction tx(DateTime day, {DateTime? createdAt}) => Transaction(
      id: 't',
      accountId: 'a',
      source: TransactionSource.manual,
      description: '',
      merchant: '',
      amount: _pesos(1),
      type: TransactionType.expense,
      direction: TransactionDirection.outgoing,
      occurredOn: day,
      status: TransactionStatus.posted,
      category: null,
      classification: Classification.unclassified,
      note: '',
      createdAt: createdAt ?? _now,
    );

    test('antes del saldo, sí; después o sin saldo, no', () {
      final FinancialAccount confirmed = account(DateTime(2026, 12, 2, 22));
      expect(
        inConfirmedBalance(tx(DateTime(2026, 11, 20)), account: confirmed),
        isTrue,
      );
      expect(
        inConfirmedBalance(tx(DateTime(2026, 12, 3)), account: confirmed),
        isFalse,
      );
      // Mismo día: según se registró antes o después del saldo.
      expect(
        inConfirmedBalance(
          tx(DateTime(2026, 12, 2), createdAt: DateTime(2026, 12, 2, 9)),
          account: confirmed,
        ),
        isTrue,
      );
      expect(
        inConfirmedBalance(
          tx(DateTime(2026, 12, 2), createdAt: DateTime(2026, 12, 2, 23)),
          account: confirmed,
        ),
        isFalse,
      );
      expect(
        inConfirmedBalance(tx(DateTime(2026, 11, 20)), account: account(null)),
        isFalse,
      );
      // Un saldo fechado al empezar el 1 nov deja fuera solo lo anterior.
      final FinancialAccount dated = account(DateTime(2026, 11));
      expect(
        inConfirmedBalance(tx(DateTime(2026, 11, 20)), account: dated),
        isFalse,
      );
      expect(
        inConfirmedBalance(tx(DateTime(2026, 10, 31)), account: dated),
        isTrue,
      );
      expect(confirmedDay(dated), DateTime(2026, 11));
    });
  });

  group('en la app', () {
    testWidgets('el detalle avisa, «Actualizar saldo» pide la fecha y el '
        'saldo se conserva al volver a abrir la app', (
      WidgetTester tester,
    ) async {
      final InMemoryFinanceRepository repo = await _household();
      final List<Override> overrides = <Override>[
        financeRepositoryProvider.overrideWithValue(repo),
      ];
      await pumpUnlockedApp(tester, clock: () => _now, overrides: overrides);

      // Los intereses (1 dic) son anteriores al saldo de hoy: el detalle
      // lo explica.
      await tester.tap(find.bySemanticsLabel('Movimientos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Intereses'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('ya está incluido en ese saldo'),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Atrás'));
      await tester.pumpAndSettle();

      // La hoja de saldo tiene la fecha, hoy por defecto.
      await tester.tap(find.bySemanticsLabel('Inicio'));
      await tester.pumpAndSettle();
      await scrollTo(tester, 'Presupuesto');
      await tapVisible(tester, find.widgetWithText(AccountTile, 'Presupuesto'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Actualizar con el saldo del banco'));
      await tester.pumpAndSettle();
      expect(find.text('Saldo al'), findsOneWidget);
      expect(find.text('Hoy'), findsWidgets);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      // Fechado (como lo haría la hoja), el saldo baja y se conserva.
      await _dateStartingBalances(repo);
      await pumpUnlockedApp(tester, clock: () => _now, overrides: overrides);
      await tester.tap(find.bySemanticsLabel('Movimientos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Intereses'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('ya está incluido en ese saldo'),
        findsNothing,
      );
      expect(await _balance(repo, 'Ahorros'), _pesos(4800000));
    });
  });
}
