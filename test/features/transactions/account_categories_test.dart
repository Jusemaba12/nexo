import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/transactions/application/use_cases/create_account_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/create_manual_transaction_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/read_finance_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/update_account_use_case.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/manual_transaction_draft.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/features/transactions/domain/services/account_order.dart';
import 'package:nexo/features/transactions/domain/services/bank_catalog.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/features/transactions/infrastructure/mappers/finance_mapper.dart';
import 'package:nexo/features/transactions/infrastructure/repositories/in_memory_finance_repository.dart';
import 'package:nexo/features/transactions/presentation/helpers/bank_identity.dart';
import 'package:nexo/features/transactions/presentation/widgets/account_card.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';

import '../../helpers/app_harness.dart';

Money _pesos(int units) => Money.units(units: units, currency: Currency.cop);

FinancialAccount _account(String name, AccountCategory category) =>
    FinancialAccount(
      id: name,
      name: name,
      institution: '',
      kind: AccountKind.savings,
      balance: _pesos(0),
      confirmedBalance: null,
      confirmedAt: null,
      category: category,
    );

double _contrast(Color a, Color b) {
  final double la = a.computeLuminance();
  final double lb = b.computeLuminance();
  final double light = la > lb ? la : lb;
  final double dark = la > lb ? lb : la;
  return (light + 0.05) / (dark + 0.05);
}

/// Nombres de las tarjetas de cuenta de Inicio, de arriba abajo.
List<String> _homeOrder(WidgetTester tester) => <String>[
  for (final Element e
      in find.byType(AccountCard, skipOffstage: false).evaluate())
    (e.widget as AccountCard).account.name,
];

