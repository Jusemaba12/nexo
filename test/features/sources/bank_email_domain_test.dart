import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/sources/application/use_cases/manage_sync_key_use_case.dart';
import 'package:nexo/features/sources/application/use_cases/review_bank_email_use_case.dart';
import 'package:nexo/features/sources/domain/entities/email_sync_status.dart';
import 'package:nexo/features/sources/domain/entities/pending_bank_email.dart';
import 'package:nexo/features/sources/domain/failures/bank_email_failures.dart';
import 'package:nexo/features/sources/domain/services/bank_alerts_script.dart';
import 'package:nexo/features/sources/infrastructure/di/bank_email_providers.dart';
import 'package:nexo/features/sources/infrastructure/mappers/bank_email_mapper.dart';
import 'package:nexo/features/sources/infrastructure/repositories/in_memory_bank_email_repository.dart';
import 'package:nexo/features/transactions/application/use_cases/convert_to_transfer_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/create_account_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/create_manual_transaction_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/set_account_digits_use_case.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/domain/entities/manual_transaction_draft.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/features/transactions/infrastructure/mappers/finance_mapper.dart';
import 'package:nexo/features/transactions/infrastructure/repositories/in_memory_finance_repository.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';

Money _pesos(int units) => Money.units(units: units, currency: Currency.cop);

PendingBankEmail _email({
  required String id,
  PendingReason reason = PendingReason.noAccount,
}) => PendingBankEmail(
  id: id,
  receivedAt: DateTime(2026, 11, 20, 10),
  sentence: 'Transferiste \$25000.00 desde tu cuenta *1234',
  reason: reason,
  amount: _pesos(25000),
  incoming: false,
  description: 'Transferencia a *3001234567',
  digits: '1234',
);

