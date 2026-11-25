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
  });

  final TransactionKindFilter kind;
  final TransactionCategory? category;

  /// Texto a buscar en la descripción, el comercio y la nota.
  final String query;

  bool get isEmpty =>
      kind == TransactionKindFilter.all &&
      category == null &&
      query.trim().isEmpty;

  TransactionFilter copyWith({
    TransactionKindFilter? kind,
    TransactionCategory? Function()? category,
    String? query,
  }) => TransactionFilter(
    kind: kind ?? this.kind,
    category: category == null ? this.category : category(),
    query: query ?? this.query,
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
