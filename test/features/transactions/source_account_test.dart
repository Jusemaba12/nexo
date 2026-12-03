import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/budgets/domain/entities/budget_overview.dart';
import 'package:nexo/features/budgets/infrastructure/repositories/in_memory_budget_repository.dart';
import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/features/planning/domain/entities/available_money.dart';
import 'package:nexo/features/planning/domain/entities/expected_income.dart';
import 'package:nexo/features/planning/domain/services/available_calculator.dart';
import 'package:nexo/features/transactions/application/use_cases/edit_transaction_use_case.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/domain/entities/manual_transaction_draft.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/features/transactions/domain/repositories/finance_repository.dart';
import 'package:nexo/features/transactions/domain/services/budget_scope.dart';
import 'package:nexo/features/transactions/domain/services/transaction_filter.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/features/transactions/infrastructure/repositories/in_memory_finance_repository.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';

import '../../helpers/app_harness.dart';

final DateTime _now = DateTime(2026, 12, 2, 10);
final DateTime _today = DateTime(2026, 12, 2);

Money _pesos(int units) => Money.units(units: units, currency: Currency.cop);

/// Hogar del ejemplo: Presupuesto mensual con $2.000.000 y Ahorros con
/// $5.000.000.
Future<InMemoryFinanceRepository> _household() async {
  final InMemoryFinanceRepository repo = InMemoryFinanceRepository(
    clock: () => _now,
  );
  await repo.createAccount(
    name: 'Ahorros',
    institution: 'Banco',
    kind: AccountKind.savings,
    balance: _pesos(5000000),
    category: AccountCategory.savings,
    categoryLabel: '',
  );
  await repo.createAccount(
    name: 'Presupuesto',
    institution: 'Banco',
    kind: AccountKind.savings,
    balance: _pesos(2000000),
    category: AccountCategory.monthlyBudget,
    categoryLabel: '',
  );
  return repo;
}

Future<FinancialSnapshot> _snapshot(InMemoryFinanceRepository repo) async =>
    (await repo.snapshot()).valueOrNull!;

Future<String> _accountId(InMemoryFinanceRepository repo, String name) async =>
    (await _snapshot(repo)).accounts
        .firstWhere((FinancialAccount a) => a.name == name)
        .id;

Future<Money> _balance(InMemoryFinanceRepository repo, String name) async =>
    (await _snapshot(repo)).accounts
        .firstWhere((FinancialAccount a) => a.name == name)
        .balance;

Future<void> _expense(
  InMemoryFinanceRepository repo, {
  required String account,
  required int pesos,
  required String description,
  TransactionCategory category = TransactionCategory.food,
}) async {
  await repo.createManual(
    draft: ManualTransactionDraft(
      accountId: await _accountId(repo, account),
      isIncome: false,
      amount: _pesos(pesos),
      occurredOn: _today,
      description: description,
      category: category,
    ),
    idempotencyKey: 'clave-$description',
  );
}

Future<Transaction> _tx(
  InMemoryFinanceRepository repo,
  String description,
) async => (await repo.transactions()).valueOrNull!.firstWhere(
  (Transaction t) => t.description == description,
);

/// Lo gastado del presupuesto en el mes (con o sin límite).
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

AvailableMoney _available(
  FinancialSnapshot s, {
  List<Obligation> obligations = const <Obligation>[],
  int goalsSaved = 0,
}) => computeAvailable(
  today: _today,
  accounts: s.accounts,
  obligations: obligations,
  incomes: const <ExpectedIncome>[],
  goalsSaved: _pesos(goalsSaved),
);

/// Los cuatro movimientos del ejemplo.
Future<InMemoryFinanceRepository> _example() async {
  final InMemoryFinanceRepository repo = await _household();
  await _expense(
    repo,
    account: 'Presupuesto',
    pesos: 200000,
    description: 'Mercado',
  );
  await _expense(
    repo,
    account: 'Ahorros',
    pesos: 300000,
    description: 'Tecnología',
    category: TransactionCategory.shopping,
  );
  await _expense(
    repo,
    account: 'Presupuesto',
    pesos: 100000,
    description: 'Transporte',
    category: TransactionCategory.transport,
  );
  await _expense(
    repo,
    account: 'Ahorros',
    pesos: 500000,
    description: 'Viaje',
    category: TransactionCategory.entertainment,
  );
  return repo;
}

/// Repositorio que solo anota lo que se le pide editar.
class _SpyRepository implements FinanceRepository {
  Map<String, Object> edited = <String, Object>{};

