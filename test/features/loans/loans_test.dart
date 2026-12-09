import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/loans/application/use_cases/loans_use_case.dart';
import 'package:nexo/features/loans/domain/entities/loan.dart';
import 'package:nexo/features/loans/domain/entities/loan_draft.dart';
import 'package:nexo/features/loans/domain/failures/loan_failures.dart';
import 'package:nexo/features/loans/domain/services/loan_rules.dart';
import 'package:nexo/features/loans/infrastructure/di/loans_providers.dart';
import 'package:nexo/features/loans/infrastructure/mappers/loan_mapper.dart';
import 'package:nexo/features/loans/infrastructure/repositories/in_memory_loans_repository.dart';
import 'package:nexo/features/loans/presentation/widgets/loan_form_fields.dart';
import 'package:nexo/features/transactions/application/use_cases/create_account_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/create_manual_transaction_use_case.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/domain/entities/manual_transaction_draft.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/features/transactions/infrastructure/mappers/finance_mapper.dart';
import 'package:nexo/features/transactions/infrastructure/repositories/in_memory_finance_repository.dart';
import 'package:nexo/features/transactions/presentation/widgets/home_accounts.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';

import '../../helpers/app_harness.dart';

Money _pesos(int units) => Money.units(units: units, currency: Currency.cop);

Failure? _failure(Result<Object?> r) => switch (r) {
  Err<Object?>(:final Failure failure) => failure,
  _ => null,
};

