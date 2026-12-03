import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/obligations/presentation/helpers/obligation_helpers.dart';
import 'package:nexo/features/planning/domain/entities/distribution.dart';
import 'package:nexo/features/planning/domain/entities/forecast.dart';
import 'package:nexo/features/planning/domain/failures/planning_failures.dart';
import 'package:nexo/features/planning/domain/services/income_templates.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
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
  NotDistributableFailure() => l10n.distributionErrorNotDistributable,
  DistributionNotFoundFailure() ||
  DistributionNotPendingFailure() => l10n.distributionErrorNotPending,
  OverIncomeFailure() => l10n.distributionErrorOverIncome,
  OverAvailableFailure() => l10n.distributionErrorOverAvailable,
  ReservationNotFoundFailure() => l10n.reservationErrorNotFound,
  ForecastUnavailableFailure() => l10n.forecastUnavailable,
  InvalidPurchaseFailure() => l10n.simulatorErrorInvalid,
  _ => obligationFailureMessage(l10n, failure: failure),
};

IconData distributionIcon(DistributionKind kind) => switch (kind) {
  DistributionKind.obligations => LucideIcons.calendar,
  DistributionKind.variable => LucideIcons.shoppingCart,
  DistributionKind.goal => LucideIcons.flag,
  DistributionKind.personal => LucideIcons.user,
  DistributionKind.flexible => LucideIcons.target,
};

/// Nombre de la partida.
String distributionTitle(AppLocalizations l10n, DistributionLine line) =>
    switch (line.kind) {
      DistributionKind.obligations => l10n.distributionObligations,
      DistributionKind.variable => l10n.distributionVariable,
      DistributionKind.goal => line.goalName ?? l10n.distributionGoal,
      DistributionKind.personal => l10n.distributionPersonal(
        (line.memberName ?? '').isEmpty
            ? l10n.distributionMember
            : line.memberName!,
      ),
      DistributionKind.flexible => l10n.distributionFlexible,
    };

String riskMessage(AppLocalizations l10n, LiquidityRisk risk) => switch (risk) {
  LiquidityRisk.ok => l10n.riskOk,
  LiquidityRisk.tight => l10n.riskTight,
  LiquidityRisk.short => l10n.riskShort,
};

Color riskColor(NexoColors colors, {required LiquidityRisk risk}) =>
    switch (risk) {
      LiquidityRisk.ok => colors.success,
      LiquidityRisk.tight => colors.warning,
      LiquidityRisk.short => colors.error,
    };

String certaintyLabel(AppLocalizations l10n, ForecastCertainty c) =>
    switch (c) {
      ForecastCertainty.scheduled => l10n.certaintyScheduled,
      ForecastCertainty.expected => l10n.certaintyExpected,
      ForecastCertainty.estimated => l10n.certaintyEstimated,
      ForecastCertainty.purchase => l10n.certaintyPurchase,
    };
