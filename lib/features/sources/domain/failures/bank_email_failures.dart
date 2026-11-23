import 'package:nexo/shared/domain/failures/failure.dart';

/// El correo ya se resolvió (o no existe).
final class BankEmailNotPendingFailure extends Failure {
  const BankEmailNotPendingFailure();
}
