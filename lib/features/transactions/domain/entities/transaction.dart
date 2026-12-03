import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/shared/domain/money.dart';

/// [loanDisbursement] y [loanRepayment] son el dinero que sale para un
/// préstamo y el que vuelve (ADR-019): mueven el saldo, pero no son gasto
/// ni ingreso.
enum TransactionType {
  income,
  expense,
  transfer,
  refund,
  adjustment,
  loanDisbursement,
  loanRepayment,
}

/// Si el movimiento suma (`in`) o resta (`out`) al saldo.
enum TransactionDirection { incoming, outgoing }

enum TransactionStatus { pending, posted, reversed, cancelled }

/// De dónde llegó el movimiento.
enum TransactionSource {
  manual,
  statementImport,
  emailAlert,
  notification,
  openFinance,
}

/// Quién puso la categoría: nadie, una palabra conocida, lo que aprendió del
/// hogar, el hogar mismo o la IA.
enum Classification { unclassified, rule, history, user, ai }

/// Movimiento de una cuenta del hogar. Lo que llegó no se modifica (ADR-003):
/// la categoría y la nota del hogar se guardan aparte, y un error se anula.
class Transaction {
  const Transaction({
    required this.id,
    required this.accountId,
    required this.source,
    required this.description,
    required this.merchant,
    required this.amount,
    required this.type,
    required this.direction,
    required this.occurredOn,
    required this.status,
    required this.category,
    required this.classification,
    required this.note,
    required this.createdAt,
    this.transferId,
  });

  final String id;
  final String accountId;
  final TransactionSource source;

  /// Descripción tal como llegó o se escribió.
  final String description;

  /// Comercio normalizado (minúsculas, sin tildes ni números).
  final String merchant;

  /// Siempre positivo; el sentido lo da [direction].
  final Money amount;
  final TransactionType type;
  final TransactionDirection direction;

  /// Día del movimiento (sin hora).
  final DateTime occurredOn;
  final TransactionStatus status;
  final TransactionCategory? category;
  final Classification classification;
  final String note;
  final DateTime createdAt;

  /// Los dos lados de una transferencia entre cuentas comparten este id.
  final String? transferId;

  /// Movimiento entre cuentas del hogar: no es ingreso ni gasto.
  bool get isTransfer => type == TransactionType.transfer;

  /// Desembolso o abono de un préstamo.
  bool get isLoan =>
      type == TransactionType.loanDisbursement ||
      type == TransactionType.loanRepayment;

  /// Con signo: positivo si entra, negativo si sale.
  Money get signedAmount =>
      direction == TransactionDirection.incoming ? amount : -amount;

  bool get isReversed => status == TransactionStatus.reversed;

  /// Un ingreso o gasto vigente se puede editar (ADR-022): de cuenta
  /// siempre; valor, fecha y descripción solo si se registró a mano (lo del
  /// banco se conserva).
  bool get canEdit =>
      status == TransactionStatus.posted &&
      (type == TransactionType.income || type == TransactionType.expense);

  /// Valor, fecha y descripción editables: solo los registrados a mano.
  bool get canEditDetails => canEdit && source == TransactionSource.manual;

  /// Solo los registrados a mano se pueden anular.
  /// Los de un préstamo se corrigen desde el préstamo, no sueltos.
  bool get canReverse =>
      source == TransactionSource.manual &&
      status == TransactionStatus.posted &&
      !isLoan;

  @override
  bool operator ==(Object other) =>
      other is Transaction &&
      other.id == id &&
      other.accountId == accountId &&
      other.amount == amount &&
      other.occurredOn == occurredOn &&
      other.description == description &&
      other.status == status &&
      other.category == category &&
      other.classification == classification &&
      other.note == note;

  @override
  int get hashCode => Object.hash(
    id,
    accountId,
    amount,
    occurredOn,
    description,
    status,
    category,
    classification,
    note,
  );
}
