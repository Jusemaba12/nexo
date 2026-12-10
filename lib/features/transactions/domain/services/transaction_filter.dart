import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/shared/domain/money.dart';

/// Qué movimientos mostrar en Actividad.
enum TransactionKindFilter { all, income, expense }

class TransactionFilter {
  const TransactionFilter({
    this.kind = TransactionKindFilter.all,
    this.category,
    this.query = '',
    this.accountId,
    this.month,
  });

  final TransactionKindFilter kind;
  final TransactionCategory? category;

  /// Texto a buscar en la descripción, el comercio y la nota.
  final String query;

  /// Solo los de esta cuenta; nulo, todas.
  final String? accountId;

  /// Primer día del mes a mostrar; nulo, todos los meses.
  final DateTime? month;

  bool get isEmpty =>
      kind == TransactionKindFilter.all &&
      category == null &&
      accountId == null &&
      query.trim().isEmpty;

  TransactionFilter copyWith({
    TransactionKindFilter? kind,
    TransactionCategory? Function()? category,
    String? query,
    String? Function()? accountId,
    DateTime? month,
  }) => TransactionFilter(
    kind: kind ?? this.kind,
    category: category == null ? this.category : category(),
    query: query ?? this.query,
    accountId: accountId == null ? this.accountId : accountId(),
    month: month ?? this.month,
  );
}

String _fold(String text) => text
    .toLowerCase()
    .replaceAll(RegExp('[áà]'), 'a')
    .replaceAll(RegExp('[éè]'), 'e')
    .replaceAll(RegExp('[íì]'), 'i')
    .replaceAll(RegExp('[óò]'), 'o')
    .replaceAll(RegExp('[úùü]'), 'u')
    .replaceAll('ñ', 'n');

/// Los movimientos de [all] que cumplen [filter], en el mismo orden. La
/// búsqueda no distingue mayúsculas ni tildes.
List<Transaction> filterTransactions(
  List<Transaction> all, {
  required TransactionFilter filter,
}) {
  final String query = _fold(filter.query.trim());
  return <Transaction>[
    for (final Transaction t in all)
      if (_matchesKind(t, kind: filter.kind) &&
          (filter.category == null || t.category == filter.category) &&
          (filter.accountId == null || t.accountId == filter.accountId) &&
          (filter.month == null || inMonth(t, month: filter.month!)) &&
          (query.isEmpty ||
              _fold('${t.description} ${t.merchant} ${t.note}')
                  .contains(query)))
        t,
  ];
}

/// Las transferencias solo salen en «Todos»: no son ingreso ni gasto.
bool _matchesKind(Transaction t, {required TransactionKindFilter kind}) =>
    switch (kind) {
      TransactionKindFilter.all => true,
      TransactionKindFilter.income =>
        !t.isTransfer && t.direction == TransactionDirection.incoming,
      TransactionKindFilter.expense =>
        !t.isTransfer && t.direction == TransactionDirection.outgoing,
    };

/// Agrupa por día ([Transaction.occurredOn]) manteniendo el orden.
List<({DateTime day, List<Transaction> items})> groupByDay(
  List<Transaction> transactions,
) {
  final List<({DateTime day, List<Transaction> items})> groups =
      <({DateTime day, List<Transaction> items})>[];
  for (final Transaction t in transactions) {
    final DateTime day = DateTime(
      t.occurredOn.year,
      t.occurredOn.month,
      t.occurredOn.day,
    );
    if (groups.isNotEmpty && groups.last.day == day) {
      groups.last.items.add(t);
    } else {
      groups.add((day: day, items: <Transaction>[t]));
    }
  }
  return groups;
}

/// Lo que entró menos lo que salió en [items] (los de un día). Las
/// transferencias, los préstamos y los anulados no cuentan: no son ingreso
/// ni gasto.
Money dayNet(List<Transaction> items) {
  Money total = Money(minor: 0, currency: Currency.cop);
  for (final Transaction t in items) {
    if (!t.isTransfer && !t.isLoan && !t.isReversed) {
      total = total + t.signedAmount;
    }
  }
  return total;
}

/// Si [t] ocurrió en el mes que empieza en [month].
bool inMonth(Transaction t, {required DateTime month}) =>
    t.occurredOn.year == month.year && t.occurredOn.month == month.month;

/// Los meses con movimientos en [all], del más reciente al más antiguo,
/// siempre con el de [today] aunque no tenga ninguno.
List<DateTime> activeMonths(List<Transaction> all, {required DateTime today}) {
  final Set<DateTime> months = <DateTime>{
    DateTime(today.year, today.month),
    for (final Transaction t in all)
      DateTime(t.occurredOn.year, t.occurredOn.month),
  };
  return months.toList()..sort((DateTime a, DateTime b) => b.compareTo(a));
}

