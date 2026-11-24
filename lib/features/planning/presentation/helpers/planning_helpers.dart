import 'package:nexo/features/obligations/presentation/helpers/obligation_helpers.dart';
import 'package:nexo/features/planning/domain/failures/planning_failures.dart';
import 'package:nexo/features/planning/domain/services/income_templates.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/domain/failures/failure.dart';

String incomeTemplateLabel(AppLocalizations l10n, IncomeTemplate template) =>
    switch (template) {
      IncomeTemplate.salary => l10n.incomeTemplateSalary,
      IncomeTemplate.biweeklySalary => l10n.incomeTemplateBiweekly,
      IncomeTemplate.juneBonus => l10n.incomeTemplateJuneBonus,
      IncomeTemplate.decemberBonus => l10n.incomeTemplateDecemberBonus,
      IncomeTemplate.severance => l10n.incomeTemplateSeverance,
    };

String planningFailureMessage(
  AppLocalizations l10n, {
  required Failure failure,
}) => switch (failure) {
  IncomeNotFoundFailure() => l10n.incomeErrorNotFound,
  NotReceivableFailure() => l10n.incomeErrorNotReceivable,
  _ => obligationFailureMessage(l10n, failure: failure),
};
