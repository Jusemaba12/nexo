import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/domain/services/transaction_filter.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_state.dart';
import 'package:nexo/shared/domain/money.dart';

/// Las cifras de un mes para Análisis: lo que entró, lo que salió, lo
/// gastado frente al mes anterior y por categoría.
typedef MonthAnalysis = ({
  Money income,
  Money expense,
  Money previousExpense,
  List<CategorySpend> byCategory,
});

/// El mes en curso sale del resumen (la misma cifra de Inicio); los
/// anteriores, de los movimientos con la misma regla.
MonthAnalysis monthAnalysis(FinanceState finance, {required DateTime month}) {
  final FinancialSnapshot s = finance.snapshot;
  if (month == DateTime(s.monthStart.year, s.monthStart.month)) {
    return (
      income: s.income,
      expense: s.expense,
      previousExpense: s.previousExpense,
      byCategory: s.expenseByCategory,
    );
  }
  final ({Money income, Money expense}) flows = monthFlows(
    finance.transactions,
    month: month,
  );
  return (
    income: flows.income,
    expense: flows.expense,
    previousExpense: monthFlows(
      finance.transactions,
      month: DateTime(month.year, month.month - 1),
    ).expense,
    byCategory: monthCategorySpend(finance.transactions, month: month),
  );
}