void main() {
  group('orden de las cuentas', () {
    test('presupuesto mensual, ahorros y lo demás, estable dentro de cada '
        'grupo', () {
      final List<FinancialAccount> sorted = sortAccounts(<FinancialAccount>[
        _account('Viajes', AccountCategory.other),
        _account('Colchón', AccountCategory.savings),
        _account('Gastos', AccountCategory.monthlyBudget),
        _account('Efectivo', AccountCategory.other),
        _account('CDT', AccountCategory.savings),
        _account('Mercado', AccountCategory.monthlyBudget),
      ]);
      expect(sorted.map((FinancialAccount a) => a.name), <String>[
        'Gastos',
        'Mercado',
        'Colchón',
        'CDT',
        'Viajes',
        'Efectivo',
      ]);
    });

    test('una categoría desconocida del servidor se lee como «otra»', () {
      expect(AccountCategory.fromKey('loans'), AccountCategory.other);
      expect(AccountCategory.fromKey(null), AccountCategory.other);
      expect(
        AccountCategory.fromKey('monthly_budget'),
        AccountCategory.monthlyBudget,
      );
    });

    test('el servidor responde invalid_account_category', () {
      expect(
        financeFailureFromMessage('invalid_account_category'),
        isA<InvalidAccountCategoryFailure>(),
      );
    });
  });

  group('bancos', () {
    test('reconoce la entidad escrita de varias formas', () {
      expect(bankFromInstitution('Bancolombia'), Bank.bancolombia);
      expect(bankFromInstitution('  BANCOLOMBIA S.A. '), Bank.bancolombia);
      expect(bankFromInstitution('Nu Colombia'), Bank.nu);
      expect(bankFromInstitution('nu'), Bank.nu);
      expect(bankFromInstitution('Banco de Bogotá'), Bank.bogota);
      expect(bankFromInstitution('Itaú'), Bank.itau);
      expect(bankFromInstitution('Scotiabank'), Bank.colpatria);
    });

    test('compara palabras completas y deja pasar las desconocidas', () {
      expect(bankFromInstitution('Banco Popular'), isNull);
      expect(bankFromInstitution('Cooperativa Unidos'), isNull);
      expect(bankFromInstitution(''), isNull);
    });

    test('el texto sobre cada color de banco tiene contraste AA', () {
      for (final Bank bank in Bank.values) {
        final BankIdentity identity = bankIdentityOf(bank);
        expect(
          _contrast(identity.color, identity.onColor),
          greaterThanOrEqualTo(4.5),
          reason: bank.displayName,
        );
        expect(identity.mark, isNotEmpty, reason: bank.displayName);
      }
    });
  });

  group('crear y editar con categoría', () {
    late InMemoryFinanceRepository repository;
    late ProviderContainer container;
    final DateTime now = DateTime(2026, 11, 24, 10);

    setUp(() {
      repository = InMemoryFinanceRepository(clock: () => now);
      container = ProviderContainer.test(
        overrides: <Override>[
          financeRepositoryProvider.overrideWithValue(repository),
          clockProvider.overrideWithValue(() => now),
        ],
      );
    });

    Future<List<FinancialAccount>> accounts() async =>
        (await container.read(readFinanceUseCaseProvider).snapshot())
            .valueOrNull!
            .accounts;

    test('la lectura las ordena y editar la categoría las mueve sin tocar '
        'saldo ni movimientos', () async {
      final CreateAccountUseCase create = container.read(
        createAccountUseCaseProvider,
      );
      await create(
        name: 'Viajes',
        institution: '',
        kind: AccountKind.savings,
        balance: _pesos(100000),
        categoryLabel: '  Viajes  ',
      );
      await create(
        name: 'Ahorro',
        institution: 'Nu',
        kind: AccountKind.savings,
        balance: _pesos(500000),
        category: AccountCategory.savings,
        categoryLabel: 'ignorado',
      );
      await create(
        name: 'Gastos',
        institution: 'Bancolombia',
        kind: AccountKind.savings,
        balance: _pesos(2000000),
        category: AccountCategory.monthlyBudget,
      );
      List<FinancialAccount> list = await accounts();
      expect(list.map((FinancialAccount a) => a.name), <String>[
        'Gastos',
        'Ahorro',
        'Viajes',
      ]);
      expect(list.last.categoryLabel, 'Viajes');
      expect(list[1].categoryLabel, isEmpty);

      final String gastos = list.first.id;
      await container
          .read(createManualTransactionUseCaseProvider)
          .call(
            draft: ManualTransactionDraft(
              accountId: gastos,
              isIncome: false,
              amount: _pesos(50000),
              occurredOn: now,
              description: 'Mercado',
            ),
            idempotencyKey: 'clave-mercado',
          );
      final Money before = (await accounts()).first.balance;
      final int movements =
          (await repository.transactions()).valueOrNull!.length;

      final Result<void> result = await container
          .read(updateAccountUseCaseProvider)
          .call(
            accountId: gastos,
            name: ' Gastos de la casa ',
            institution: 'Bancolombia',
            category: AccountCategory.other,
            categoryLabel: 'Casa',
          );
      expect(result.isOk, isTrue);
      list = await accounts();
      expect(list.map((FinancialAccount a) => a.name), <String>[
        'Ahorro',
        'Viajes',
        'Gastos de la casa',
      ]);
      expect(list.length, 3);
      expect(list.last.balance, before);
      expect(list.last.categoryLabel, 'Casa');
      expect((await repository.transactions()).valueOrNull!.length, movements);
    });

    test('rechaza nombres vacíos y nombres de categoría largos', () async {
      final Result<void> longLabel = await container
          .read(createAccountUseCaseProvider)
          .call(
            name: 'X',
            institution: '',
            kind: AccountKind.savings,
            balance: _pesos(0),
            categoryLabel: 'a' * 31,
          );
      expect(
        longLabel,
        isA<Err<void>>().having(
          (Err<void> e) => e.failure,
          'failure',
          isA<InvalidAccountCategoryFailure>(),
        ),
      );
      final Result<void> empty = await container
          .read(updateAccountUseCaseProvider)
          .call(
            accountId: 'x',
            name: '  ',
            institution: '',
            category: AccountCategory.savings,
            categoryLabel: '',
          );
      expect(
        empty,
        isA<Err<void>>().having(
          (Err<void> e) => e.failure,
          'failure',
          isA<InvalidAccountNameFailure>(),
        ),
      );
    });
  });

  testWidgets('Inicio muestra una tarjeta por cuenta en el orden de su '
      'categoría y editarla la mueve', (WidgetTester tester) async {
    await pumpUnlockedApp(tester);

    Future<void> addAccount({
      required String name,
      required String bank,
      required String category,
    }) async {
      await scrollTo(tester, 'Añadir cuenta');
      await tester.tap(find.text('Añadir cuenta').first);
      await tester.pumpAndSettle();
      await enterField(tester, label: 'Nombre', text: name);
      await tapVisible(tester, find.text(bank, skipOffstage: false));
      await tester.pumpAndSettle();
      await tapVisible(
        tester,
        find.descendant(
          of: find.byType(ChoiceChip, skipOffstage: false),
          matching: find.text(category, skipOffstage: false),
        ),
      );
      await tester.pumpAndSettle();
      await enterField(tester, label: 'Saldo actual', text: '100000');
      await tapVisible(
        tester,
        find.text('Guardar cuenta', skipOffstage: false),
      );
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    }

    await addAccount(name: 'Colchón', bank: 'Nu', category: 'Ahorros');
    await addAccount(name: 'Viajes', bank: 'Nequi', category: 'Otras');
    await addAccount(
      name: 'Gastos',
      bank: 'Bancolombia',
      category: 'Presupuesto mensual',
    );
    expect(_homeOrder(tester), <String>['Gastos', 'Colchón', 'Viajes']);
    expect(
      find.descendant(
        of: find.widgetWithText(AccountCard, 'Gastos', skipOffstage: false),
        matching: find.text(
          'Bancolombia · Cuenta de ahorros',
          skipOffstage: false,
        ),
      ),
      findsOneWidget,
    );

    // Editar: «Viajes» pasa a presupuesto mensual. Dentro del grupo manda
    // la fecha de creación, y «Viajes» se creó antes que «Gastos».
    await tapVisible(
      tester,
      find.widgetWithText(AccountCard, 'Viajes', skipOffstage: false),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar cuenta'));
    await tester.pumpAndSettle();
    expect(find.text('Saldo actual'), findsNothing);
    // Inicio sigue debajo con sus etiquetas: se busca en el selector.
    await tapVisible(
      tester,
      find.descendant(
        of: find.byType(ChoiceChip, skipOffstage: false),
        matching: find.text('Presupuesto mensual', skipOffstage: false),
      ),
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Guardar cambios', skipOffstage: false));
    await tester.pumpAndSettle();
    expect(find.text('Cuenta actualizada'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(_homeOrder(tester), <String>['Viajes', 'Gastos', 'Colchón']);
  });
}
