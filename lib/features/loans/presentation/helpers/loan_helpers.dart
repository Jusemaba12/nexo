import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/loans/domain/entities/loan.dart';
import 'package:nexo/features/loans/domain/failures/loan_failures.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/domain/failures/failure.dart';

String loanStatusLabel(AppLocalizations l10n, LoanStatus status) =>
    switch (status) {
      LoanStatus.active => l10n.loanStatusActive,
      LoanStatus.partial => l10n.loanStatusPartial,
      LoanStatus.overdue => l10n.loanStatusOverdue,
      LoanStatus.repaid => l10n.loanStatusRepaid,
      LoanStatus.cancelled => l10n.loanStatusCancelled,
    };

/// Color del estado; siempre va con su texto (no solo color).
Color loanStatusColor(NexoColors colors, {required LoanStatus status}) =>
    switch (status) {
      LoanStatus.overdue => colors.error,
      LoanStatus.partial => colors.warning,
      LoanStatus.active => colors.primary,
      LoanStatus.repaid => colors.success,
      LoanStatus.cancelled => colors.textSecondary,
    };

String loanEventLabel(AppLocalizations l10n, LoanEventKind kind) =>
    switch (kind) {
      LoanEventKind.created => l10n.loanEventCreated,
      LoanEventKind.disbursed => l10n.loanEventDisbursed,
      LoanEventKind.repayment => l10n.loanEventRepayment,
      LoanEventKind.repaymentReversed => l10n.loanEventRepaymentReversed,
      LoanEventKind.updated => l10n.loanEventUpdated,
      LoanEventKind.cancelled => l10n.loanEventCancelled,
    };

IconData loanEventIcon(LoanEventKind kind) => switch (kind) {
  LoanEventKind.created => LucideIcons.users,
  LoanEventKind.disbursed => LucideIcons.arrowUpRight,
  LoanEventKind.repayment => LucideIcons.arrowDownLeft,
  LoanEventKind.repaymentReversed => LucideIcons.rotateCcw,
  LoanEventKind.updated => LucideIcons.pencil,
  LoanEventKind.cancelled => LucideIcons.ban,
};

/// Mensaje para los fallos de préstamos y, si no, los de finanzas.
String loanFailureMessage(AppLocalizations l10n, {required Failure failure}) =>
    switch (failure) {
      InvalidBorrowerFailure() => l10n.loanErrorBorrower,
      InvalidDueDateFailure() => l10n.loanErrorDueDate,
      OverPendingFailure() => l10n.loanErrorOverPending,
      LoanNotActiveFailure() => l10n.loanErrorNotActive,
      HasRepaymentsFailure() => l10n.loanErrorHasRepayments,
      LoanNotFoundFailure() => l10n.loanErrorNotFound,
      InvalidLoanTextFailure() => l10n.loanErrorText,
      NotSourceAccountFailure() => l10n.loanErrorNotSourceAccount,
      AmountMismatchFailure() => l10n.loanErrorAmountMismatch,
      _ => financeFailureMessage(l10n, failure: failure),
    };
