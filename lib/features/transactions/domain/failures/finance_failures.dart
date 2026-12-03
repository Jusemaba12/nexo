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

/// Categoría de cuenta desconocida o con un nombre propio de más de 30
/// caracteres.
final class InvalidAccountCategoryFailure extends Failure {
  const InvalidAccountCategoryFailure();
}

/// Transferencia de una cuenta a sí misma.
final class SameAccountFailure extends Failure {
  const SameAccountFailure();
}

/// Dígitos que no son grupos de 4 números (o más de 10).
final class InvalidDigitsFailure extends Failure {
  const InvalidDigitsFailure();
}

/// Esos dígitos ya son de otra cuenta del hogar.
final class DigitsInUseFailure extends Failure {
  const DigitsInUseFailure();
}

/// Solo un ingreso o un gasto vigente se puede volver transferencia.
final class NotConvertibleFailure extends Failure {
  const NotConvertibleFailure();
}

/// La cuenta no existe o no es del hogar.
final class AccountNotFoundFailure extends Failure {
  const AccountNotFoundFailure();
}

/// El movimiento no existe o no es del hogar.
final class TransactionNotFoundFailure extends Failure {
  const TransactionNotFoundFailure();
}

/// Solo se editan los ingresos y gastos vigentes.
final class NotEditableFailure extends Failure {
  const NotEditableFailure();
}

/// Lo que llegó del banco solo cambia de cuenta: el valor y la fecha se
/// conservan.
final class ImportedLockedFailure extends Failure {
  const ImportedLockedFailure();
}

/// El valor no cambia si el movimiento es el pago de un pago fijo, un
/// ingreso esperado o tiene un reparto: esos guardan el suyo.
final class LinkedMovementFailure extends Failure {
  const LinkedMovementFailure();
}

/// Solo se anulan los movimientos registrados a mano y sin anular.
final class NotReversibleFailure extends Failure {
  const NotReversibleFailure();
}
