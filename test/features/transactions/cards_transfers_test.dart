import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/transactions/application/use_cases/annotate_transaction_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/create_account_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/create_manual_transaction_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/create_transfer_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/reverse_transaction_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/set_credit_limit_use_case.dart';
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

/// Tarjetas de crédito (saldo negativo = deuda) y transferencias entre
/// cuentas, que no son ingreso ni gasto. La referencia es la del servidor,
/// probada en `supabase/tests/cards_transfers_test.sql`.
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

  Future<FinancialSnapshot> snapshot() async =>
      (await repository.snapshot()).valueOrNull!;

  Future<String> account({
    required String name,
    required AccountKind kind,
    required int pesos,
    int? limit,
  }) async {
    final Result<void> result = await container
        .read(createAccountUseCaseProvider)
        .call(
          name: name,
          institution: 'Banco',
          kind: kind,
          balance: _pesos(pesos),
          creditLimit: limit == null ? null : _pesos(limit),
        );
    expect(result.isOk, isTrue);
    return (await snapshot()).accounts.last.id;
  }

  Future<Result<void>> transfer({
    required String from,
    required String to,
    required int pesos,
    String key = 'clave-transferencia',
  }) => container
      .read(createTransferUseCaseProvider)
      .call(
        fromAccountId: from,
        toAccountId: to,
        amount: _pesos(pesos),
        occurredOn: DateTime(2026, 11, 6),
        description: 'Pago tarjeta',
        note: '',
        idempotencyKey: key,
      );

  FinancialAccount byId(FinancialSnapshot s, String id) =>
      s.accounts.firstWhere((FinancialAccount a) => a.id == id);

  test(
    'la tarjeta guarda la deuda en negativo y calcula lo disponible',
    () async {
      await account(name: 'Nu', kind: AccountKind.savings, pesos: 3000000);
      final String card = await account(
        name: 'Visa',
        kind: AccountKind.creditCard,
        pesos: -500000,
        limit: 2000000,
      );
      final FinancialSnapshot s = await snapshot();
      final FinancialAccount visa = byId(s, card);
      expect(visa.isCreditCard, isTrue);
      expect(visa.debt, _pesos(500000));
      expect(visa.availableCredit, _pesos(1500000));
      expect(s.available, _pesos(3000000));
      expect(s.creditDebt, _pesos(500000));
      expect(s.total, _pesos(2500000));
    },
  );

  test('una compra con la tarjeta sube la deuda y es gasto', () async {
    final String card = await account(
      name: 'Visa',
      kind: AccountKind.creditCard,
      pesos: 0,
    );
    await container
        .read(createManualTransactionUseCaseProvider)
        .call(
          draft: ManualTransactionDraft(
            accountId: card,
            isIncome: false,
            amount: _pesos(80000),
            occurredOn: DateTime(2026, 11, 6),
            description: 'Restaurante',
          ),
          idempotencyKey: 'clave-compra',
        );
    final FinancialSnapshot s = await snapshot();
    expect(byId(s, card).debt, _pesos(80000));
    expect(s.expense, _pesos(80000));
  });

  test(
    'pagar la tarjeta mueve saldos sin contar como ingreso ni gasto',
    () async {
      final String nu = await account(
        name: 'Nu',
        kind: AccountKind.savings,
        pesos: 3000000,
      );
      final String card = await account(
        name: 'Visa',
        kind: AccountKind.creditCard,
        pesos: -500000,
      );
      expect((await transfer(from: nu, to: card, pesos: 200000)).isOk, isTrue);
      // Repetir con la misma clave no duplica.
      expect((await transfer(from: nu, to: card, pesos: 200000)).isOk, isTrue);

      FinancialSnapshot s = await snapshot();
      expect(byId(s, nu).balance, _pesos(2800000));
      expect(byId(s, card).debt, _pesos(300000));
      expect(s.income, _pesos(0));
      expect(s.expense, _pesos(0));
      expect(s.total, _pesos(2500000));

      final List<Transaction> legs =
          (await repository.transactions()).valueOrNull!;
      expect(legs, hasLength(2));
      expect(legs.every((Transaction t) => t.isTransfer), isTrue);
      expect(legs.first.transferId, legs.last.transferId);

      // Solo en «Todos».
      expect(
        filterTransactions(
          legs,
          filter: const TransactionFilter(kind: TransactionKindFilter.expense),
        ),
        isEmpty,
      );
      expect(filterTransactions(legs, filter: const TransactionFilter()), legs);

      // Sin categoría.
      expect(
        await container
            .read(annotateTransactionUseCaseProvider)
            .call(
              transaction: legs.first,
              category: TransactionCategory.debt,
              note: '',
            ),
        const Err<void>(InvalidCategoryFailure()),
      );

      // Anular una parte anula las dos.
      expect(
        (await container
                .read(reverseTransactionUseCaseProvider)
                .call(legs.first))
            .isOk,
        isTrue,
      );
      s = await snapshot();
      expect(byId(s, nu).balance, _pesos(3000000));
      expect(byId(s, card).debt, _pesos(500000));
    },
  );

  test('no se transfiere a la misma cuenta ni un valor vacío', () async {
    final String nu = await account(
      name: 'Nu',
      kind: AccountKind.savings,
      pesos: 100,
    );
    expect(
      await transfer(from: nu, to: nu, pesos: 10),
      const Err<void>(SameAccountFailure()),
    );
    final String other = await account(
      name: 'Nequi',
      kind: AccountKind.savings,
      pesos: 0,
    );
    expect(
      await transfer(from: nu, to: other, pesos: 0),
      const Err<void>(InvalidAmountFailure()),
    );
  });

  test('el cupo se cambia y solo vale en tarjetas', () async {
    final String card = await account(
      name: 'Visa',
      kind: AccountKind.creditCard,
      pesos: -100000,
    );
    expect(byId(await snapshot(), card).availableCredit, isNull);
    await container
        .read(setCreditLimitUseCaseProvider)
        .call(accountId: card, limit: _pesos(1000000));
    expect(byId(await snapshot(), card).availableCredit, _pesos(900000));
    expect(
      await container
          .read(setCreditLimitUseCaseProvider)
          .call(accountId: card, limit: _pesos(0)),
      const Err<void>(InvalidAmountFailure()),
    );

    // En una cuenta de ahorros el cupo se ignora.
    final String nu = await account(
      name: 'Nu',
      kind: AccountKind.savings,
      pesos: 0,
      limit: 500000,
    );
    expect(byId(await snapshot(), nu).creditLimit, isNull);
  });

  test('la respuesta del servidor trae deuda, disponible y transferencias', () {
    final FinancialSnapshot s = snapshotFromJson(<String, dynamic>{
      'today': '2026-11-06',
      'month_start': '2026-11-01',
      'accounts': <Object>[
        <String, dynamic>{
          'id': 'c1',
          'name': 'Visa',
          'institution': 'Banco',
          'kind': 'credit_card',
          'confirmed_cents': -50000000,
          'confirmed_at': '2026-11-01T14:00:00+00:00',
          'balance_cents': -50000000,
          'credit_limit_cents': 200000000,
        },
      ],
      'total_cents': -50000000,
      'available_cents': 0,
      'credit_debt_cents': 50000000,
      'income_cents': 0,
      'expense_cents': 0,
      'previous_income_cents': 0,
      'previous_expense_cents': 0,
      'expense_by_category': <Object>[],
    });
    expect(s.creditDebt, _pesos(500000));
    expect(s.accounts.single.availableCredit, _pesos(1500000));
    expect(
      financeFailureFromMessage('same_account'),
      const SameAccountFailure(),
    );
    final Transaction t = transactionFromJson(<String, dynamic>{
      'id': 't1',
      'account_id': 'a1',
      'source': 'manual',
      'description': 'Pago tarjeta',
      'merchant': 'pago tarjeta',
      'amount_cents': 20000000,
      'type': 'transfer',
      'direction': 'out',
      'occurred_on': '2026-11-06',
      'status': 'posted',
      'category': null,
      'classification': 'user',
      'note': '',
      'created_at': '2026-11-06T15:00:00+00:00',
      'transfer_id': 'x1',
    });
    expect(t.isTransfer, isTrue);
    expect(t.transferId, 'x1');
  });
}
