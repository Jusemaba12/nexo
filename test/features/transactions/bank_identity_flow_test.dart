import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/services/bank_catalog.dart';
import 'package:nexo/features/transactions/presentation/helpers/bank_identity.dart';
import 'package:nexo/features/transactions/presentation/widgets/bank_mark.dart';
import 'package:nexo/features/transactions/presentation/widgets/transaction_tile.dart';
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

BankMark _mark(WidgetTester tester) =>
    tester.widget<BankMark>(find.byType(BankMark));

void main() {
  testWidgets('el movimiento lleva la marca y el nombre de su cuenta', (
    WidgetTester tester,
  ) async {
    await pumpNexo(
      tester,
      child: TransactionTile(
        transaction: _tx(),
        account: _account(name: 'Gastos', bank: 'Nu'),
      ),
    );
    expect(_mark(tester).identity.color, bankIdentityOf(Bank.nu).color);
    // El banco también en texto: la cuenta no se reconoce solo por color.
    expect(find.text('Sin categoría · Gastos'), findsOneWidget);
  });

  testWidgets('el color sale de la cuenta, no de la descripción', (
    WidgetTester tester,
  ) async {
    await pumpNexo(
      tester,
      child: TransactionTile(
        transaction: _tx(description: 'Transferencia a Bancolombia'),
        account: _account(name: 'Gastos', bank: 'Nu'),
      ),
    );
    expect(_mark(tester).identity.color, bankIdentityOf(Bank.nu).color);
  });

  testWidgets('una entidad desconocida usa la identidad genérica', (
    WidgetTester tester,
  ) async {
    await pumpNexo(
      tester,
      child: TransactionTile(
        transaction: _tx(),
        account: _account(name: 'Gastos', bank: 'Cooperativa Unida'),
      ),
    );
    expect(_mark(tester).identity.color, NexoColors.dark.avatarBackground);
    expect(_mark(tester).identity.mark, 'CU');
  });

  testWidgets('sin cuenta conocida no inventa un banco', (
    WidgetTester tester,
  ) async {
    await pumpNexo(child: TransactionTile(transaction: _tx()), tester);
    expect(find.byType(BankMark), findsNothing);
  });
}
