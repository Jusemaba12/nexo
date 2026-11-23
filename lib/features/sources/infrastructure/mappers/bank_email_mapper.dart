import 'package:nexo/features/household/domain/failures/household_failures.dart';
import 'package:nexo/features/sources/domain/entities/email_sync_status.dart';
import 'package:nexo/features/sources/domain/entities/pending_bank_email.dart';
import 'package:nexo/features/sources/domain/failures/bank_email_failures.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

/// Respuesta de `email_sync_status`.
EmailSyncStatus syncStatusFromJson(Map<String, dynamic> json) =>
    EmailSyncStatus(
      hasKey: json['has_key'] as bool? ?? false,
      householdHasKey: json['household_has_key'] as bool? ?? false,
      pending: (json['pending'] as num?)?.toInt() ?? 0,
      keyCreatedAt: _date(json['key_created_at']),
      lastUsedAt: _date(json['last_used_at']),
      lastEmailAt: _date(json['last_email_at']),
    );

/// Fila de `pending_bank_emails`.
PendingBankEmail pendingEmailFromJson(Map<String, dynamic> json) {
  final Map<String, dynamic>? parsed = json['parsed'] as Map<String, dynamic>?;
  final Object? cents = parsed?['amount_cents'];
  return PendingBankEmail(
    id: json['id'] as String,
    receivedAt: _date(json['received_at'])!,
    sentence: json['sentence'] as String? ?? '',
    reason: json['status'] == 'no_account'
        ? PendingReason.noAccount
        : PendingReason.unreadable,
    amount: cents is num
        ? Money(minor: cents.toInt(), currency: Currency.cop)
        : null,
    incoming: parsed == null ? null : parsed['direction'] == 'in',
    description: parsed?['description'] as String?,
    digits: (parsed?['account_digits'] ?? parsed?['card_digits']) as String?,
  );
}

/// Motivos que lanzan las funciones de los correos; nulo si es otro error.
Failure? bankEmailFailureFromMessage(String message) => switch (message) {
  'email_not_found' || 'not_pending' => const BankEmailNotPendingFailure(),
  'account_not_found' => const AccountNotFoundFailure(),
  'invalid_date' => const InvalidDateFailure(),
  'not_a_member' => const NotHouseholdMemberFailure(),
  _ => null,
};
