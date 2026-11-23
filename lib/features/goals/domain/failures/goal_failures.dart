import 'package:nexo/shared/domain/failures/failure.dart';

/// La meta ya no existe o se archivó.
final class GoalNotFoundFailure extends Failure {
  const GoalNotFoundFailure();
}

/// No se puede retirar más de lo ahorrado.
final class InsufficientGoalBalanceFailure extends Failure {
  const InsufficientGoalBalanceFailure();
}

/// Nombre vacío o de más de 60 caracteres.
final class InvalidGoalNameFailure extends Failure {
  const InvalidGoalNameFailure();
}
