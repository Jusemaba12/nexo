import 'package:nexo/features/sources/domain/failures/bank_email_failures.dart';
import 'package:nexo/features/sources/domain/failures/statement_failures.dart';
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

/// Mensaje para los fallos al importar un extracto.
String statementFailureMessage(
  AppLocalizations l10n, {
  required Failure failure,
}) => switch (failure) {
  UnsupportedStatementFailure() => l10n.statementErrorUnsupported,
  UnreadableStatementFailure() => l10n.statementErrorUnreadable,
  StatementTooLargeFailure() => l10n.statementErrorTooLarge,
  StatementNotBalancedFailure() => l10n.statementNotBalanced,
  InvalidStatementFailure() => l10n.statementErrorInvalid,
  StatementUnavailableFailure() => l10n.statementUnavailable,
  _ => bankEmailFailureMessage(l10n, failure: failure),
};
