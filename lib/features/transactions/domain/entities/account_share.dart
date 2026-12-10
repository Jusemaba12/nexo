import 'package:nexo/shared/domain/money.dart';

/// Lo que pone una cuenta en un movimiento dividido o en una transferencia
/// desde varias cuentas (ADR-026).
class AccountShare {
  const AccountShare({required this.accountId, required this.amount});

  final String accountId;
  final Money amount;

  @override
  bool operator ==(Object other) =>
      other is AccountShare &&
      other.accountId == accountId &&
      other.amount == amount;

  @override
  int get hashCode => Object.hash(accountId, amount);
}
