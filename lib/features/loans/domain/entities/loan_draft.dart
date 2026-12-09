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

  /// La cuenta de origen del préstamo: el dinero vuelve a ella (ADR-025).
  final String accountId;
  final DateTime receivedOn;
  final String description;
  final String? fromTransactionId;
}

/// La parte de un ingreso que corresponde a un préstamo (ADR-025).
class RepaymentShare {
  const RepaymentShare({required this.loanId, required this.amount});

  final String loanId;
  final Money amount;
}
