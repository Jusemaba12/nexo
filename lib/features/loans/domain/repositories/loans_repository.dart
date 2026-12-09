import 'package:nexo/features/loans/domain/entities/loan.dart';
import 'package:nexo/features/loans/domain/entities/loan_draft.dart';
import 'package:nexo/shared/domain/result.dart';

/// Préstamos del hogar. Las escrituras las valida el servidor y cada una
/// mueve el saldo con su propio tipo de movimiento (ADR-019).
abstract interface class LoansRepository {
  Future<Result<LoansOverview>> overview();

  /// Con la misma [idempotencyKey] no se duplica. Devuelve el id.
  Future<Result<String>> create({
    required LoanDraft draft,
    required String idempotencyKey,
  });

  Future<Result<void>> recordRepayment({
    required RepaymentDraft draft,
    required String idempotencyKey,
  });

  /// Reparte un ingreso que ya existe (el que llegó del banco) entre uno o
  /// varios préstamos: el ingreso deja de contar y cada parte vuelve como
  /// abono a la cuenta de origen de su préstamo (ADR-025).
  Future<Result<void>> recordRepaymentsFromIncome({
    required String transactionId,
    required List<RepaymentShare> shares,
    required String idempotencyKey,
  });

  Future<Result<void>> reverseRepayment({required String eventId});

  /// Persona, fecha de devolución, descripción, notas y la cuenta de la
  /// que salió el dinero ([sourceAccountId], ADR-024): al cambiarla, el
  /// desembolso pasa a descontarse de la nueva.
  Future<Result<void>> update({
    required String loanId,
    required String borrower,
    required DateTime? dueOn,
    required String description,
    required String notes,
    required String sourceAccountId,
  });

  Future<Result<void>> cancel({required String loanId});
}
