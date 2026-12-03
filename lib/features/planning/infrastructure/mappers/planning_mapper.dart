import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/features/obligations/infrastructure/mappers/obligation_mapper.dart';
import 'package:nexo/features/planning/domain/entities/available_money.dart';
import 'package:nexo/features/planning/domain/entities/distribution.dart';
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
    goalsReserved: json['goals_reserved_cents'] == null
        ? null
        : _cop(json['goals_reserved_cents']),
    personalReserved: json['personal_reserved_cents'] == null
        ? null
        : _cop(json['personal_reserved_cents']),
    available: _cop(json['available_cents']),
    budgetScoped: json['budget_scoped'] as bool? ?? false,
  );
}

/// Elemento de `household_distributions`.
Distribution distributionFromJson(Map<String, dynamic> json) => Distribution(
  id: json['id'] as String,
  transactionId: json['transaction_id'] as String,
  income: _cop(json['income_cents']),
  status: switch (json['status']) {
    'approved' => DistributionStatus.approved,
    'rejected' => DistributionStatus.rejected,
    _ => DistributionStatus.proposed,
  },
  description: json['description'] as String? ?? '',
  occurredOn: _day(json['occurred_on'])!,
  decidedAt: json['decided_at'] == null
      ? null
      : DateTime.parse(json['decided_at'] as String),
  decidedByName: json['decided_by_name'] as String?,
  lines: <DistributionLine>[
    for (final Object? l in json['lines'] as List<Object?>)
      _line(l! as Map<String, dynamic>),
  ],
);

DistributionLine _line(Map<String, dynamic> json) => DistributionLine(
  id: json['id'] as String,
  kind: DistributionKind.fromKey(json['kind'] as String?),
  amount: _cop(json['amount_cents']),
  goalName: json['goal_name'] as String?,
  memberName: json['member_name'] as String?,
  basis: json['basis_cents'] == null ? null : _cop(json['basis_cents']),
  basisDate: _day(json['basis_date']),
);

/// Elemento de `household_reservations`.
Reservation reservationFromJson(Map<String, dynamic> json) => Reservation(
  id: json['id'] as String,
  amount: _cop(json['amount_cents']),
  createdAt: DateTime.parse(json['created_at'] as String),
  memberName: json['member_name'] as String?,
);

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
  'not_distributable' => const NotDistributableFailure(),
  'distribution_not_found' => const DistributionNotFoundFailure(),
  'not_pending' => const DistributionNotPendingFailure(),
  'over_income' => const OverIncomeFailure(),
  'over_available' => const OverAvailableFailure(),
  'reservation_not_found' => const ReservationNotFoundFailure(),
  _ => obligationFailureFromMessage(message),
};
