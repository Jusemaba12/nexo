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

  Future<Result<void>> reverseRepayment({required String eventId});

  /// Persona, fecha de devolución, descripción y notas.
  Future<Result<void>> update({
    required String loanId,
    required String borrower,
    required DateTime? dueOn,
    required String description,
    required String notes,
  });

  Future<Result<void>> cancel({required String loanId});
}
