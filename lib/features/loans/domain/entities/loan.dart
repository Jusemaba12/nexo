import 'package:nexo/shared/domain/money.dart';

/// Estado que se muestra de un préstamo. Lo calcula el servidor con las
/// reglas de ADR-019: vencido si pasó la fecha de devolución y falta
/// dinero; parcialmente recuperado si hay abonos.
enum LoanStatus {
  active('active'),
  partial('partial'),
  overdue('overdue'),
  repaid('repaid'),
  cancelled('cancelled');

  const LoanStatus(this.key);

  final String key;

  static LoanStatus fromKey(String? key) => values.firstWhere(
    (LoanStatus s) => s.key == key,
    orElse: () => LoanStatus.active,
  );

  /// Todavía falta recuperar dinero.
  bool get isOpen =>
      this == LoanStatus.active ||
      this == LoanStatus.partial ||
      this == LoanStatus.overdue;
}

enum LoanEventKind {
  created('created'),
  disbursed('disbursed'),
  repayment('repayment'),
  repaymentReversed('repayment_reversed'),
  updated('updated'),
  cancelled('cancelled');

  const LoanEventKind(this.key);

  final String key;

  static LoanEventKind fromKey(String? key) => values.firstWhere(
    (LoanEventKind k) => k.key == key,
    orElse: () => LoanEventKind.updated,
  );
}

/// Un paso del historial de un préstamo. Nada se borra: un abono anulado
/// queda con [reversed].
class LoanEvent {
  const LoanEvent({
    required this.id,
    required this.kind,
    required this.occurredOn,
    this.amount,
    this.accountId,
    this.transactionId,
    this.description = '',
    this.reversed = false,
  });

  final String id;
  final LoanEventKind kind;
  final DateTime occurredOn;
  final Money? amount;
  final String? accountId;
  final String? transactionId;
  final String description;
  final bool reversed;

  /// Abono vigente que se puede anular.
  bool get isReversibleRepayment =>
      kind == LoanEventKind.repayment && !reversed;
}

/// Dinero prestado a alguien: un activo por cobrar. Lo recuperado y lo
/// pendiente salen de los abonos vigentes.
class Loan {
  const Loan({
    required this.id,
    required this.borrower,
    required this.principal,
    required this.recovered,
    required this.pending,
    required this.sourceAccountId,
    required this.sourceAccountName,
    required this.lentOn,
    required this.status,
    required this.disbursementTransactionId,
    this.dueOn,
    this.description = '',
    this.notes = '',
    this.events = const <LoanEvent>[],
  });

  final String id;
  final String borrower;
  final Money principal;
  final Money recovered;
  final Money pending;
  final String sourceAccountId;
  final String sourceAccountName;
  final DateTime lentOn;
  final DateTime? dueOn;
  final String description;
  final String notes;
  final LoanStatus status;
  final String disbursementTransactionId;
  final List<LoanEvent> events;

  /// El desembolso o uno de los abonos es el movimiento [transactionId].
  bool hasTransaction(String transactionId) =>
      disbursementTransactionId == transactionId ||
      events.any((LoanEvent e) => e.transactionId == transactionId);

  /// Se puede cancelar: está abierto y no tiene abonos vigentes.
  bool get canCancel =>
      status.isOpen && !events.any((LoanEvent e) => e.isReversibleRepayment);
}

/// Totales de los préstamos del hogar.
class LoansSummary {
  const LoansSummary({
    required this.lent,
    required this.recovered,
    required this.pending,
    required this.overdue,
    required this.activeCount,
    required this.overdueCount,
  });

  static const LoansSummary empty = LoansSummary(
    lent: Money.zero(currency: Currency.cop),
    recovered: Money.zero(currency: Currency.cop),
    pending: Money.zero(currency: Currency.cop),
    overdue: Money.zero(currency: Currency.cop),
    activeCount: 0,
    overdueCount: 0,
  );

  /// Prestado en préstamos no cancelados.
  final Money lent;
  final Money recovered;

  /// Falta por recuperar en los préstamos abiertos.
  final Money pending;
  final Money overdue;
  final int activeCount;
  final int overdueCount;
}

class LoansOverview {
  const LoansOverview({
    required this.today,
    required this.summary,
    required this.loans,
  });

  final DateTime today;
  final LoansSummary summary;

  /// Vencidos primero, luego activos, recuperados y cancelados.
  final List<Loan> loans;

  Loan? byId(String id) => loans.where((Loan l) => l.id == id).firstOrNull;

  /// El préstamo al que pertenece un movimiento, si es de un préstamo.
  Loan? byTransaction(String transactionId) =>
      loans.where((Loan l) => l.hasTransaction(transactionId)).firstOrNull;
}
