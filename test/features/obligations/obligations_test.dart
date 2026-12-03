import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/obligations/application/use_cases/obligations_use_case.dart';
import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/features/obligations/domain/failures/obligation_failures.dart';
import 'package:nexo/features/obligations/domain/services/obligation_schedule.dart';
import 'package:nexo/features/obligations/domain/services/obligation_templates.dart';
import 'package:nexo/features/obligations/infrastructure/di/obligation_providers.dart';
import 'package:nexo/features/obligations/infrastructure/mappers/obligation_mapper.dart';
import 'package:nexo/features/obligations/infrastructure/repositories/in_memory_obligation_repository.dart';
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
  test('vencimientos como en SQL: el 31 no se corre tras febrero', () {
    final DateTime jan31 = DateTime(2026, 1, 31);
    expect(
      obligationDue(jan31, frequency: ObligationFrequency.monthly, n: 1),
      DateTime(2026, 2, 28),
    );
    expect(
      obligationDue(jan31, frequency: ObligationFrequency.monthly, n: 2),
      DateTime(2026, 3, 31),
    );
    expect(
      obligationDue(jan31, frequency: ObligationFrequency.biweekly, n: 2),
      DateTime(2026, 2, 28),
    );
    expect(
      obligationDue(
        DateTime(2026, 3, 15),
        frequency: ObligationFrequency.yearly,
        n: 1,
      ),
      DateTime(2027, 3, 15),
    );
    expect(
      obligationDue(jan31, frequency: ObligationFrequency.once, n: 3),
      jan31,
    );
  });

  test('las plantillas anuales sugieren su mes', () {
    expect(
      ObligationTemplate.incomeTax.suggestedDue(today: DateTime(2026, 11, 23)),
      DateTime(2027, 8),
    );
    expect(
      ObligationTemplate.rent.suggestedDue(today: DateTime(2026, 11, 23)),
      DateTime(2026, 12, 23),
    );
  });

  test('estado según el vencimiento', () {
    Obligation due(DateTime next) => Obligation(
      id: 'o1',
      name: 'Arriendo',
      amount: _pesos(1500000),
      category: TransactionCategory.housing,
      frequency: ObligationFrequency.monthly,
      firstDue: next,
      nextDue: next,
    );
    final DateTime today = DateTime(2026, 11, 23, 15);
    expect(
      due(DateTime(2026, 11, 20)).status(today: today),
      ObligationStatus.overdue,
    );
    expect(
      due(DateTime(2026, 11, 23)).status(today: today),
      ObligationStatus.dueSoon,
    );
    expect(
      due(DateTime(2026, 11, 30)).status(today: today),
      ObligationStatus.dueSoon,
    );
    expect(
      due(DateTime(2026, 12, 15)).status(today: today),
      ObligationStatus.upcoming,
    );
  });

  group('con movimientos', () {
    late DateTime now;
    late InMemoryFinanceRepository finance;
    late ProviderContainer container;
    late String account;

    setUp(() async {
      now = DateTime(2026, 11, 23, 10);
      finance = InMemoryFinanceRepository(clock: () => now);
      container = ProviderContainer.test(
        overrides: <Override>[
          financeRepositoryProvider.overrideWithValue(finance),
          obligationRepositoryProvider.overrideWithValue(
            InMemoryObligationRepository(finance: finance),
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
            balance: _pesos(5000000),
          );
      account = (await finance.snapshot()).valueOrNull!.accounts.single.id;
    });

    test('validación, sugerencia, pagar y no pagar dos veces', () async {
      final ObligationsUseCase obligations = container.read(
        obligationsUseCaseProvider,
      );
      ObligationDraft draft({
        String name = 'Arriendo',
        int pesos = 1500000,
        TransactionCategory category = TransactionCategory.housing,
        ObligationFrequency frequency = ObligationFrequency.monthly,
      }) => ObligationDraft(
        name: name,
        amount: _pesos(pesos),
        category: category,
        frequency: frequency,
        firstDue: DateTime(2026, 11, 23),
        accountId: account,
      );
      expect(
        await obligations.save(draft(name: '  ')),
        const Err<String>(InvalidObligationNameFailure()),
      );
      expect(
        await obligations.save(draft(pesos: 0)),
        const Err<String>(InvalidAmountFailure()),
      );
      expect(
        await obligations.save(draft(category: TransactionCategory.salary)),
        const Err<String>(InvalidCategoryFailure()),
      );
      await obligations.save(draft());
      await obligations.save(
        draft(name: 'SOAT', pesos: 900000, frequency: ObligationFrequency.once),
      );

      await container
          .read(createManualTransactionUseCaseProvider)
          .call(
            draft: ManualTransactionDraft(
              accountId: account,
              isIncome: false,
              amount: _pesos(1500000),
              occurredOn: DateTime(2026, 11, 21),
              description: 'Pago arriendo',
            ),
            idempotencyKey: 'clave-arriendo',
          );

      List<Obligation> list = (await obligations.obligations()).valueOrNull!;
      final Obligation rent = list.firstWhere(
        (Obligation o) => o.name == 'Arriendo',
      );
      expect(rent.suggestion?.description, 'Pago arriendo');
      final String payment = rent.suggestion!.transactionId;

      expect(
        (await obligations.pay(obligation: rent, transactionId: payment)).isOk,
        isTrue,
      );
      list = (await obligations.obligations()).valueOrNull!;
      final Obligation after = list.firstWhere(
        (Obligation o) => o.name == 'Arriendo',
      );
      expect(after.nextDue, DateTime(2026, 12, 23));
      expect(after.lastPaidOn, DateTime(2026, 11, 23));
      expect(after.suggestion, isNull);

      final Obligation soat = list.firstWhere(
        (Obligation o) => o.name == 'SOAT',
      );
      expect(
        await obligations.pay(obligation: soat, transactionId: payment),
        const Err<void>(NotPayableFailure()),
      );
      await obligations.pay(obligation: soat);
      list = (await obligations.obligations()).valueOrNull!;
      expect(list.map((Obligation o) => o.name), <String>['Arriendo']);
    });
  });

  test('la respuesta del servidor se lee bien', () {
    final Obligation o = obligationFromJson(<String, dynamic>{
      'id': 'o1',
      'name': 'Arriendo',
      'amount_cents': 150000000,
      'category': 'housing',
      'frequency': 'monthly',
      'first_due': '2026-11-23',
      'next_due': '2026-12-23',
      'account_id': null,
      'last_paid_on': '2026-11-23',
      'suggestion': <String, dynamic>{
        'transaction_id': 't1',
        'description': 'Pago arriendo',
        'amount_cents': 150000000,
        'occurred_on': '2026-12-21',
      },
    });
    expect(o.nextDue, DateTime(2026, 12, 23));
    expect(o.frequency, ObligationFrequency.monthly);
    expect(o.suggestion?.amount, _pesos(1500000));
    expect(
      obligationFailureFromMessage('not_payable'),
      const NotPayableFailure(),
    );
    expect(
      obligationFailureFromMessage('invalid_amount'),
      const InvalidAmountFailure(),
    );
  });

  testWidgets('crear un pago fijo con plantilla desde Plan', (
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

    await tester.tap(find.bySemanticsLabel('Plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pagos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Añadir pago fijo'));
    await tester.pumpAndSettle();
    // Las plantillas van en una fila que se desliza.
    await tapVisible(tester, find.text('Internet', skipOffstage: false));
    await tester.pumpAndSettle();
    await enterField(tester, label: 'Valor', text: '95000');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -800));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Pago fijo guardado'), findsOneWidget);
    expect(find.text('Internet'), findsOneWidget);
    expect(find.textContaining('Mensual'), findsOneWidget);
  });
}
