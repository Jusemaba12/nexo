import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/domain/entities/manual_transaction_draft.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';

/// Cuentas, movimientos y saldos del hogar. Las escrituras las valida el
/// servidor; los movimientos no se editan (ADR-003).
abstract interface class FinanceRepository {
  Future<Result<FinancialSnapshot>> snapshot();

  /// Del más reciente al más antiguo.
  Future<Result<List<Transaction>>> transactions();

  /// Crea una cuenta con su saldo de hoy (negativo si es la deuda de una
  /// tarjeta) y, en tarjetas, su cupo.
  Future<Result<void>> createAccount({
    required String name,
    required String institution,
    required AccountKind kind,
    required Money balance,
    Money? creditLimit,
  });

  /// Cupo de una tarjeta; nulo lo quita.
  Future<Result<void>> setCreditLimit({
    required String accountId,
    required Money? limit,
  });

  /// Mueve [amount] de una cuenta a otra del hogar (también pagar una
  /// tarjeta). No es ingreso ni gasto. Con la misma [idempotencyKey] no se
  /// duplica.
  Future<Result<void>> createTransfer({
    required String fromAccountId,
    required String toAccountId,
    required Money amount,
    required DateTime occurredOn,
    required String description,
    required String note,
    required String idempotencyKey,
  });

  /// Confirma el saldo actual de una cuenta.
  Future<Result<void>> recordBalance({
    required String accountId,
    required Money balance,
  });

  /// Registra un movimiento a mano. Con la misma [idempotencyKey] no se
  /// duplica.
  Future<Result<void>> createManual({
    required ManualTransactionDraft draft,
    required String idempotencyKey,
  });

  /// Categoría y nota del hogar; con categoría, el servidor aprende el
  /// comercio.
  Future<Result<void>> annotate({
    required String transactionId,
    required TransactionCategory? category,
    required String note,
  });

  /// Anula un movimiento registrado a mano (las dos partes si es una
  /// transferencia).
  Future<Result<void>> reverse(String transactionId);
}
