import 'package:nexo/features/loans/domain/entities/loan.dart';
import 'package:nexo/features/loans/domain/failures/loan_failures.dart';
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

/// Respuesta de `household_loans`.
LoansOverview loansFromJson(Map<String, dynamic> json) {
  final Map<String, dynamic> summary =
      json['summary'] as Map<String, dynamic>? ?? const <String, dynamic>{};
  return LoansOverview(
    today: _day(json['today'])!,
    summary: LoansSummary(
      lent: _cop(summary['lent_cents']),
      recovered: _cop(summary['recovered_cents']),
      pending: _cop(summary['pending_cents']),
      overdue: _cop(summary['overdue_cents']),
      activeCount: (summary['active_count'] as num?)?.toInt() ?? 0,
      overdueCount: (summary['overdue_count'] as num?)?.toInt() ?? 0,
    ),
    loans: <Loan>[
      for (final Object? row
          in json['loans'] as List<Object?>? ?? const <Object?>[])
        _loan(row! as Map<String, dynamic>),
    ],
  );
}

Loan _loan(Map<String, dynamic> json) => Loan(
  id: json['id'] as String,
  borrower: json['borrower'] as String? ?? '',
  principal: _cop(json['principal_cents']),
  recovered: _cop(json['recovered_cents']),
  pending: _cop(json['pending_cents']),
  sourceAccountId: json['source_account_id'] as String? ?? '',
  sourceAccountName: json['source_account_name'] as String? ?? '',
  lentOn: _day(json['lent_on'])!,
  dueOn: _day(json['due_on']),
  description: json['description'] as String? ?? '',
  notes: json['notes'] as String? ?? '',
  status: LoanStatus.fromKey(json['status'] as String?),
  disbursementTransactionId:
      json['disbursement_transaction_id'] as String? ?? '',
  events: <LoanEvent>[
    for (final Object? e
        in json['events'] as List<Object?>? ?? const <Object?>[])
      _event(e! as Map<String, dynamic>),
  ],
);

LoanEvent _event(Map<String, dynamic> json) => LoanEvent(
  id: json['id'] as String,
  kind: LoanEventKind.fromKey(json['kind'] as String?),
  occurredOn: _day(json['occurred_on'])!,
  amount: json['amount_cents'] == null ? null : _cop(json['amount_cents']),
  accountId: json['account_id'] as String?,
  transactionId: json['transaction_id'] as String?,
  description: json['description'] as String? ?? '',
  reversed: json['reversed'] as bool? ?? false,
);

/// Motivos de las funciones de préstamos; si no, los de finanzas.
Failure? loanFailureFromMessage(String message) => switch (message) {
  'invalid_name' => const InvalidBorrowerFailure(),
  'invalid_due_date' => const InvalidDueDateFailure(),
  'over_pending' => const OverPendingFailure(),
  'loan_not_active' => const LoanNotActiveFailure(),
  'has_repayments' => const HasRepaymentsFailure(),
  'loan_not_found' => const LoanNotFoundFailure(),
  'invalid_text' => const InvalidLoanTextFailure(),
  'not_source_account' => const NotSourceAccountFailure(),
  'amount_mismatch' => const AmountMismatchFailure(),
  _ => financeFailureFromMessage(message),
};
