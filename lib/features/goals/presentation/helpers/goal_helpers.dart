import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/goals/domain/entities/goal.dart';
import 'package:nexo/features/goals/domain/failures/goal_failures.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/domain/failures/failure.dart';

String goalKindLabel(AppLocalizations l10n, GoalKind kind) => switch (kind) {
  GoalKind.emergency => l10n.goalKindEmergency,
  GoalKind.travel => l10n.goalKindTravel,
  GoalKind.housing => l10n.goalKindHousing,
  GoalKind.vehicle => l10n.goalKindVehicle,
  GoalKind.purchase => l10n.goalKindPurchase,
  GoalKind.custom => l10n.goalKindCustom,
};

IconData goalKindIcon(GoalKind kind) => switch (kind) {
  GoalKind.emergency => LucideIcons.shield,
  GoalKind.travel => LucideIcons.globe,
  GoalKind.housing => LucideIcons.layoutGrid,
  GoalKind.vehicle => LucideIcons.truck,
  GoalKind.purchase => LucideIcons.shoppingBag,
  GoalKind.custom => LucideIcons.flag,
};

String goalFailureMessage(AppLocalizations l10n, {required Failure failure}) =>
    switch (failure) {
      GoalNotFoundFailure() => l10n.goalErrorNotFound,
      InsufficientGoalBalanceFailure() => l10n.goalErrorInsufficient,
      InvalidGoalNameFailure() => l10n.goalErrorName,
      _ => financeFailureMessage(l10n, failure: failure),
    };