void main() {
  group('reglas con el repositorio en memoria', () {
    final DateTime now = DateTime(2026, 11, 24, 10);
    final DateTime today = DateTime(2026, 11, 24);
    late InMemoryFinanceRepository finance;
    late ProviderContainer container;
    late LoansUseCase loans;
    late String bank;
    late String nu;

    Future<FinancialSnapshot> snapshot() async =>
        (await finance.snapshot()).valueOrNull!;
    Future<Money> balance(String id) async => (await snapshot()).accounts
        .firstWhere((FinancialAccount a) => a.id == id)
        .balance;
    Future<Loan> loan(String id) async =>
        (await loans.overview()).valueOrNull!.byId(id)!;

    setUp(() async {
      finance = InMemoryFinanceRepository(clock: () => now);
      container = ProviderContainer.test(
        overrides: <Override>[
          financeRepositoryProvider.overrideWithValue(finance),
          clockProvider.overrideWithValue(() => now),
        ],
      );
      loans = container.read(loansUseCaseProvider);
      final CreateAccountUseCase create = container.read(
        createAccountUseCaseProvider,
      );
      await create(
        name: 'Bancolombia',
        institution: 'Bancolombia',
        kind: AccountKind.savings,
        balance: _pesos(2000000),
      );
      await create(
        name: 'Nu',
        institution: 'Nu',
        kind: AccountKind.savings,
        balance: _pesos(1000000),
      );
      final List<FinancialAccount> accounts = (await snapshot()).accounts;
      bank = accounts[0].id;
      nu = accounts[1].id;
    });

    test('prestar baja el saldo sin contar como gasto; el abono vuelve a '
        'la cuenta de origen sin contar como ingreso', () async {
      final String id = (await loans.create(
        draft: LoanDraft(
          borrower: 'Carlos',
          amount: _pesos(500000),
          sourceAccountId: bank,
          lentOn: today,
          dueOn: today.add(const Duration(days: 30)),
        ),
        idempotencyKey: 'clave-1',
      )).valueOrNull!;
      expect(await balance(bank), _pesos(1500000));
      expect((await snapshot()).expense, _pesos(0));

      // La misma clave no lo duplica.
      await loans.create(
        draft: LoanDraft(
          borrower: 'Carlos',
          amount: _pesos(500000),
          sourceAccountId: bank,
          lentOn: today,
        ),
        idempotencyKey: 'clave-1',
      );
      expect((await loans.overview()).valueOrNull!.loans, hasLength(1));

      Loan l = await loan(id);
      // A otra cuenta no: el dinero vuelve a la de origen (ADR-025).
      expect(
        _failure(
          await loans.recordRepayment(
            draft: RepaymentDraft(
              loanId: id,
              amount: _pesos(200000),
              accountId: nu,
              receivedOn: today,
            ),
            loan: l,
            idempotencyKey: 'abono-otra',
          ),
        ),
        isA<NotSourceAccountFailure>(),
      );
      await loans.recordRepayment(
        draft: RepaymentDraft(
          loanId: id,
          amount: _pesos(200000),
          accountId: bank,
          receivedOn: today,
        ),
        loan: l,
        idempotencyKey: 'abono-1',
      );
      l = await loan(id);
      expect(await balance(nu), _pesos(1000000));
      expect(await balance(bank), _pesos(1700000));
      expect((await snapshot()).income, _pesos(0));
      expect(l.pending, _pesos(300000));
      expect(l.recovered, _pesos(200000));
      expect(l.status, LoanStatus.partial);

      // No se abona más de lo que falta, ni se cancela con abonos.
      expect(
        _failure(
          await loans.recordRepayment(
            draft: RepaymentDraft(
              loanId: id,
              amount: _pesos(300001),
              accountId: bank,
              receivedOn: today,
            ),
            loan: l,
            idempotencyKey: 'abono-demas',
          ),
        ),
        isA<OverPendingFailure>(),
      );
      expect(_failure(await loans.cancel(l)), isA<HasRepaymentsFailure>());

      // El resto: recuperado. Anular el último abono lo reabre.
      await loans.recordRepayment(
        draft: RepaymentDraft(
          loanId: id,
          amount: _pesos(300000),
          accountId: bank,
          receivedOn: today,
        ),
        loan: l,
        idempotencyKey: 'abono-2',
      );
      l = await loan(id);
      expect(l.status, LoanStatus.repaid);
      expect(l.pending, _pesos(0));
      final LoanEvent last = l.events.lastWhere(
        (LoanEvent e) => e.isReversibleRepayment,
      );
      await loans.reverseRepayment(last);
      l = await loan(id);
      expect(l.status, LoanStatus.partial);
      expect(l.pending, _pesos(300000));
      expect(await balance(bank), _pesos(1700000));
      expect(
        l.events.map((LoanEvent e) => e.kind),
        contains(LoanEventKind.repaymentReversed),
      );

      // Los movimientos del préstamo no se anulan sueltos.
      final Transaction disbursement = (await finance.transactions())
          .valueOrNull!
          .firstWhere((Transaction t) => t.id == l.disbursementTransactionId);
      expect(disbursement.isLoan, isTrue);
      expect(disbursement.canReverse, isFalse);
    });

    test('un ingreso del banco se reparte entre varios préstamos y cada '
        'parte vuelve a su cuenta de origen (ADR-025)', () async {
      Future<String> lend(String who, int pesos, String account) async =>
          (await loans.create(
            draft: LoanDraft(
              borrower: who,
              amount: _pesos(pesos),
              sourceAccountId: account,
              lentOn: today,
            ),
            idempotencyKey: 'prestamo-$who-$pesos',
          )).valueOrNull!;
      final String a = await lend('Hermano', 100000, nu);
      final String b = await lend('Hermano', 80000, nu);
      final String c = await lend('Suegros', 100000, bank);
      expect(await balance(nu), _pesos(820000));
      expect(await balance(bank), _pesos(1900000));

      // La transferencia de 280.000 llega al banco como ingreso.
      await container
          .read(createManualTransactionUseCaseProvider)
          .call(
            draft: ManualTransactionDraft(
              accountId: bank,
              isIncome: true,
              amount: _pesos(280000),
              occurredOn: today,
              description: 'Transferencia de Luis',
              category: TransactionCategory.otherIncome,
            ),
            idempotencyKey: 'ingreso-luis',
          );
      final Transaction income = (await finance.transactions()).valueOrNull!
          .firstWhere(
            (Transaction t) => t.description == 'Transferencia de Luis',
          );
      expect((await snapshot()).income, _pesos(280000));

      // No cuadra: no cambia nada.
      expect(
        _failure(
          await loans.recordRepaymentsFromIncome(
            income: income,
            shares: <({Loan loan, Money amount})>[
              (loan: await loan(a), amount: _pesos(100000)),
            ],
            idempotencyKey: 'reparto-mal',
          ),
        ),
        isA<AmountMismatchFailure>(),
      );
      expect(
        _failure(
          await loans.recordRepaymentsFromIncome(
            income: income,
            shares: <({Loan loan, Money amount})>[
              (loan: await loan(a), amount: _pesos(200000)),
              (loan: await loan(b), amount: _pesos(80000)),
            ],
            idempotencyKey: 'reparto-demas',
          ),
        ),
        isA<OverPendingFailure>(),
      );

      final List<({Loan loan, Money amount})> shares =
          <({Loan loan, Money amount})>[
            (loan: await loan(a), amount: _pesos(100000)),
            (loan: await loan(b), amount: _pesos(80000)),
            (loan: await loan(c), amount: _pesos(100000)),
          ];
      final Result<void> r = await loans.recordRepaymentsFromIncome(
        income: income,
        shares: shares,
        idempotencyKey: 'reparto-1',
      );
      expect(r.isOk, isTrue);
      // La misma clave no repite.
      await loans.recordRepaymentsFromIncome(
        income: income,
        shares: shares,
        idempotencyKey: 'reparto-1',
      );
      // Nu recupera lo de Hermano; el banco pierde el ingreso y recupera lo
      // de Suegros. Ya no es ingreso del mes ni gasto.
      expect(await balance(nu), _pesos(1000000));
      expect(await balance(bank), _pesos(2000000));
      expect((await snapshot()).income, _pesos(0));
      expect((await snapshot()).expense, _pesos(0));
      for (final String id in <String>[a, b, c]) {
        final Loan l = await loan(id);
        expect(l.status, LoanStatus.repaid);
        expect(
          l.events
              .where((LoanEvent e) => e.kind == LoanEventKind.repayment)
              .single
              .accountId,
          l.sourceAccountId,
        );
      }
      final List<Transaction> all = (await finance.transactions()).valueOrNull!;
      expect(
        all.firstWhere((Transaction t) => t.id == income.id).isReversed,
        isTrue,
      );
      expect(
        all.where((Transaction t) => t.type == TransactionType.loanRepayment),
        hasLength(3),
      );
    });

    test('cambiar la cuenta de origen mueve el desembolso, no los '
        'abonos (ADR-024)', () async {
      final String id = (await loans.create(
        draft: LoanDraft(
          borrower: 'Suegros',
          amount: _pesos(500000),
          sourceAccountId: bank,
          lentOn: today,
        ),
        idempotencyKey: 'clave-origen',
      )).valueOrNull!;
      await loans.recordRepayment(
        draft: RepaymentDraft(
          loanId: id,
          amount: _pesos(100000),
          accountId: bank,
          receivedOn: today,
        ),
        loan: await loan(id),
        idempotencyKey: 'abono-origen',
      );
      expect(await balance(bank), _pesos(1600000));

      final Result<void> r = await loans.update(
        loan: await loan(id),
        borrower: 'Suegros',
        dueOn: null,
        description: '',
        notes: '',
        sourceAccountId: nu,
      );
      expect(r.isOk, isTrue);
      final Loan l = await loan(id);
      expect(l.sourceAccountId, nu);
      expect(l.sourceAccountName, 'Nu');
      expect(l.pending, _pesos(400000));
      // El banco recupera los 500.000 y conserva el abono; Nu los presta.
      expect(await balance(bank), _pesos(2100000));
      expect(await balance(nu), _pesos(500000));
      expect((await snapshot()).expense, _pesos(0));
      final Transaction disbursement = (await finance.transactions())
          .valueOrNull!
          .firstWhere((Transaction t) => t.id == l.disbursementTransactionId);
      expect(disbursement.accountId, nu);
      expect(
        l.events
            .firstWhere((LoanEvent e) => e.kind == LoanEventKind.disbursed)
            .accountId,
        nu,
      );

      // Sin cuenta (o la misma), no cambia nada.
      await loans.update(
        loan: l,
        borrower: 'Suegros',
        dueOn: null,
        description: '',
        notes: 'Nota',
      );
      expect((await loan(id)).sourceAccountId, nu);
      expect(await balance(nu), _pesos(500000));
      expect(
        _failure(
          await loans.update(
            loan: l,
            borrower: 'Suegros',
            dueOn: null,
            description: '',
            notes: '',
            sourceAccountId: 'no-existe',
          ),
        ),
        isA<AccountNotFoundFailure>(),
      );
    });

    test('vencido, cancelar sin abonos y pasar un gasto existente', () async {
      final String old = (await loans.create(
        draft: LoanDraft(
          borrower: 'Laura',
          amount: _pesos(100000),
          sourceAccountId: bank,
          lentOn: today.subtract(const Duration(days: 20)),
          dueOn: today.subtract(const Duration(days: 1)),
        ),
        idempotencyKey: 'clave-vieja',
      )).valueOrNull!;
      final LoansOverview overview = (await loans.overview()).valueOrNull!;
      expect(overview.byId(old)!.status, LoanStatus.overdue);
      expect(overview.summary.overdueCount, 1);
      expect(loanSections(overview.loans).overdue, hasLength(1));

      final String mistake = (await loans.create(
        draft: LoanDraft(
          borrower: 'Pedro',
          amount: _pesos(50000),
          sourceAccountId: nu,
          lentOn: today,
        ),
        idempotencyKey: 'clave-error',
      )).valueOrNull!;
      expect(await balance(nu), _pesos(950000));
      await loans.cancel(await loan(mistake));
      expect(await balance(nu), _pesos(1000000));
      expect((await loan(mistake)).status, LoanStatus.cancelled);
      expect((await loan(mistake)).pending, _pesos(0));

      await container
          .read(createManualTransactionUseCaseProvider)
          .call(
            draft: ManualTransactionDraft(
              accountId: nu,
              isIncome: false,
              amount: _pesos(70000),
              occurredOn: today,
              description: 'Transferencia a Ana',
            ),
            idempotencyKey: 'gasto-ana',
          );
      expect((await snapshot()).expense, _pesos(70000));
      final Transaction expense = (await finance.transactions()).valueOrNull!
          .firstWhere(
            (Transaction t) => t.description == 'Transferencia a Ana',
          );
      final String ana = (await loans.create(
        draft: LoanDraft(
          borrower: 'Ana',
          amount: _pesos(70000),
          sourceAccountId: nu,
          lentOn: today,
          fromTransactionId: expense.id,
        ),
        idempotencyKey: 'clave-ana',
      )).valueOrNull!;
      expect((await snapshot()).expense, _pesos(0));
      expect(await balance(nu), _pesos(930000));
      expect((await loan(ana)).description, 'Transferencia a Ana');
    });

    test('valida antes de ir al servidor', () async {
      expect(
        _failure(
          await loans.create(
            draft: LoanDraft(
              borrower: '  ',
              amount: _pesos(1),
              sourceAccountId: bank,
              lentOn: today,
            ),
            idempotencyKey: 'clave-x',
          ),
        ),
        isA<InvalidBorrowerFailure>(),
      );
      expect(
        _failure(
          await loans.create(
            draft: LoanDraft(
              borrower: 'X',
              amount: _pesos(1),
              sourceAccountId: bank,
              lentOn: today,
              dueOn: today.subtract(const Duration(days: 1)),
            ),
            idempotencyKey: 'clave-y',
          ),
        ),
        isA<InvalidDueDateFailure>(),
      );
      expect(
        _failure(
          await loans.create(
            draft: LoanDraft(
              borrower: 'X',
              amount: _pesos(0),
              sourceAccountId: bank,
              lentOn: today,
            ),
            idempotencyKey: 'clave-z',
          ),
        ),
        isA<InvalidAmountFailure>(),
      );
    });
  });

  test('el servidor: tipos de movimiento y motivos de los préstamos', () {
    expect(
      transactionFromJson(<String, dynamic>{
        'id': 't',
        'account_id': 'a',
        'source': 'manual',
        'amount_cents': 100,
        'type': 'loan_repayment',
        'direction': 'in',
        'occurred_on': '2026-11-24',
        'status': 'posted',
        'classification': 'user',
        'created_at': '2026-11-24T10:00:00Z',
      }).type,
      TransactionType.loanRepayment,
    );
    expect(loanFailureFromMessage('over_pending'), isA<OverPendingFailure>());
    expect(
      loanFailureFromMessage('has_repayments'),
      isA<HasRepaymentsFailure>(),
    );
    expect(
      loanFailureFromMessage('loan_movement'),
      isA<NotReversibleFailure>(),
    );
  });

  testWidgets('registrar un préstamo desde Plan, abonar a la cuenta de '
      'origen y verlo en Inicio', (WidgetTester tester) async {
    await pumpUnlockedApp(tester);
    Future<void> addAccount(String name) async {
      await scrollTo(tester, 'Añadir cuenta');
      await tester.tap(find.text('Añadir cuenta').first);
      await tester.pumpAndSettle();
      await enterField(tester, label: 'Nombre', text: name);
      await enterField(tester, label: 'Saldo actual', text: '1000000');
      await tapVisible(
        tester,
        find.text('Guardar cuenta', skipOffstage: false),
      );
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    }

    await addAccount('Gastos');
    await addAccount('Ahorros');

    // Inicio quedó abajo (lista perezosa): se vuelve arriba.
    await tester.fling(
      find.byType(Scrollable).first,
      const Offset(0, 3000),
      3000,
    );
    await tester.pumpAndSettle();
    // Los préstamos están en Plan.
    await tester.tap(find.bySemanticsLabel('Plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Préstamos'));
    await tester.pumpAndSettle();
    expect(find.text('Sin préstamos'), findsOneWidget);
    // «Registrar préstamo» es la última fila de la lista.
    await tester.tap(find.text('Registrar préstamo'));
    await tester.pumpAndSettle();

    await enterField(tester, label: 'Persona', text: 'Carlos');
    await enterField(tester, label: 'Valor prestado', text: '500000');
    await tapVisible(
      tester,
      find
          .widgetWithText(
            FilledButton,
            'Registrar préstamo',
            skipOffstage: false,
          )
          .last,
    );
    await tester.pumpAndSettle();
    expect(find.text('Préstamo registrado'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Carlos'), findsOneWidget);
    // El estado va con la fecha debajo del nombre.
    expect(find.textContaining('Activo ·'), findsOneWidget);

    // Abono de $200.000: vuelve a «Gastos», de donde salió; no se elige
    // otra cuenta (ADR-025).
    await tester.tap(find.text('Carlos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Registrar abono'));
    await tester.pumpAndSettle();
    await enterField(tester, label: 'Valor recibido', text: '200000');
    expect(find.text('Vuelve a'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(LoanAccountField),
        matching: find.text('Gastos'),
      ),
      findsOneWidget,
    );
    await tapVisible(tester, find.byType(LoanAccountField));
    await tester.pumpAndSettle();
    expect(find.textContaining('Ahorros'), findsNothing);
    await tapVisible(tester, find.text('Guardar abono', skipOffstage: false));
    await tester.pumpAndSettle();
    expect(find.text('Abono registrado'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Parcialmente recuperado'), findsOneWidget);
    expect(find.text('Abono', skipOffstage: false), findsOneWidget);

    // El dinero en realidad salió de «Ahorros»: se corrige al editar
    // (ADR-024) y el desembolso pasa a esa cuenta.
    await tapVisible(tester, find.text('Editar', skipOffstage: false));
    await tester.pumpAndSettle();
    expect(find.text('Sale de'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(LoanAccountField),
        matching: find.text('Gastos'),
      ),
      findsOneWidget,
    );
    await tapVisible(tester, find.byType(LoanAccountField));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Ahorros').last);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Guardar cambios', skipOffstage: false));
    await tester.pumpAndSettle();
    expect(find.text('Préstamo actualizado'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    // «Editar» quedó abajo: se vuelve arriba, donde está «Atrás».
    await tester.fling(
      find.byType(Scrollable).first,
      const Offset(0, 3000),
      3000,
    );
    await tester.pumpAndSettle();

    // Inicio muestra el saldo de cada cuenta: del detalle se vuelve a Plan
    // y de ahí a Inicio.
    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Inicio'));
    await tester.pumpAndSettle();
    // Cada cuenta con su saldo: «Gastos» ya no prestó y conserva el abono
    // de 200.000; «Ahorros» prestó los 500.000.
    Finder card(String name) => find.widgetWithText(AccountTile, name);
    await tester.scrollUntilVisible(
      card('Ahorros'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: card('Gastos'),
        matching: find.text(r'$ 1.200.000', findRichText: true),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: card('Ahorros'),
        matching: find.text(r'$ 500.000', findRichText: true),
      ),
      findsOneWidget,
    );
    // Lo que falta por recuperar está en Plan → Préstamos.
    await tester.tap(find.bySemanticsLabel('Plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Préstamos'));
    await tester.pumpAndSettle();
    expect(find.text(r'$ 300.000', findRichText: true), findsWidgets);
  });

  testWidgets('repartir un ingreso entre dos préstamos desde su detalle '
      '(ADR-025)', (WidgetTester tester) async {
    final DateTime now = DateTime(2026, 12, 9, 10);
    final DateTime today = DateTime(2026, 12, 9);
    final InMemoryFinanceRepository finance = InMemoryFinanceRepository(
      clock: () => now,
    );
    final InMemoryLoansRepository loansRepo = InMemoryLoansRepository(
      finance: finance,
      clock: () => now,
    );
    for (final String name in <String>['Gastos', 'Bolsillo']) {
      await finance.createAccount(
        name: name,
        institution: '',
        kind: AccountKind.savings,
        balance: _pesos(1000000),
        category: AccountCategory.other,
        categoryLabel: '',
      );
    }
    final List<FinancialAccount> accounts =
        (await finance.snapshot()).valueOrNull!.accounts;
    final String gastos = accounts
        .firstWhere((FinancialAccount a) => a.name == 'Gastos')
        .id;
    final String bolsillo = accounts
        .firstWhere((FinancialAccount a) => a.name == 'Bolsillo')
        .id;
    for (final int pesos in <int>[100000, 80000]) {
      await loansRepo.create(
        draft: LoanDraft(
          borrower: 'Hermano',
          amount: _pesos(pesos),
          sourceAccountId: bolsillo,
          lentOn: today,
        ),
        idempotencyKey: 'prestamo-$pesos',
      );
    }
    await finance.createManual(
      draft: ManualTransactionDraft(
        accountId: gastos,
        isIncome: true,
        amount: _pesos(180000),
        occurredOn: today,
        description: 'Transferencia de Luis',
        category: TransactionCategory.otherIncome,
      ),
      idempotencyKey: 'ingreso-luis',
    );
    await pumpUnlockedApp(
      tester,
      clock: () => now,
      overrides: <Override>[
        financeRepositoryProvider.overrideWithValue(finance),
        loansRepositoryProvider.overrideWithValue(loansRepo),
      ],
    );

    await tester.tap(find.bySemanticsLabel('Movimientos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transferencia de Luis'));
    await tester.pumpAndSettle();
    await tapVisible(
      tester,
      find.text('Es la devolución de un préstamo', skipOffstage: false),
    );
    await tester.pumpAndSettle();
    expect(find.text('Devolución de préstamos'), findsOneWidget);
    expect(find.textContaining('vuelve a Bolsillo'), findsNWidgets(2));
    // Cada préstamo toma lo que falta del ingreso, hasta su pendiente.
    await tester.tap(find.text('Hermano').at(0));
    await tester.pumpAndSettle();
    expect(find.textContaining('Falta repartir'), findsOneWidget);
    await tester.tap(find.text('Hermano').at(1));
    await tester.pumpAndSettle();
    expect(find.text('Ya está repartido todo el ingreso.'), findsOneWidget);
    await tapVisible(
      tester,
      find.text('Guardar devolución', skipOffstage: false),
    );
    await tester.pumpAndSettle();
    expect(find.text('2 abonos registrados'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // El ingreso dejó de contar y el dinero volvió al bolsillo.
    final FinancialSnapshot snap = (await finance.snapshot()).valueOrNull!;
    Money balanceOf(String id) =>
        snap.accounts.firstWhere((FinancialAccount a) => a.id == id).balance;
    expect(balanceOf(bolsillo), _pesos(1000000));
    expect(balanceOf(gastos), _pesos(1000000));
    expect(snap.income, _pesos(0));
    final LoansOverview overview = (await loansRepo.overview()).valueOrNull!;
    expect(
      overview.loans.every((Loan l) => l.status == LoanStatus.repaid),
      isTrue,
    );
  });
}
