import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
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
  GoalKind.emergency => FeatherIcons.shield,
  GoalKind.travel => FeatherIcons.globe,
  GoalKind.housing => FeatherIcons.grid,
  GoalKind.vehicle => FeatherIcons.truck,
  GoalKind.purchase => FeatherIcons.shoppingBag,
  GoalKind.custom => FeatherIcons.flag,
};

String goalFailureMessage(AppLocalizations l10n, {required Failure failure}) =>
    switch (failure) {
      GoalNotFoundFailure() => l10n.goalErrorNotFound,
      InsufficientGoalBalanceFailure() => l10n.goalErrorInsufficient,
      InvalidGoalNameFailure() => l10n.goalErrorName,
      _ => financeFailureMessage(l10n, failure: failure),
    };
