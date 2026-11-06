import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/shared/domain/money.dart';

/// Gasto del mes en una categoría.
typedef CategorySpend = ({TransactionCategory category, Money amount});

/// Resumen financiero del hogar. Lo calcula el servidor
/// (`financial_snapshot`); la app no rehace las cuentas.
class FinancialSnapshot {
  const FinancialSnapshot({
    required this.today,
    required this.monthStart,
    required this.accounts,
    required this.total,
    required this.income,
    required this.expense,
    required this.previousIncome,
    required this.previousExpense,
    required this.expenseByCategory,
  });

  /// Sin cuentas todavía.
  static FinancialSnapshot empty({required DateTime today}) =>
      FinancialSnapshot(
        today: today,
        monthStart: DateTime(today.year, today.month),
        accounts: const <FinancialAccount>[],
        total: const Money.zero(currency: Currency.cop),
        income: const Money.zero(currency: Currency.cop),
        expense: const Money.zero(currency: Currency.cop),
        previousIncome: const Money.zero(currency: Currency.cop),
        previousExpense: const Money.zero(currency: Currency.cop),
        expenseByCategory: const <CategorySpend>[],
      );

  /// Hoy en Colombia, según el servidor.
  final DateTime today;
  final DateTime monthStart;
  final List<FinancialAccount> accounts;

  /// Suma de los saldos conciliados.
  final Money total;

  /// Ingresos y gastos (menos devoluciones) del mes en curso.
  final Money income;
  final Money expense;
  final Money previousIncome;
  final Money previousExpense;

  /// Gastos del mes por categoría, de mayor a menor.
  final List<CategorySpend> expenseByCategory;

  bool get hasAccounts => accounts.isNotEmpty;

  /// Lo que entró menos lo que salió este mes.
  Money get net => income - expense;
}
