import 'package:nexo/shared/domain/failures/failure.dart';

/// El ingreso esperado ya no existe o se archivó.
final class IncomeNotFoundFailure extends Failure {
  const IncomeNotFoundFailure();
}

/// Ese movimiento no puede ser el ingreso (no entra dinero o ya está usado).
final class NotReceivableFailure extends Failure {
  const NotReceivableFailure();
}
