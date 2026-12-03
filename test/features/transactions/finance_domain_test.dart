import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/transactions/application/use_cases/annotate_transaction_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/create_account_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/create_manual_transaction_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/reverse_transaction_use_case.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/domain/entities/manual_transaction_draft.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/features/transactions/domain/services/transaction_filter.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/features/transactions/infrastructure/mappers/finance_mapper.dart';
import 'package:nexo/features/transactions/infrastructure/repositories/in_memory_finance_repository.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';

Money _pesos(int units) => Money.units(units: units, currency: Currency.cop);

void main() {
  late DateTime now;
  late InMemoryFinanceRepository repository;
  late ProviderContainer container;

  setUp(() {
    now = DateTime(2026, 11, 6, 10);
    repository = InMemoryFinanceRepository(clock: () => now);
    container = ProviderContainer.test(
      overrides: <Override>[
        financeRepositoryProvider.overrideWithValue(repository),
        clockProvider.overrideWithValue(() => now),
      ],
    );
  });

  Future<String> account({int pesos = 1000000}) async {
    await container
        .read(createAccountUseCaseProvider)
        .call(
          name: 'Ahorros',
          institution: 'Banco',
          kind: AccountKind.savings,
          balance: _pesos(pesos),
        );
    return (await repository.snapshot()).valueOrNull!.accounts.last.id;
  }

  Future<Result<void>> record({
    required String accountId,
    required int pesos,
    bool income = false,
    String description = 'Mercado',
    TransactionCategory? category,
    DateTime? day,
    String? key,
  }) => container
      .read(createManualTransactionUseCaseProvider)
      .call(
        draft: ManualTransactionDraft(
          accountId: accountId,
          isIncome: income,
          amount: _pesos(pesos),
          occurredOn: day ?? DateTime(2026, 11, 6),
          description: description,
          category: category,
        ),
        idempotencyKey: key ?? 'clave-$description-$pesos-$income',
      );

  Future<FinancialSnapshot> snapshot() async =>
      (await repository.snapshot()).valueOrNull!;

  group('saldo y resumen del mes', () {
    test('el saldo parte del saldo inicial y suma lo registrado', () async {
      final String id = await account();
      await record(accountId: id, pesos: 150000);
      await record(
        accountId: id,
        pesos: 2000000,
        income: true,
        description: 'Nómina',
      );
      final FinancialSnapshot s = await snapshot();
      expect(s.total, _pesos(2850000));
      expect(s.income, _pesos(2000000));
      expect(s.expense, _pesos(150000));
      expect(s.net, _pesos(1850000));
    });

    test('la misma clave no duplica el movimiento', () async {
      final String id = await account();
      await record(accountId: id, pesos: 150000, key: 'misma-clave');
      await record(accountId: id, pesos: 150000, key: 'misma-clave');
      expect((await repository.transactions()).valueOrNull, hasLength(1));
    });

    test('un saldo confirmado nuevo reemplaza lo anterior', () async {
      final String id = await account();
      await record(accountId: id, pesos: 150000);
      now = now.add(const Duration(minutes: 5));
      await repository.recordBalance(accountId: id, balance: _pesos(5000000));
      now = now.add(const Duration(minutes: 5));
      await record(accountId: id, pesos: 10000, description: 'Taxi');
      expect((await snapshot()).total, _pesos(4990000));
    });

    test('el mes pasado va aparte', () async {
      final String id = await account();
      await record(accountId: id, pesos: 80000, day: DateTime(2026, 10, 20));
      await record(accountId: id, pesos: 100000);
      final FinancialSnapshot s = await snapshot();
      expect(s.expense, _pesos(100000));
      expect(s.previousExpense, _pesos(80000));
    });

    test('anular devuelve el saldo y no se puede anular dos veces', () async {
      final String id = await account();
      await record(accountId: id, pesos: 150000);
      final Transaction tx =
          (await repository.transactions()).valueOrNull!.first;
      final ReverseTransactionUseCase reverse = container.read(
        reverseTransactionUseCaseProvider,
      );
      expect((await reverse(tx)).isOk, isTrue);
      expect((await snapshot()).total, _pesos(1000000));
      final Transaction reversed =
          (await repository.transactions()).valueOrNull!.first;
      expect(reversed.isReversed, isTrue);
      expect(
        (await reverse(reversed)).failureOrNull,
        const NotReversibleFailure(),
      );
    });
  });

  group('validación', () {
    test('importe, fecha y categoría se comprueban antes de guardar', () async {
      final String id = await account();
      expect(
        (await record(accountId: id, pesos: 0)).failureOrNull,
        const InvalidAmountFailure(),
      );
      expect(
        (await record(
          accountId: id,
          pesos: 10,
          day: DateTime(2026, 11, 7),
        )).failureOrNull,
        const InvalidDateFailure(),
      );
      expect(
        (await record(
          accountId: id,
          pesos: 10,
          category: TransactionCategory.salary,
        )).failureOrNull,
        const InvalidCategoryFailure(),
      );
    });

    test('la cuenta necesita nombre', () async {
      expect(
        (await container
                .read(createAccountUseCaseProvider)
                .call(
                  name: '  ',
                  institution: '',
                  kind: AccountKind.cash,
                  balance: _pesos(0),
                ))
            .failureOrNull,
        const InvalidAccountNameFailure(),
      );
    });
  });

  test('al corregir la categoría aprende el comercio', () async {
    final String id = await account();
    await record(accountId: id, pesos: 30000, description: 'Panadería La 80');
    final Transaction first =
        (await repository.transactions()).valueOrNull!.first;
    await container
        .read(annotateTransactionUseCaseProvider)
        .call(
          transaction: first,
          category: TransactionCategory.food,
          note: 'pan',
        );
    await record(
      accountId: id,
      pesos: 12000,
      description: 'Panadería La 80',
      key: 'otra-vez',
    );
    final List<Transaction> all =
        (await repository.transactions()).valueOrNull!;
    expect(all.first.category, TransactionCategory.food);
    expect(all.first.classification, Classification.history);
    expect(all.last.note, 'pan');
    expect(
      (await container
              .read(annotateTransactionUseCaseProvider)
              .call(
                transaction: first,
                category: TransactionCategory.salary,
                note: '',
              ))
          .failureOrNull,
      const InvalidCategoryFailure(),
    );
  });

  group('filtros de Actividad', () {
    Transaction tx({
      required String id,
      required bool income,
      required String description,
      TransactionCategory? category,
      DateTime? day,
      String account = 'a',
      TransactionStatus status = TransactionStatus.posted,
    }) => Transaction(
      id: id,
      accountId: account,
      source: TransactionSource.manual,
      description: description,
      merchant: description.toLowerCase(),
      amount: _pesos(1000),
      type: income ? TransactionType.income : TransactionType.expense,
      direction: income
          ? TransactionDirection.incoming
          : TransactionDirection.outgoing,
      occurredOn: day ?? DateTime(2026, 11, 6),
      status: status,
      category: category,
      classification: Classification.rule,
      note: '',
      createdAt: DateTime(2026, 11, 6),
    );

    final List<Transaction> all = <Transaction>[
      tx(
        id: '1',
        income: false,
        description: 'Éxito',
        category: TransactionCategory.food,
      ),
      tx(
        id: '2',
        income: true,
        description: 'Nómina',
        category: TransactionCategory.salary,
      ),
      tx(
        id: '3',
        income: false,
        description: 'Taxi',
        category: TransactionCategory.transport,
        day: DateTime(2026, 11, 5),
      ),
    ];

    List<String> ids(TransactionFilter filter) => <String>[
      for (final Transaction t in filterTransactions(all, filter: filter)) t.id,
    ];

    test('por tipo, categoría y texto sin tildes', () {
      expect(ids(const TransactionFilter()), <String>['1', '2', '3']);
      expect(
        ids(const TransactionFilter(kind: TransactionKindFilter.income)),
        <String>['2'],
      );
      expect(
        ids(
          const TransactionFilter(
            kind: TransactionKindFilter.expense,
            category: TransactionCategory.transport,
          ),
        ),
        <String>['3'],
      );
      expect(ids(const TransactionFilter(query: 'EXITO')), <String>['1']);
      expect(ids(const TransactionFilter(query: 'nomina')), <String>['2']);
    });

    test('por cuenta y por mes', () {
      final List<Transaction> mixed = <Transaction>[
        ...all,
        tx(id: '4', income: false, description: 'Luz', account: 'b'),
        tx(
          id: '5',
          income: false,
          description: 'Gas',
          day: DateTime(2026, 10, 20),
        ),
      ];
      List<String> of(TransactionFilter f) => <String>[
        for (final Transaction t in filterTransactions(mixed, filter: f)) t.id,
      ];
      expect(of(const TransactionFilter(accountId: 'b')), <String>['4']);
      expect(of(TransactionFilter(month: DateTime(2026, 10))), <String>['5']);
      expect(activeMonths(mixed, today: DateTime(2026, 12, 2)), <DateTime>[
        DateTime(2026, 12),
        DateTime(2026, 11),
        DateTime(2026, 10),
      ]);
    });

    test('lo que entró y salió en un mes cuenta solo lo confirmado', () {
      final List<Transaction> month = <Transaction>[
        ...all,
        tx(
          id: '6',
          income: false,
          description: 'Anulado',
          status: TransactionStatus.reversed,
        ),
        tx(
          id: '7',
          income: false,
          description: 'Otro mes',
          day: DateTime(2026, 10, 1),
        ),
      ];
      final ({Money income, Money expense}) flows = monthFlows(
        month,
        month: DateTime(2026, 11),
      );
      expect(flows.income, _pesos(1000));
      expect(flows.expense, _pesos(2000));
    });

    test('lo gastado por categoría en un mes va de mayor a menor', () {
      final List<CategorySpend> spend = monthCategorySpend(<Transaction>[
        tx(
          id: '1',
          income: false,
          description: 'A',
          category: TransactionCategory.food,
        ),
        tx(
          id: '2',
          income: false,
          description: 'B',
          category: TransactionCategory.food,
        ),
        tx(id: '3', income: false, description: 'C'),
        tx(id: '4', income: true, description: 'Nómina'),
        tx(
          id: '5',
          income: false,
          description: 'Otro mes',
          category: TransactionCategory.transport,
          day: DateTime(2026, 10, 3),
        ),
        tx(
          id: '6',
          income: false,
          description: 'Anulado',
          category: TransactionCategory.transport,
          status: TransactionStatus.reversed,
        ),
      ], month: DateTime(2026, 11));
      expect(spend, <CategorySpend>[
        (category: TransactionCategory.food, amount: _pesos(2000)),
        (category: TransactionCategory.otherExpense, amount: _pesos(1000)),
      ]);
    });

    test('agrupa por día en el mismo orden', () {
      final List<({DateTime day, List<Transaction> items})> days = groupByDay(
        all,
      );
      expect(days, hasLength(2));
      expect(days.first.items, hasLength(2));
      expect(days.last.day, DateTime(2026, 11, 5));
    });
  });

  test('la respuesta del servidor se lee bien', () {
    final FinancialSnapshot s = snapshotFromJson(<String, dynamic>{
      'today': '2026-11-06',
      'month_start': '2026-11-01',
      'accounts': <Object>[
        <String, dynamic>{
          'id': 'a1',
          'name': 'Ahorros',
          'institution': 'Banco',
          'kind': 'savings',
          'confirmed_cents': 100000000,
          'confirmed_at': '2026-11-01T14:00:00+00:00',
          'balance_cents': 85000000,
        },
      ],
      'total_cents': 85000000,
      'income_cents': 0,
      'expense_cents': 15000000,
      'previous_income_cents': 0,
      'previous_expense_cents': 0,
      'expense_by_category': <Object>[
        <String, dynamic>{'category': 'food', 'cents': 15000000},
        <String, dynamic>{'category': 'desconocida', 'cents': 1},
      ],
    });
    expect(s.total, _pesos(850000));
    expect(s.accounts.single.confirmedBalance, _pesos(1000000));
    expect(s.expenseByCategory.single.category, TransactionCategory.food);
    expect(
      financeFailureFromMessage('not_reversible'),
      const NotReversibleFailure(),
    );
    expect(financeFailureFromMessage('otra'), isNull);
    expect(dateKey(DateTime(2026, 1, 5)), '2026-01-05');
  });
}
