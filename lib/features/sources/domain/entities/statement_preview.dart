import 'package:nexo/shared/domain/money.dart';

/// Tipo de fila del extracto.
enum StatementMovementKind { transferIn, transferOut, tax, fee, yield, other }

/// Un movimiento leído del extracto.
class StatementMovement {
  const StatementMovement({
    required this.key,
    required this.date,
    required this.description,
    required this.amount,
    required this.incoming,
    required this.kind,
  });

  /// Clave estable dentro del extracto: importar dos veces no duplica.
  final String key;
  final DateTime date;
  final String description;

  /// Siempre positivo; el sentido lo da [incoming].
  final Money amount;
  final bool incoming;
  final StatementMovementKind kind;

  Money get signedAmount => incoming ? amount : -amount;
}

/// Lo que leyó el servidor de un extracto, antes de importarlo.
class StatementPreview {
  const StatementPreview({
    required this.bank,
    required this.periodStart,
    required this.periodEnd,
    required this.balanced,
    required this.opening,
    required this.closing,
    required this.movements,
    required this.unknown,
  });

  final String bank;
  final DateTime periodStart;
  final DateTime periodEnd;

  /// El resumen cuadra y los movimientos suman lo que dice. Si no, no se
  /// importa: el lector se equivocó.
  final bool balanced;
  final Money opening;
  final Money closing;
  final List<StatementMovement> movements;

  /// Filas que no se entendieron; no se importan.
  final List<String> unknown;
}

/// Resultado de importar un extracto.
class StatementImportResult {
  const StatementImportResult({
    required this.created,
    required this.matched,
    required this.repeated,
  });

  /// Movimientos nuevos.
  final int created;

  /// Ya estaban registrados (a mano o por correo) y se conciliaron.
  final int matched;

  /// Ya se habían importado antes.
  final int repeated;
}
