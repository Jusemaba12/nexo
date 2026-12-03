import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/features/obligations/domain/services/obligation_schedule.dart';
import 'package:nexo/features/planning/domain/entities/available_money.dart';
import 'package:nexo/features/planning/domain/entities/expected_income.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/services/budget_scope.dart';
import 'package:nexo/shared/domain/money.dart';

/// 4x1000 de un pago: cero desde una tarjeta o una cuenta exenta; sin
/// cuenta conocida se asume que aplica. Igual que `gmf_cents` en SQL.
Money gmfFor(Money amount, {FinancialAccount? account}) {
  if (account != null && (account.isCreditCard || account.gmfExempt)) {
    return Money.zero(currency: amount.currency);
  }
  return Money(
    minor: (amount.minor * 4 / 1000).round(),
    currency: amount.currency,
  );
}

/// El mismo cálculo que `available_money` en SQL, para el modo local y las
/// pruebas: cuenta los vencimientos de cada pago fijo (también los vencidos)
/// hasta el día anterior al próximo ingreso o, si no hay, 30 días.
///
/// Solo el presupuesto mensual (ADR-022, [BudgetScope]): el saldo de sus
/// cuentas y sus pagos fijos. Lo ahorrado en metas ([goalsSaved]) se cubre
/// primero con el saldo positivo de las demás cuentas; se resta lo que no
/// alcanzan a cubrir.
AvailableMoney computeAvailable({
  required DateTime today,
  required List<FinancialAccount> accounts,
  required List<Obligation> obligations,
  required List<ExpectedIncome> incomes,
  required Money goalsSaved,
}) {
  final DateTime day = DateTime(today.year, today.month, today.day);
  const Money zero = Money.zero(currency: Currency.cop);
  final BudgetScope scope = BudgetScope(accounts);
  Money balance = zero;
  Money outside = zero;
  for (final FinancialAccount a in accounts) {
    if (a.isCreditCard) continue;
    if (scope.includes(a.id)) {
      balance += a.balance;
    } else if (a.balance.isPositive) {
      outside += a.balance;
    }
  }
  final Money goals = goalsSaved - outside;
  final Money reserved = goals.isPositive ? goals : zero;

  final List<ExpectedIncome> sorted = <ExpectedIncome>[...incomes]
    ..sort((ExpectedIncome a, ExpectedIncome b) {
      final int byDate = a.nextDate.compareTo(b.nextDate);
      return byDate != 0 ? byDate : a.name.compareTo(b.name);
    });
  final ExpectedIncome? next = sorted.firstOrNull;
  final DateTime horizon = next != null && next.nextDate.isAfter(day)
      ? next.nextDate.subtract(const Duration(days: 1))
      : DateTime(
          day.year,
          day.month,
          day.day + AvailableMoney.defaultHorizonDays,
        );

  final List<CommittedItem> items = <CommittedItem>[];
  for (final Obligation o in obligations) {
    if (!scope.includes(o.accountId)) continue;
    final FinancialAccount? account = accounts
        .where((FinancialAccount a) => a.id == o.accountId)
        .firstOrNull;
    int n = 0;
    while (obligationDue(
          o.firstDue,
          frequency: o.frequency,
          n: n,
        ).isBefore(o.nextDue) &&
        n < 1000) {
      n++;
    }
    for (int k = 0; k < 60; k++) {
      final DateTime due = obligationDue(
        o.firstDue,
        frequency: o.frequency,
        n: n + k,
      );
      if (due.isAfter(horizon)) break;
      items.add(
        CommittedItem(
          obligationId: o.id,
          name: o.name,
          dueDate: due,
          amount: o.amount,
          gmf: gmfFor(o.amount, account: account),
        ),
      );
      if (o.frequency == ObligationFrequency.once) break;
    }
  }
  items.sort(
    (CommittedItem a, CommittedItem b) => a.dueDate.compareTo(b.dueDate),
  );
  final Money committed = items.fold(
    zero,
    (Money total, CommittedItem i) => total + i.total,
  );
  return AvailableMoney(
    today: day,
    horizonEnd: horizon,
    nextIncome: next == null
        ? null
        : NextIncome(name: next.name, date: next.nextDate, amount: next.amount),
    balance: balance,
    committed: committed,
    committedItems: items,
    reserved: reserved,
    goalsReserved: reserved,
    available: balance - committed - reserved,
    budgetScoped: scope.scoped,
  );
}
