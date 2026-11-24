import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/features/obligations/infrastructure/mappers/obligation_mapper.dart';
import 'package:nexo/features/planning/domain/entities/available_money.dart';
import 'package:nexo/features/planning/domain/entities/expected_income.dart';
import 'package:nexo/features/planning/domain/failures/planning_failures.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';

Money _cop(Object? cents) =>
    Money(minor: (cents as num?)?.toInt() ?? 0, currency: Currency.cop);

DateTime? _day(Object? value) {
  if (value == null) return null;
  final DateTime parsed = DateTime.parse(value as String);
  return DateTime(parsed.year, parsed.month, parsed.day);
}

/// Respuesta de `available_money`.
AvailableMoney availableFromJson(Map<String, dynamic> json) {
  final Map<String, dynamic>? next =
      json['next_income'] as Map<String, dynamic>?;
  return AvailableMoney(
    today: _day(json['today'])!,
    horizonEnd: _day(json['horizon_end'])!,
    nextIncome: next == null
        ? null
        : NextIncome(
            name: next['name'] as String,
            date: _day(next['date'])!,
            amount: _cop(next['amount_cents']),
          ),
    balance: _cop(json['balance_cents']),
    committed: _cop(json['committed_cents']),
    committedItems: <CommittedItem>[
      for (final Object? i in json['committed_items'] as List<Object?>)
        _item(i! as Map<String, dynamic>),
    ],
    reserved: _cop(json['reserved_cents']),
    available: _cop(json['available_cents']),
  );
}

CommittedItem _item(Map<String, dynamic> json) => CommittedItem(
  obligationId: json['obligation_id'] as String,
  name: json['name'] as String,
  dueDate: _day(json['due_date'])!,
  amount: _cop(json['amount_cents']),
  gmf: _cop(json['gmf_cents']),
);

/// Elemento de `household_expected_incomes`.
ExpectedIncome incomeFromJson(Map<String, dynamic> json) {
  final Map<String, dynamic>? s = json['suggestion'] as Map<String, dynamic>?;
  return ExpectedIncome(
    id: json['id'] as String,
    name: json['name'] as String,
    amount: _cop(json['amount_cents']),
    frequency: ObligationFrequency.fromKey(json['frequency'] as String?),
    firstDate: _day(json['first_date'])!,
    nextDate: _day(json['next_date'])!,
    accountId: json['account_id'] as String?,
    lastReceivedOn: _day(json['last_received_on']),
    suggestion: s == null
        ? null
        : ObligationSuggestion(
            transactionId: s['transaction_id'] as String,
            description: s['description'] as String? ?? '',
            amount: _cop(s['amount_cents']),
            occurredOn: _day(s['occurred_on'])!,
          ),
  );
}

Failure? planningFailureFromMessage(String message) => switch (message) {
  'income_not_found' => const IncomeNotFoundFailure(),
  'not_receivable' => const NotReceivableFailure(),
  _ => obligationFailureFromMessage(message),
};
