import 'package:nexo/shared/domain/money.dart';

enum DistributionKind {
  obligations('obligations'),
  variable('variable'),
  goal('goal'),
  personal('personal'),
  flexible('flexible');

  const DistributionKind(this.key);

  final String key;

  static DistributionKind fromKey(String? key) => values.firstWhere(
    (DistributionKind k) => k.key == key,
    orElse: () => DistributionKind.flexible,
  );

  /// Al aprobar se reserva (metas y montos libres); el resto es informativo
  /// porque ya cuenta en el disponible.
  bool get reserves =>
      this == DistributionKind.goal || this == DistributionKind.personal;
}

enum DistributionStatus { proposed, approved, rejected }

/// Una partida del reparto.
class DistributionLine {
  const DistributionLine({
    required this.id,
    required this.kind,
    required this.amount,
    this.goalName,
    this.memberName,
    this.basis,
    this.basisDate,
  });

  final String id;
  final DistributionKind kind;
  final Money amount;
  final String? goalName;
  final String? memberName;

  /// De dónde sale la cifra: total de pagos fijos, lo que queda de los
  /// presupuestos o el aporte mensual de la meta.
  final Money? basis;

  /// Hasta cuándo se cuentan los pagos fijos.
  final DateTime? basisDate;

  DistributionLine withAmount(Money value) => DistributionLine(
    id: id,
    kind: kind,
    amount: value,
    goalName: goalName,
    memberName: memberName,
    basis: basis,
    basisDate: basisDate,
  );
}

/// Propuesta de reparto de un ingreso (§6.6). Basta con que un miembro la
/// apruebe (ADR-007).
class Distribution {
  const Distribution({
    required this.id,
    required this.transactionId,
    required this.income,
    required this.status,
    required this.description,
    required this.occurredOn,
    required this.lines,
    this.decidedAt,
    this.decidedByName,
  });

  final String id;
  final String transactionId;
  final Money income;
  final DistributionStatus status;
  final String description;
  final DateTime occurredOn;
  final List<DistributionLine> lines;
  final DateTime? decidedAt;
  final String? decidedByName;

  bool get isPending => status == DistributionStatus.proposed;

  Money get assigned => lines.fold(
    Money.zero(currency: income.currency),
    (Money total, DistributionLine l) => total + l.amount,
  );

  Money get reserving => lines
      .where((DistributionLine l) => l.kind.reserves)
      .fold(
        Money.zero(currency: income.currency),
        (Money total, DistributionLine l) => total + l.amount,
      );

  /// Lo que falta por asignar; negativo si se pasaron del ingreso.
  Money get unassigned => income - assigned;
}

/// Monto libre reservado y sin usar.
class Reservation {
  const Reservation({
    required this.id,
    required this.amount,
    required this.createdAt,
    this.memberName,
  });

  final String id;
  final Money amount;
  final DateTime createdAt;
  final String? memberName;
}
