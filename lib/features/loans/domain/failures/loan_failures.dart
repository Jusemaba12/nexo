import 'package:nexo/shared/domain/failures/failure.dart';

/// Nombre de la persona vacío o de más de 60 caracteres.
final class InvalidBorrowerFailure extends Failure {
  const InvalidBorrowerFailure();
}

/// La fecha de devolución es anterior a la del préstamo.
final class InvalidDueDateFailure extends Failure {
  const InvalidDueDateFailure();
}

/// El abono pasa de lo que falta por recuperar.
final class OverPendingFailure extends Failure {
  const OverPendingFailure();
}

/// El préstamo ya está recuperado o cancelado.
final class LoanNotActiveFailure extends Failure {
  const LoanNotActiveFailure();
}

/// No se cancela un préstamo con abonos vigentes (primero se anulan).
final class HasRepaymentsFailure extends Failure {
  const HasRepaymentsFailure();
}

final class LoanNotFoundFailure extends Failure {
  const LoanNotFoundFailure();
}

/// Descripción o notas demasiado largas.
final class InvalidLoanTextFailure extends Failure {
  const InvalidLoanTextFailure();
}