void main() {
  late DateTime now;
  late InMemoryFinanceRepository finance;
  late InMemoryBankEmailRepository emails;
  late ProviderContainer container;

  setUp(() {
    now = DateTime(2026, 11, 23, 10);
    finance = InMemoryFinanceRepository(clock: () => now);
    emails = InMemoryBankEmailRepository(
      clock: () => now,
      seed: <PendingBankEmail>[
        _email(id: 'e1'),
        _email(id: 'e2', reason: PendingReason.unreadable),
      ],
    );
    container = ProviderContainer.test(
      overrides: <Override>[
        financeRepositoryProvider.overrideWithValue(finance),
        bankEmailRepositoryProvider.overrideWithValue(emails),
        bankIngestEndpointProvider.overrideWithValue(
          'https://ejemplo.test/functions/v1/bank-ingest',
        ),
        clockProvider.overrideWithValue(() => now),
      ],
    );
  });

  Future<String> account(String name) async {
    await container
        .read(createAccountUseCaseProvider)
        .call(
          name: name,
          institution: 'Banco',
          kind: AccountKind.savings,
          balance: _pesos(1000000),
        );
    return (await finance.snapshot()).valueOrNull!.accounts.last.id;
  }

  group('dígitos de las cuentas', () {
    test('se escriben separados por comas o espacios', () {
      expect(SetAccountDigitsUseCase.parse('1234, 5678 1234'), <String>[
        '1234',
        '5678',
      ]);
      expect(SetAccountDigitsUseCase.parse(''), <String>[]);
      expect(SetAccountDigitsUseCase.parse('123'), isNull);
      expect(SetAccountDigitsUseCase.parse('12345'), isNull);
      expect(SetAccountDigitsUseCase.parse('abcd'), isNull);
    });

    test('unos dígitos solo pueden ser de una cuenta', () async {
      final String bancolombia = await account('Bancolombia');
      final String nu = await account('Nu');
      final SetAccountDigitsUseCase digits = container.read(
        setAccountDigitsUseCaseProvider,
      );
      expect(
        (await digits(accountId: bancolombia, text: '1234, 5678')).isOk,
        isTrue,
      );
      expect(
        await digits(accountId: nu, text: '5678'),
        const Err<void>(DigitsInUseFailure()),
      );
      expect(
        await digits(accountId: nu, text: '56'),
        const Err<void>(InvalidDigitsFailure()),
      );
      final FinancialSnapshot s = (await finance.snapshot()).valueOrNull!;
      expect(s.accounts.first.matchDigits, <String>['1234', '5678']);
    });
  });

  test('«fue entre nuestras cuentas» deja de contar como ingreso', () async {
    final String bancolombia = await account('Bancolombia');
    final String nu = await account('Nu');
    await container
        .read(createManualTransactionUseCaseProvider)
        .call(
          draft: ManualTransactionDraft(
            accountId: bancolombia,
            isIncome: true,
            amount: _pesos(200000),
            occurredOn: DateTime(2026, 11, 23),
            description: 'Transferencia de mí mismo',
          ),
          idempotencyKey: 'clave-ingreso-propio',
        );
    final Transaction income =
        (await finance.transactions()).valueOrNull!.single;
    final ConvertToTransferUseCase convert = container.read(
      convertToTransferUseCaseProvider,
    );
    expect(
      await convert(transaction: income, otherAccountId: bancolombia),
      const Err<void>(SameAccountFailure()),
    );
    expect(
      (await convert(transaction: income, otherAccountId: nu)).isOk,
      isTrue,
    );

    final FinancialSnapshot s = (await finance.snapshot()).valueOrNull!;
    expect(s.income, _pesos(0));
    expect(s.accounts.first.balance, _pesos(1200000));
    expect(s.accounts.last.balance, _pesos(800000));
    final List<Transaction> all = (await finance.transactions()).valueOrNull!;
    expect(all.where((Transaction t) => t.isTransfer), hasLength(2));
    expect(ConvertToTransferUseCase.canConvert(all.last), isFalse);
  });

  group('script de Gmail', () {
    test(
      'lleva la dirección, la clave y solo los remitentes del banco',
      () async {
        final Result<String> result = await container
            .read(manageSyncKeyUseCaseProvider)
            .createScript();
        final String script = result.valueOrNull!;
        expect(
          script,
          contains('"https://ejemplo.test/functions/v1/bank-ingest"'),
        );
        expect(script, contains('const NEXO_KEY = "nexo_'));
        for (final String sender in bancolombiaAlertSenders) {
          expect(script, contains('from:$sender'));
        }
        expect(script, contains('everyMinutes(5)'));
        expect(script, isNot(contains('deleteMessage')));
        expect(script, isNot(contains('sendEmail')));
        expect((await emails.status()).valueOrNull!.hasKey, isTrue);
      },
    );

    test('las comillas de la clave no rompen el script', () {
      final String script = bankAlertsScript(
        endpoint: 'https://x.test',
        key: 'a"b',
      );
      expect(script, contains(r'const NEXO_KEY = "a\"b";'));
    });
  });

  group('bandeja de revisión', () {
    test('asignar solo vale para correos entendidos', () async {
      final ReviewBankEmailUseCase review = container.read(
        reviewBankEmailUseCaseProvider,
      );
      expect(
        await review.assign(
          email: _email(id: 'e2', reason: PendingReason.unreadable),
          accountId: 'a1',
        ),
        const Err<void>(BankEmailNotPendingFailure()),
      );
      expect(
        (await review.assign(
          email: _email(id: 'e1'),
          accountId: 'a1',
        )).isOk,
        isTrue,
      );
      expect(emails.assigned, <String, String>{'e1': 'a1'});
      expect(
        (await review.ignore(
          _email(id: 'e2', reason: PendingReason.unreadable),
        )).isOk,
        isTrue,
      );
      expect((await emails.pending()).valueOrNull, isEmpty);
    });
  });

  test('asigna solos los correos cuyos dígitos ya tienen cuenta', () async {
    final String bancolombia = await account('Bancolombia');
    await account('Nu');
    await container
        .read(setAccountDigitsUseCaseProvider)
        .call(accountId: bancolombia, text: '1234');
    final List<FinancialAccount> accounts =
        (await finance.snapshot()).valueOrNull!.accounts;
    expect(
      ReviewBankEmailUseCase.accountFor(
        _email(id: 'e1'),
        accounts: accounts,
      )?.id,
      bancolombia,
    );
    expect(
      ReviewBankEmailUseCase.accountFor(
        _email(id: 'e2', reason: PendingReason.unreadable),
        accounts: accounts,
      ),
      isNull,
    );
    final int assigned = await container
        .read(reviewBankEmailUseCaseProvider)
        .assignKnown(
          pending: (await emails.pending()).valueOrNull!,
          accounts: accounts,
        );
    expect(assigned, 1);
    expect(emails.assigned, <String, String>{'e1': bancolombia});
    expect((await emails.pending()).valueOrNull, hasLength(1));
  });

  test('avisa si hace una semana que no llegan correos', () {
    final EmailSyncStatus status = EmailSyncStatus(
      hasKey: true,
      householdHasKey: true,
      pending: 0,
      lastEmailAt: DateTime(2026, 11, 15, 9),
    );
    expect(status.isStale(now: DateTime(2026, 11, 21, 9)), isFalse);
    expect(status.isStale(now: DateTime(2026, 11, 22, 10)), isTrue);
    expect(EmailSyncStatus.none.isStale(now: now), isFalse);
  });

  test('las respuestas del servidor se leen bien', () {
    final EmailSyncStatus status = syncStatusFromJson(<String, dynamic>{
      'has_key': true,
      'household_has_key': true,
      'key_created_at': '2026-11-20T15:00:00+00:00',
      'last_used_at': null,
      'last_email_at': '2026-11-22T18:21:13+00:00',
      'pending': 2,
    });
    expect(status.pending, 2);
    expect(status.lastEmailAt, DateTime.utc(2026, 11, 22, 18, 21, 13));

    final PendingBankEmail email = pendingEmailFromJson(<String, dynamic>{
      'id': 'e1',
      'received_at': '2026-11-22T18:21:13+00:00',
      'sentence': 'Compraste',
      'status': 'no_account',
      'parsed': <String, dynamic>{
        'amount_cents': 4590000,
        'direction': 'out',
        'description': 'TIENDAS ARA',
        'account_digits': null,
        'card_digits': '5678',
      },
    });
    expect(email.canAssign, isTrue);
    expect(email.amount, _pesos(45900));
    expect(email.incoming, isFalse);
    expect(email.digits, '5678');

    final PendingBankEmail unread = pendingEmailFromJson(<String, dynamic>{
      'id': 'e2',
      'received_at': '2026-11-22T18:21:13+00:00',
      'sentence': '',
      'status': 'unparsed',
      'parsed': null,
    });
    expect(unread.reason, PendingReason.unreadable);
    expect(unread.amount, isNull);
    expect(
      bankEmailFailureFromMessage('not_pending'),
      const BankEmailNotPendingFailure(),
    );

    final FinancialSnapshot s = snapshotFromJson(<String, dynamic>{
      'today': '2026-11-23',
      'month_start': '2026-11-01',
      'accounts': <Object>[
        <String, dynamic>{
          'id': 'a1',
          'name': 'Bancolombia',
          'institution': 'Bancolombia',
          'kind': 'savings',
          'match_digits': <String>['1234', '5678'],
          'confirmed_cents': 0,
          'confirmed_at': '2026-11-01T14:00:00+00:00',
          'balance_cents': 0,
        },
      ],
      'total_cents': 0,
      'income_cents': 0,
      'expense_cents': 0,
      'previous_income_cents': 0,
      'previous_expense_cents': 0,
      'expense_by_category': <Object>[],
    });
    expect(s.accounts.single.matchDigits, <String>['1234', '5678']);
    expect(
      financeFailureFromMessage('digits_in_use'),
      const DigitsInUseFailure(),
    );
  });
}