/// Lo que entró y salió en el mes que empieza en [month], con la misma
/// regla del resumen del mes: solo lo confirmado; entran los ingresos y
/// salen los gastos menos las devoluciones. Transferencias, préstamos y
/// ajustes no cuentan.
({Money income, Money expense}) monthFlows(
  List<Transaction> all, {
  required DateTime month,
}) {
  Money income = Money(minor: 0, currency: Currency.cop);
  Money expense = Money(minor: 0, currency: Currency.cop);
  for (final Transaction t in all) {
    if (t.status != TransactionStatus.posted || !inMonth(t, month: month)) {
      continue;
    }
    switch (t.type) {
      case TransactionType.income:
        income = income + t.amount;
      case TransactionType.expense:
        expense = expense + t.amount;
      case TransactionType.refund:
        expense = expense - t.amount;
      case TransactionType.transfer ||
          TransactionType.adjustment ||
          TransactionType.loanDisbursement ||
          TransactionType.loanRepayment:
        break;
    }
  }
  return (income: income, expense: expense);
}

/// Lo gastado por categoría en el mes que empieza en [month], de mayor a
/// menor, con la misma regla del resumen del mes: solo gastos confirmados;
/// sin categoría cuenta como «Otros gastos».
List<CategorySpend> monthCategorySpend(
  List<Transaction> all, {
  required DateTime month,
}) {
  final Map<TransactionCategory, Money> byCategory =
      <TransactionCategory, Money>{};
  for (final Transaction t in all) {
    if (t.status != TransactionStatus.posted ||
        t.type != TransactionType.expense ||
        !inMonth(t, month: month)) {
      continue;
    }
    final TransactionCategory category =
        t.category ?? TransactionCategory.otherExpense;
    byCategory[category] =
        (byCategory[category] ?? Money(minor: 0, currency: Currency.cop)) +
        t.amount;
  }
  return <CategorySpend>[
    for (final MapEntry<TransactionCategory, Money> e in byCategory.entries)
      (category: e.key, amount: e.value),
  ]..sort((CategorySpend a, CategorySpend b) => b.amount.compareTo(a.amount));
}

/// Lo gastado desde cada cuenta en el mes que empieza en [month], de mayor
/// a menor (ADR-022). La misma regla que [monthFlows]: gastos menos
/// devoluciones confirmados; transferencias, préstamos y ajustes no
/// cuentan. Cada movimiento suma solo en su cuenta, así que el total es el
/// gasto del mes sin contar nada dos veces. Las cuentas en cero no salen.
List<({String accountId, Money amount})> monthAccountSpend(
  List<Transaction> all, {
  required DateTime month,
}) {
  final Map<String, Money> byAccount = <String, Money>{};
  for (final Transaction t in all) {
    if (t.status != TransactionStatus.posted || !inMonth(t, month: month)) {
      continue;
    }
    final Money? signed = switch (t.type) {
      TransactionType.expense => t.amount,
      TransactionType.refund => -t.amount,
      _ => null,
    };
    if (signed == null) continue;
    byAccount[t.accountId] =
        (byAccount[t.accountId] ?? Money(minor: 0, currency: Currency.cop)) +
        signed;
  }
  return <({String accountId, Money amount})>[
    for (final MapEntry<String, Money> e in byAccount.entries)
      if (e.value.isPositive) (accountId: e.key, amount: e.value),
  ]..sort(
    (
      ({String accountId, Money amount}) a,
      ({String accountId, Money amount}) b,
    ) => b.amount.compareTo(a.amount),
  );
}

/// Un movimiento de la lista: un movimiento dividido se ve como uno solo
/// (ADR-026), con su primera parte, el total y cuántas cuentas pusieron.
typedef TransactionEntry = ({
  Transaction transaction,
  Money total,
  int accounts,
});

/// Junta las partes de cada movimiento dividido en una sola entrada, en el
/// lugar de la primera; el resto queda igual.
List<TransactionEntry> collapseSplits(List<Transaction> items) {
  final Map<String, int> at = <String, int>{};
  final List<TransactionEntry> entries = <TransactionEntry>[];
  for (final Transaction t in items) {
    final String? splitId = t.splitId;
    final int? index = splitId == null || t.isReversed ? null : at[splitId];
    if (index == null) {
      if (splitId != null && !t.isReversed) at[splitId] = entries.length;
      entries.add((transaction: t, total: t.amount, accounts: 1));
      continue;
    }
    final TransactionEntry e = entries[index];
    entries[index] = (
      transaction: e.transaction,
      total: e.total + t.amount,
      accounts: e.accounts + 1,
    );
  }
  return entries;
}

/// Cada movimiento por separado (al filtrar por una cuenta se ve lo que
/// puso esa cuenta).
List<TransactionEntry> singleEntries(List<Transaction> items) =>
    <TransactionEntry>[
      for (final Transaction t in items)
        (transaction: t, total: t.amount, accounts: 1),
    ];
