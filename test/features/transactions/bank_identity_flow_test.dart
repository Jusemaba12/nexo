import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/services/bank_catalog.dart';
import 'package:nexo/features/transactions/presentation/helpers/bank_identity.dart';
import 'package:nexo/features/transactions/presentation/widgets/transaction_row.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/domain/money.dart';

import '../../helpers/pump_app.dart';

FinancialAccount _account({required String name, required String bank}) =>
    FinancialAccount(
      id: name,
      name: name,
      institution: bank,
      kind: AccountKind.savings,
      balance: const Money.zero(currency: Currency.cop),
      confirmedBalance: null,
      confirmedAt: null,
    );

Transaction _tx({String description = 'Netflix Colombia'}) => Transaction(
  id: 't1',
  accountId: 'Gastos',
  source: TransactionSource.manual,
  description: description,
  merchant: '',
  amount: Money.units(units: 40000, currency: Currency.cop),
  type: TransactionType.expense,
  direction: TransactionDirection.outgoing,
  occurredOn: DateTime(2026, 11, 24),
  status: TransactionStatus.posted,
  category: null,
  classification: Classification.unclassified,
  note: '',
  createdAt: DateTime(2026, 11, 24),
);

void main() {
  testWidgets('el movimiento dice en texto la categoría y su cuenta', (
    WidgetTester tester,
  ) async {
    await pumpNexo(
      tester,
      child: TransactionRow(
        transaction: _tx(),
        account: _account(name: 'Gastos', bank: 'Nu'),
      ),
    );
    // La cuenta no se reconoce solo por color: va su nombre.
    expect(find.text('Netflix Colombia'), findsOneWidget);
    expect(find.text('Sin categoría · Gastos'), findsOneWidget);
  });

  testWidgets('sin cuenta conocida no inventa una', (
    WidgetTester tester,
  ) async {
    await pumpNexo(child: TransactionRow(transaction: _tx()), tester);
    expect(find.text('Sin categoría'), findsOneWidget);
  });

  test('el color sale de la entidad de la cuenta, no de su nombre', () {
    final BankIdentity identity = accountIdentity(
      account: _account(name: 'Transferencia a Bancolombia', bank: 'Nu'),
      colors: NexoColors.dark,
    );
    expect(identity.color, bankIdentityOf(Bank.nu).color);
  });

  test('una entidad desconocida usa la identidad genérica', () {
    final BankIdentity identity = accountIdentity(
      account: _account(name: 'Gastos', bank: 'Cooperativa Unida'),
      colors: NexoColors.dark,
    );
    expect(identity.color, NexoColors.dark.avatarBackground);
    expect(identity.mark, 'CU');
  });
}
