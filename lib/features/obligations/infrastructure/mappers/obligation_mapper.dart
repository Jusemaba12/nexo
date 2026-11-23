import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/features/obligations/domain/failures/obligation_failures.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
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

/// Elemento de `household_obligations`.
Obligation obligationFromJson(Map<String, dynamic> json) {
  final Map<String, dynamic>? s = json['suggestion'] as Map<String, dynamic>?;
  return Obligation(
    id: json['id'] as String,
    name: json['name'] as String,
    amount: _cop(json['amount_cents']),
    category:
        TransactionCategory.fromKey(json['category'] as String?) ??
        TransactionCategory.otherExpense,
    frequency: ObligationFrequency.fromKey(json['frequency'] as String?),
    firstDue: _day(json['first_due'])!,
    nextDue: _day(json['next_due'])!,
    accountId: json['account_id'] as String?,
    lastPaidOn: _day(json['last_paid_on']),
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

/// Motivos de las funciones de obligaciones; si no, los de finanzas.
Failure? obligationFailureFromMessage(String message) => switch (message) {
  'obligation_not_found' => const ObligationNotFoundFailure(),
  'invalid_name' => const InvalidObligationNameFailure(),
  'not_payable' => const NotPayableFailure(),
  _ => financeFailureFromMessage(message),
};
