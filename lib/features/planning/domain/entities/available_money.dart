import 'package:nexo/shared/domain/money.dart';

/// Un pago fijo que cuenta como comprometido.
class CommittedItem {
  const CommittedItem({
    required this.obligationId,
    required this.name,
    required this.dueDate,
    required this.amount,
    required this.gmf,
  });

  final String obligationId;
  final String name;
  final DateTime dueDate;
  final Money amount;

  /// 4x1000 de ese pago (cero si sale de una tarjeta o de una cuenta
  /// exenta).
  final Money gmf;

  Money get total => amount + gmf;
}

/// Próximo ingreso esperado.
class NextIncome {
  const NextIncome({
    required this.name,
    required this.date,
    required this.amount,
  });

  final String name;
  final DateTime date;
  final Money amount;
}

/// Dinero disponible (§11): saldo − comprometido − reservado. Nunca se
/// mezclan estas cifras: cada una se muestra por separado.
class AvailableMoney {
  const AvailableMoney({
    required this.today,
    required this.horizonEnd,
    required this.balance,
    required this.committed,
    required this.committedItems,
    required this.reserved,
    required this.available,
    this.nextIncome,
    this.goalsReserved,
    this.personalReserved,
    this.budgetScoped = false,
  });

  /// Días que se cuentan si no hay ningún ingreso esperado.
  static const int defaultHorizonDays = 30;

  final DateTime today;

  /// Último día que se cuenta (el anterior al próximo ingreso).
  final DateTime horizonEnd;
  final NextIncome? nextIncome;

  /// Saldo de las cuentas del presupuesto mensual que no son tarjeta (de
  /// todas si el hogar no separa el presupuesto, [budgetScoped]).
  final Money balance;
  final Money committed;
  final List<CommittedItem> committedItems;

  /// Lo ahorrado en metas más los montos libres reservados.
  final Money reserved;
  final Money? goalsReserved;
  final Money? personalReserved;
  final Money available;

  /// El hogar separa el presupuesto mensual (ADR-022): [balance] y los
  /// pagos fijos son solo de esas cuentas, y lo reservado en metas se cubre
  /// primero con las demás.
  final bool budgetScoped;
}
