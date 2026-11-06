import 'package:nexo/shared/domain/failures/failure.dart';

/// Importe vacío, cero o negativo.
final class InvalidAmountFailure extends Failure {
  const InvalidAmountFailure();
}

/// Fecha futura o vacía.
final class InvalidDateFailure extends Failure {
  const InvalidDateFailure();
}

/// Categoría que no existe o de otro sentido (de ingreso en un gasto).
final class InvalidCategoryFailure extends Failure {
  const InvalidCategoryFailure();
}

/// Nombre de cuenta vacío o de más de 60 caracteres.
final class InvalidAccountNameFailure extends Failure {
  const InvalidAccountNameFailure();
}

/// Transferencia de una cuenta a sí misma.
final class SameAccountFailure extends Failure {
  const SameAccountFailure();
}

/// La cuenta no existe o no es del hogar.
final class AccountNotFoundFailure extends Failure {
  const AccountNotFoundFailure();
}

/// El movimiento no existe o no es del hogar.
final class TransactionNotFoundFailure extends Failure {
  const TransactionNotFoundFailure();
}

/// Solo se anulan los movimientos registrados a mano y sin anular.
final class NotReversibleFailure extends Failure {
  const NotReversibleFailure();
}
