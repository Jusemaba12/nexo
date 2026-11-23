import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/features/obligations/domain/failures/obligation_failures.dart';
import 'package:nexo/features/obligations/domain/services/obligation_templates.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/domain/failures/failure.dart';

String frequencyLabel(AppLocalizations l10n, ObligationFrequency frequency) =>
    switch (frequency) {
      ObligationFrequency.once => l10n.frequencyOnce,
      ObligationFrequency.weekly => l10n.frequencyWeekly,
      ObligationFrequency.biweekly => l10n.frequencyBiweekly,
      ObligationFrequency.monthly => l10n.frequencyMonthly,
      ObligationFrequency.quarterly => l10n.frequencyQuarterly,
      ObligationFrequency.yearly => l10n.frequencyYearly,
    };

String templateLabel(AppLocalizations l10n, ObligationTemplate template) =>
    switch (template) {
      ObligationTemplate.rent => l10n.templateRent,
      ObligationTemplate.administration => l10n.templateAdministration,
      ObligationTemplate.utilities => l10n.templateUtilities,
      ObligationTemplate.internet => l10n.templateInternet,
      ObligationTemplate.phone => l10n.templatePhone,
      ObligationTemplate.creditCard => l10n.templateCreditCard,
      ObligationTemplate.soat => l10n.templateSoat,
      ObligationTemplate.vehicleTax => l10n.templateVehicleTax,
      ObligationTemplate.propertyTax => l10n.templatePropertyTax,
      ObligationTemplate.incomeTax => l10n.templateIncomeTax,
    };

/// «Vence hoy», «Vence en 3 días», «Venció hace 2 días» o la fecha.
String dueLabel(
  AppLocalizations l10n, {
  required Obligation obligation,
  required DateTime today,
}) {
  final int days = obligation.daysUntilDue(today: today);
  if (days < 0) return l10n.obligationOverdue(-days);
  if (days == 0) return l10n.obligationDueToday;
  if (days <= 30) return l10n.obligationDueIn(days);
  return l10n.obligationDueOn(
    DateFormat('d MMM y', l10n.localeName).format(obligation.nextDue),
  );
}

Color statusColor(NexoColors colors, {required ObligationStatus status}) =>
    switch (status) {
      ObligationStatus.overdue => colors.error,
      ObligationStatus.dueSoon => colors.warning,
      ObligationStatus.upcoming => colors.textSecondary,
    };

String obligationFailureMessage(
  AppLocalizations l10n, {
  required Failure failure,
}) => switch (failure) {
  ObligationNotFoundFailure() => l10n.obligationErrorNotFound,
  InvalidObligationNameFailure() => l10n.obligationErrorName,
  NotPayableFailure() => l10n.obligationErrorNotPayable,
  _ => financeFailureMessage(l10n, failure: failure),
};
