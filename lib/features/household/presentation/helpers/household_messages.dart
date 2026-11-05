import 'package:nexo/features/household/domain/failures/household_failures.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/presentation/helpers/failure_message.dart';

/// Mensaje para los fallos del hogar y, si no, los comunes.
String householdFailureMessage(
  AppLocalizations l10n, {
  required Failure failure,
}) => switch (failure) {
  AlreadyInHouseholdFailure() => l10n.householdErrorAlreadyMember,
  HouseholdFullFailure() => l10n.householdErrorFull,
  InvalidInvitationFailure() => l10n.householdErrorInvalidCode,
  InvalidHouseholdNameFailure() => l10n.householdErrorName,
  NotHouseholdMemberFailure() => l10n.householdErrorNotMember,
  _ => failureMessage(
    l10n: l10n,
    failure: failure,
    fallback: l10n.genericError,
  ),
};
