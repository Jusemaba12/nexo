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
  GoalKind.emergency => Icons.health_and_safety_outlined,
  GoalKind.travel => Icons.flight_takeoff_rounded,
  GoalKind.housing => Icons.home_outlined,
  GoalKind.vehicle => Icons.directions_car_outlined,
  GoalKind.purchase => Icons.shopping_bag_outlined,
  GoalKind.custom => Icons.flag_outlined,
};

String goalFailureMessage(AppLocalizations l10n, {required Failure failure}) =>
    switch (failure) {
      GoalNotFoundFailure() => l10n.goalErrorNotFound,
      InsufficientGoalBalanceFailure() => l10n.goalErrorInsufficient,
      InvalidGoalNameFailure() => l10n.goalErrorName,
      _ => financeFailureMessage(l10n, failure: failure),
    };
