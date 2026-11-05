import 'package:nexo/shared/domain/failures/failure.dart';

/// Ya pertenece a un hogar (por ahora, uno por persona).
final class AlreadyInHouseholdFailure extends Failure {
  const AlreadyInHouseholdFailure();
}

/// El hogar ya tiene el máximo de miembros.
final class HouseholdFullFailure extends Failure {
  const HouseholdFullFailure();
}

/// El código no existe, ya se usó, se anuló o caducó.
final class InvalidInvitationFailure extends Failure {
  const InvalidInvitationFailure();
}

/// Nombre del hogar vacío o de más de 60 caracteres.
final class InvalidHouseholdNameFailure extends Failure {
  const InvalidHouseholdNameFailure();
}

/// Hace falta pertenecer a un hogar (p. ej. para invitar).
final class NotHouseholdMemberFailure extends Failure {
  const NotHouseholdMemberFailure();
}
