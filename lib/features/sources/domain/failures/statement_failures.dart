import 'package:nexo/shared/domain/failures/failure.dart';

/// El PDF no es un extracto que NEXO sepa leer (por ahora, solo Nu).
final class UnsupportedStatementFailure extends Failure {
  const UnsupportedStatementFailure();
}

/// El archivo no se pudo leer como PDF.
final class UnreadableStatementFailure extends Failure {
  const UnreadableStatementFailure();
}

/// El archivo pesa más de lo permitido.
final class StatementTooLargeFailure extends Failure {
  const StatementTooLargeFailure();
}

/// El extracto no cuadra: no se importa.
final class StatementNotBalancedFailure extends Failure {
  const StatementNotBalancedFailure();
}

/// El servidor rechazó los datos del extracto.
final class InvalidStatementFailure extends Failure {
  const InvalidStatementFailure();
}

/// Sin servidor no se pueden leer extractos.
final class StatementUnavailableFailure extends Failure {
  const StatementUnavailableFailure();
}
