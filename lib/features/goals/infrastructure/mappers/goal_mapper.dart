import 'package:nexo/features/goals/domain/entities/goal.dart';
import 'package:nexo/features/goals/domain/failures/goal_failures.dart';
import 'package:nexo/features/transactions/infrastructure/mappers/finance_mapper.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';

Money _cop(Object? cents) =>
    Money(minor: (cents as num?)?.toInt() ?? 0, currency: Currency.cop);

DateTime? _day(Object? value) {
  if (value == null) return null;
  final DateTime parsed = DateTime.parse(value as String);
  return DateTime(parsed.year, parsed.month, parsed.day);
}

/// Elemento de `household_goals`.
Goal goalFromJson(Map<String, dynamic> json) => Goal(
  id: json['id'] as String,
  name: json['name'] as String,
  kind: GoalKind.fromKey(json['kind'] as String?),
  target: _cop(json['target_cents']),
  saved: _cop(json['saved_cents']),
  targetDate: _day(json['target_date']),
  achievedAt: json['achieved_at'] == null
      ? null
      : DateTime.parse(json['achieved_at'] as String),
  monthsLeft: (json['months_left'] as num?)?.toInt(),
  monthlyNeeded: json['monthly_needed_cents'] == null
      ? null
      : _cop(json['monthly_needed_cents']),
  contributions: <GoalContribution>[
    for (final Object? c
        in json['contributions'] as List<Object?>? ?? const <Object?>[])
      _contribution(c! as Map<String, dynamic>),
  ],
);

GoalContribution _contribution(Map<String, dynamic> json) => GoalContribution(
  amount: _cop(json['amount_cents']),
  note: json['note'] as String? ?? '',
  date: _day(json['contributed_on'])!,
);

/// Motivos de las funciones de metas; si no, los de finanzas.
Failure? goalFailureFromMessage(String message) => switch (message) {
  'goal_not_found' => const GoalNotFoundFailure(),
  'insufficient_goal_balance' => const InsufficientGoalBalanceFailure(),
  'invalid_name' => const InvalidGoalNameFailure(),
  _ => financeFailureFromMessage(message),
};