  @override
  Future<Result<void>> editTransaction({
    required String transactionId,
    required String accountId,
    required Money amount,
    required DateTime occurredOn,
    required String description,
  }) async {
    edited = <String, Object>{
      'account': accountId,
      'amount': amount,
      'day': occurredOn,
      'description': description,
    };
    return ok;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Transaction _bankExpense() => Transaction(
  id: 'tx-banco',
  accountId: 'cuenta-1',
  source: TransactionSource.emailAlert,
  description: 'COMPRA EXITO',
  merchant: 'exito',
  amount: _pesos(40000),
  type: TransactionType.expense,
  direction: TransactionDirection.outgoing,
  occurredOn: _today,
  status: TransactionStatus.posted,
  category: null,
  classification: Classification.unclassified,
  note: '',
  createdAt: _now,
);

void main() {
  group('saldos por cuenta de origen', () {
    test('el ejemplo: cada gasto baja solo su cuenta', () async {
      final InMemoryFinanceRepository repo = await _example();
      final FinancialSnapshot s = await _snapshot(repo);
      expect(await _balance(repo, 'Presupuesto'), _pesos(1700000));
      expect(await _balance(repo, 'Ahorros'), _pesos(4200000));
      expect(s.total, _pesos(5900000));
      // El mes del hogar suma cada gasto una vez.
      expect(s.expense, _pesos(1100000));
    });

    test('presupuestos y disponible ven solo el presupuesto mensual', () async {
      final InMemoryFinanceRepository repo = await _example();
      expect(await _budgetSpent(repo), _pesos(300000));
      final AvailableMoney m = _available(await _snapshot(repo));
      expect(m.budgetScoped, isTrue);
      expect(m.balance, _pesos(1700000));
      expect(m.available, _pesos(1700000));
    });

    test('sin cuenta de presupuesto mensual todo cuenta, como antes', () async {
      final InMemoryFinanceRepository repo = await _example();
      await repo.updateAccount(
        accountId: await _accountId(repo, 'Presupuesto'),
        name: 'Presupuesto',
        institution: 'Banco',
        category: AccountCategory.other,
        categoryLabel: '',
      );
      expect(await _budgetSpent(repo), _pesos(1100000));
      final AvailableMoney m = _available(await _snapshot(repo));
      expect(m.budgetScoped, isFalse);
      expect(m.balance, _pesos(5900000));
    });

    test('varias cuentas de presupuesto se suman y reclasificar recalcula '
        'también lo pasado', () async {
      final InMemoryFinanceRepository repo = await _example();
      await repo.createAccount(
        name: 'Efectivo',
        institution: '',
        kind: AccountKind.cash,
        balance: _pesos(100000),
        category: AccountCategory.monthlyBudget,
        categoryLabel: '',
      );
      await _expense(
        repo,
        account: 'Efectivo',
        pesos: 20000,
        description: 'Almuerzo',
      );
      expect(_available(await _snapshot(repo)).balance, _pesos(1780000));
      expect(await _budgetSpent(repo), _pesos(320000));

      final String savings = await _accountId(repo, 'Ahorros');
      Future<void> classify(AccountCategory category) => repo.updateAccount(
        accountId: savings,
        name: 'Ahorros',
        institution: 'Banco',
        category: category,
        categoryLabel: '',
      );
      await classify(AccountCategory.monthlyBudget);
      expect(await _budgetSpent(repo), _pesos(1120000));
      await classify(AccountCategory.savings);
      expect(await _budgetSpent(repo), _pesos(320000));
    });

    test('transferencias y préstamos no son gasto ni ingreso', () async {
      final InMemoryFinanceRepository repo = await _example();
      await repo.createTransfer(
        fromAccountId: await _accountId(repo, 'Ahorros'),
        toAccountId: await _accountId(repo, 'Presupuesto'),
        amount: _pesos(500000),
        occurredOn: _today,
        description: 'Paso',
        note: '',
        idempotencyKey: 'clave-paso',
      );
      repo.addLoanMovement(
        accountId: await _accountId(repo, 'Presupuesto'),
        amount: _pesos(50000),
        incoming: false,
        occurredOn: _today,
        description: 'Préstamo',
      );
      expect(await _balance(repo, 'Ahorros'), _pesos(3700000));
      expect(await _balance(repo, 'Presupuesto'), _pesos(2150000));
      expect(await _budgetSpent(repo), _pesos(300000));
      final FinancialSnapshot s = await _snapshot(repo);
      expect(s.expense, _pesos(1100000));
      expect(s.income, _pesos(0));
    });

    test('anular revierte solo la cuenta del movimiento', () async {
      final InMemoryFinanceRepository repo = await _example();
      await repo.reverse((await _tx(repo, 'Viaje')).id);
      expect(await _balance(repo, 'Ahorros'), _pesos(4700000));
      expect(await _balance(repo, 'Presupuesto'), _pesos(1700000));
      expect(await _budgetSpent(repo), _pesos(300000));
    });
  });

  group('editar un movimiento', () {
    test('cambiar la cuenta de origen mueve el gasto entre cuentas y '
        'presupuestos sin duplicarlo', () async {
      final InMemoryFinanceRepository repo = await _example();
      final Transaction t = await _tx(repo, 'Tecnología');
      final Result<void> r = await repo.editTransaction(
        transactionId: t.id,
        accountId: await _accountId(repo, 'Presupuesto'),
        amount: t.amount,
        occurredOn: t.occurredOn,
        description: t.description,
      );
      expect(r.isOk, isTrue);
      expect(await _balance(repo, 'Presupuesto'), _pesos(1400000));
      expect(await _balance(repo, 'Ahorros'), _pesos(4500000));
      expect(await _budgetSpent(repo), _pesos(600000));
      expect((await repo.transactions()).valueOrNull, hasLength(4));
      expect((await _snapshot(repo)).expense, _pesos(1100000));
    });

    test('cambiar el valor recalcula el saldo y el presupuesto', () async {
      final InMemoryFinanceRepository repo = await _example();
      final Transaction t = await _tx(repo, 'Mercado');
      await repo.editTransaction(
        transactionId: t.id,
        accountId: t.accountId,
        amount: _pesos(250000),
        occurredOn: t.occurredOn,
        description: 'Mercado grande',
      );
      expect(await _balance(repo, 'Presupuesto'), _pesos(1650000));
      expect(await _budgetSpent(repo), _pesos(350000));
      expect((await _tx(repo, 'Mercado grande')).amount, _pesos(250000));
    });

    test(
      'valor cero, fecha futura o un movimiento anulado no se editan',
      () async {
        final InMemoryFinanceRepository repo = await _example();
        final Transaction t = await _tx(repo, 'Mercado');
        Future<Result<void>> edit({Money? amount, DateTime? day}) =>
            repo.editTransaction(
              transactionId: t.id,
              accountId: t.accountId,
              amount: amount ?? t.amount,
              occurredOn: day ?? t.occurredOn,
              description: t.description,
            );
        expect(
          (await edit(amount: _pesos(0))).failureOrNull,
          isA<InvalidAmountFailure>(),
        );
        expect(
          (await edit(day: DateTime(2026, 12, 3))).failureOrNull,
          isA<InvalidDateFailure>(),
        );
        await repo.reverse(t.id);
        expect((await edit()).failureOrNull, isA<NotEditableFailure>());
      },
    );

    test(
      'lo del banco solo cambia de cuenta: se envía su valor original',
      () async {
        final _SpyRepository spy = _SpyRepository();
        final Transaction bank = _bankExpense();
        expect(bank.canEdit, isTrue);
        expect(bank.canEditDetails, isFalse);
        await EditTransactionUseCase(repository: spy).call(
          transaction: bank,
          accountId: 'cuenta-2',
          amount: _pesos(1),
          occurredOn: DateTime(2026, 11, 1),
          description: 'otra cosa',
        );
        expect(spy.edited, <String, Object>{
          'account': 'cuenta-2',
          'amount': _pesos(40000),
          'day': _today,
          'description': 'COMPRA EXITO',
        });
      },
    );
  });

  group('reglas', () {
    test('la cuenta propuesta es la del presupuesto mensual', () {
      FinancialAccount account(
        String id,
        AccountCategory category, {
        AccountKind kind = AccountKind.savings,
      }) => FinancialAccount(
        id: id,
        name: id,
        institution: '',
        kind: kind,
        balance: _pesos(0),
        confirmedBalance: null,
        confirmedAt: null,
        category: category,
      );
      expect(defaultSourceAccount(const <FinancialAccount>[]), isNull);
      expect(
        defaultSourceAccount(<FinancialAccount>[
          account(
            'tarjeta',
            AccountCategory.monthlyBudget,
            kind: AccountKind.creditCard,
          ),
          account('ahorros', AccountCategory.savings),
          account('presupuesto', AccountCategory.monthlyBudget),
        ])!.id,
        'presupuesto',
      );
      expect(
        defaultSourceAccount(<FinancialAccount>[
          account('ahorros', AccountCategory.savings),
        ])!.id,
        'ahorros',
      );
      final BudgetScope scope = BudgetScope(<FinancialAccount>[
        account('ahorros', AccountCategory.savings),
        account('presupuesto', AccountCategory.monthlyBudget),
      ]);
      expect(scope.includes('presupuesto'), isTrue);
      expect(scope.includes('ahorros'), isFalse);
      expect(scope.includes(null), isTrue);
    });

    test('lo gastado por cuenta suma el «Salió» del mes', () async {
      final InMemoryFinanceRepository repo = await _example();
      final List<Transaction> all = (await repo.transactions()).valueOrNull!;
      final DateTime month = DateTime(2026, 12);
      final List<({String accountId, Money amount})> byAccount =
          monthAccountSpend(all, month: month);
      expect(
        byAccount.map((({String accountId, Money amount}) s) => s.amount),
        <Money>[_pesos(800000), _pesos(300000)],
      );
      expect(byAccount.first.accountId, await _accountId(repo, 'Ahorros'));
      expect(
        byAccount.fold(
          _pesos(0),
          (Money total, ({String accountId, Money amount}) s) =>
              total + s.amount,
        ),
        monthFlows(all, month: month).expense,
      );
    });

    test('pagos fijos de Ahorros no se restan y las metas se cubren primero '
        'con Ahorros', () async {
      final InMemoryFinanceRepository repo = await _example();
      final FinancialSnapshot s = await _snapshot(repo);
      Obligation obligation(String id, String accountName) => Obligation(
        id: id,
        name: id,
        amount: _pesos(100000),
        category: TransactionCategory.housing,
        frequency: ObligationFrequency.monthly,
        firstDue: _today,
        nextDue: _today,
        accountId: s.accounts
            .firstWhere((FinancialAccount a) => a.name == accountName)
            .id,
      );
      final AvailableMoney m = _available(
        s,
        obligations: <Obligation>[
          obligation('Arriendo', 'Presupuesto'),
          obligation('Seguro', 'Ahorros'),
        ],
      );
      expect(m.committedItems.map((CommittedItem i) => i.name), <String>[
        'Arriendo',
      ]);
      // Ahorros (4.200.000) cubre una meta de 3.000.000.
      expect(_available(s, goalsSaved: 3000000).reserved, _pesos(0));
      // De 5.000.000 en metas, Ahorros cubre 4.200.000.
      final AvailableMoney short = _available(s, goalsSaved: 5000000);
      expect(short.reserved, _pesos(800000));
      expect(short.available, _pesos(900000));
    });
  });

  group('en la app', () {
    testWidgets('registrar propone la cuenta de presupuesto y editar cambia '
        'la cuenta de origen', (WidgetTester tester) async {
      final InMemoryFinanceRepository repo = await _example();
      await pumpUnlockedApp(
        tester,
        clock: () => _now,
        overrides: <Override>[
          financeRepositoryProvider.overrideWithValue(repo),
        ],
      );

      await tester.tap(find.bySemanticsLabel('Registrar un movimiento'));
      await tester.pumpAndSettle();
      final Finder sheet = find.byType(BottomSheet).first;
      expect(
        find.descendant(of: sheet, matching: find.text('Cuenta de origen')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sheet, matching: find.text('Presupuesto')),
        findsOneWidget,
      );
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Movimientos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tecnología'));
      await tester.pumpAndSettle();
      expect(find.text('Cuenta de origen'), findsOneWidget);

      await tester.tap(find.byTooltip('Editar movimiento'));
      await tester.pumpAndSettle();
      final Finder editor = find.byType(BottomSheet).first;
      expect(
        find.descendant(of: editor, matching: find.text('Editar movimiento')),
        findsOneWidget,
      );
      await tester.tap(
        find.descendant(of: editor, matching: find.text('Cuenta de origen')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Presupuesto').last);
      await tester.pumpAndSettle();
      await tapVisible(
        tester,
        find.descendant(of: editor, matching: find.text('Guardar cambios')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Movimiento actualizado'), findsOneWidget);

      expect(await _balance(repo, 'Presupuesto'), _pesos(1400000));
      expect(await _balance(repo, 'Ahorros'), _pesos(4500000));
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });
  });
}
