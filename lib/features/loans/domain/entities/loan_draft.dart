import 'package:nexo/shared/domain/money.dart';

/// Datos para registrar un préstamo. Con [fromTransactionId] un gasto que
/// ya existe (por ejemplo, el que llegó por correo) pasa a ser el
/// desembolso: deja de contar como gasto y conserva su fecha.
class LoanDraft {
  const LoanDraft({
    required this.borrower,
    required this.amount,
    required this.sourceAccountId,
    required this.lentOn,
    this.dueOn,
    this.description = '',
    this.notes = '',
    this.fromTransactionId,
  });

  final String borrower;
  final Money amount;
  final String sourceAccountId;
  final DateTime lentOn;
  final DateTime? dueOn;
  final String description;
  final String notes;
  final String? fromTransactionId;
}

/// Un abono (o el pago total). Con [fromTransactionId] un ingreso que ya
/// existe pasa a ser el abono: deja de contar como ingreso.
class RepaymentDraft {
  const RepaymentDraft({
    required this.loanId,
    required this.amount,
    required this.accountId,
    required this.receivedOn,
    this.description = '',
    this.fromTransactionId,
  });

  final String loanId;
  final Money amount;

  /// Cuenta donde entró el dinero (no tiene que ser la de origen).
  final String accountId;
  final DateTime receivedOn;
  final String description;
  final String? fromTransactionId;
}
