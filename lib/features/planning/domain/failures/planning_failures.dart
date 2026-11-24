import 'package:nexo/shared/domain/failures/failure.dart';

/// El ingreso esperado ya no existe o se archivó.
final class IncomeNotFoundFailure extends Failure {
  const IncomeNotFoundFailure();
}

/// Ese movimiento no puede ser el ingreso (no entra dinero o ya está usado).
final class NotReceivableFailure extends Failure {
  const NotReceivableFailure();
}

/// Solo se reparte un ingreso vigente.
final class NotDistributableFailure extends Failure {
  const NotDistributableFailure();
}

/// La propuesta ya no existe.
final class DistributionNotFoundFailure extends Failure {
  const DistributionNotFoundFailure();
}

/// La propuesta ya se aprobó o rechazó.
final class DistributionNotPendingFailure extends Failure {
  const DistributionNotPendingFailure();
}

/// Las partidas suman más que el ingreso.
final class OverIncomeFailure extends Failure {
  const OverIncomeFailure();
}

/// Lo que se reserva pasa del dinero disponible.
final class OverAvailableFailure extends Failure {
  const OverAvailableFailure();
}

/// La reserva ya no existe o ya se usó.
final class ReservationNotFoundFailure extends Failure {
  const ReservationNotFoundFailure();
}

/// Sin servidor no hay proyección ni simulador.
final class ForecastUnavailableFailure extends Failure {
  const ForecastUnavailableFailure();
}

/// La compra tiene datos que no se pueden simular.
final class InvalidPurchaseFailure extends Failure {
  const InvalidPurchaseFailure();
}
