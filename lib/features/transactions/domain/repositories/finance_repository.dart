import 'package:nexo/features/transactions/domain/entities/account_share.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/domain/entities/manual_transaction_draft.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';

/// Cuentas, movimientos y saldos del hogar. Las escrituras las valida el
/// servidor. Lo que llega del banco no se reescribe (ADR-003): solo puede
/// cambiar de cuenta (ADR-022).
abstract interface class FinanceRepository {
  Future<Result<FinancialSnapshot>> snapshot();

  /// Del más reciente al más antiguo (día y hora), sin los eliminados ni
  /// los originales reemplazados al dividir.
  Future<Result<List<Transaction>>> transactions();

  /// Crea una cuenta con su saldo de hoy (negativo si es la deuda de una
  /// tarjeta) y, en tarjetas, su cupo.
  Future<Result<void>> createAccount({
    required String name,
    required String institution,
    required AccountKind kind,
    required Money balance,
    required AccountCategory category,
    required String categoryLabel,
    Money? creditLimit,
  });

  /// Cambia nombre, entidad y categoría. No toca el tipo, el saldo ni los
  /// movimientos.
  Future<Result<void>> updateAccount({
    required String accountId,
    required String name,
    required String institution,
    required AccountCategory category,
    required String categoryLabel,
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

  /// Últimos 4 dígitos de la cuenta y sus tarjetas débito (para los correos
  /// del banco). Una lista vacía los quita.
  Future<Result<void>> setAccountDigits({
    required String accountId,
    required List<String> digits,
  });

  /// Marca la cuenta como exenta (o no) del 4x1000.
  Future<Result<void>> setGmfExempt({
    required String accountId,
    required bool exempt,
  });

  /// «Fue entre nuestras cuentas»: anula el ingreso o gasto y deja en su
  /// lugar una transferencia con [otherAccountId].
  Future<Result<void>> convertToTransfer({
    required String transactionId,
    required String otherAccountId,
  });

  /// Confirma el saldo de una cuenta (ADR-023): el de ahora o, con [asOf]
  /// anterior a hoy, el que tenía al empezar ese día. En ese caso los
  /// movimientos desde [asOf] cuentan y los saldos confirmados posteriores
  /// de la cuenta quedan reemplazados (no se borran).
  Future<Result<void>> recordBalance({
    required String accountId,
    required Money balance,
    DateTime? asOf,
  });

  /// Registra un movimiento a mano y devuelve su id. Con la misma
  /// [idempotencyKey] no se duplica (devuelve el mismo).
  Future<Result<String>> createManual({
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

  /// Corrige un ingreso o gasto en su sitio, sin crear otro (ADR-022): la
  /// cuenta de origen siempre; [amount], [occurredOn] y [description] solo
  /// si se registró a mano (en los del banco deben ser los que ya tiene).
  Future<Result<void>> editTransaction({
    required String transactionId,
    required String accountId,
    required Money amount,
    required DateTime occurredOn,
    required String description,
  });

  /// Anula un movimiento registrado a mano (las dos partes si es una
  /// transferencia).
  Future<Result<void>> reverse(String transactionId);

  /// Elimina un movimiento (ADR-026): deja de contar y sale del historial,
  /// sin borrarse. Se va el grupo entero: las puntas de una transferencia o
  /// las partes de un movimiento dividido. Lo de un préstamo no.
  Future<Result<void>> delete(String transactionId);

  /// Divide un ingreso o gasto entre cuentas (o cambia su división): cada
  /// cuenta pone su parte y las partes suman el valor del movimiento.
  Future<Result<void>> split({
    required String transactionId,
    required List<AccountShare> shares,
    required String idempotencyKey,
  });

  /// Transferencia desde varias cuentas a [toAccountId]: entra la suma.
  Future<Result<void>> createTransferFromMany({
    required List<AccountShare> sources,
    required String toAccountId,
    required DateTime occurredOn,
    required String description,
    required String note,
    required String idempotencyKey,
  });
}
