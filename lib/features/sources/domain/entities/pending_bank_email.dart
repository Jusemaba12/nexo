import 'package:nexo/shared/domain/money.dart';

/// Por qué un correo del banco espera revisión.
enum PendingReason {
  /// NEXO no entendió el correo.
  unreadable,

  /// Lo entendió, pero no sabe a qué cuenta va.
  noAccount,
}

/// Correo del banco que no se convirtió solo en movimiento.
class PendingBankEmail {
  const PendingBankEmail({
    required this.id,
    required this.receivedAt,
    required this.sentence,
    required this.reason,
    this.amount,
    this.incoming,
    this.description,
    this.digits,
  });

  final String id;
  final DateTime receivedAt;

  /// La frase del movimiento tal como la escribió el banco.
  final String sentence;
  final PendingReason reason;

  /// Lo leído, si se entendió.
  final Money? amount;
  final bool? incoming;
  final String? description;

  /// Últimos 4 dígitos de la cuenta o tarjeta que trae el correo.
  final String? digits;

  bool get canAssign => reason == PendingReason.noAccount;
}
