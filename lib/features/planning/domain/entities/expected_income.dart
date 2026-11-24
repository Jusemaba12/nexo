import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/shared/domain/money.dart';

/// Ingreso que esperan: sueldo, quincena, prima… Marca hasta cuándo se
/// cuentan los pagos fijos en el dinero disponible.
class ExpectedIncome {
  const ExpectedIncome({
    required this.id,
    required this.name,
    required this.amount,
    required this.frequency,
    required this.firstDate,
    required this.nextDate,
    this.accountId,
    this.lastReceivedOn,
    this.suggestion,
  });

  final String id;
  final String name;
  final Money amount;
  final ObligationFrequency frequency;
  final DateTime firstDate;
  final DateTime nextDate;
  final String? accountId;
  final DateTime? lastReceivedOn;

  /// Movimiento que parece ser este ingreso (se usa la misma forma que en
  /// las obligaciones).
  final ObligationSuggestion? suggestion;
}

class ExpectedIncomeDraft {
  const ExpectedIncomeDraft({
    required this.name,
    required this.amount,
    required this.frequency,
    required this.firstDate,
    this.id,
    this.accountId,
  });

  final String? id;
  final String name;
  final Money amount;
  final ObligationFrequency frequency;
  final DateTime firstDate;
  final String? accountId;
}
