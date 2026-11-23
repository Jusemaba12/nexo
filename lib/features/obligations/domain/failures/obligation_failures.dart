import 'package:nexo/shared/domain/failures/failure.dart';

/// La obligación ya no existe o se archivó.
final class ObligationNotFoundFailure extends Failure {
  const ObligationNotFoundFailure();
}

/// Nombre vacío o de más de 60 caracteres.
final class InvalidObligationNameFailure extends Failure {
  const InvalidObligationNameFailure();
}

/// Ese movimiento no puede ser el pago (no sale dinero o ya paga otra).
final class NotPayableFailure extends Failure {
  const NotPayableFailure();
}
