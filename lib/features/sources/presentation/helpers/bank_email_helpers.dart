import 'package:nexo/features/sources/domain/failures/bank_email_failures.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/domain/failures/failure.dart';

/// Mensaje para los fallos de los correos del banco y, si no, los de
/// finanzas y los comunes.
String bankEmailFailureMessage(
  AppLocalizations l10n, {
  required Failure failure,
}) => switch (failure) {
  BankEmailNotPendingFailure() => l10n.bankEmailErrorNotPending,
  _ => financeFailureMessage(l10n, failure: failure),
};
