import 'package:nexo/shared/domain/money.dart';

enum AccountKind { savings, checking, cash, creditCard, other }

/// Cuenta del hogar con su saldo conciliado: el último saldo confirmado
/// ([confirmedBalance], el [confirmedAt]) más los movimientos posteriores.
class FinancialAccount {
  const FinancialAccount({
    required this.id,
    required this.name,
    required this.institution,
    required this.kind,
    required this.balance,
    required this.confirmedBalance,
    required this.confirmedAt,
  });

  final String id;
  final String name;

  /// Banco o entidad; vacío si no aplica (efectivo).
  final String institution;
  final AccountKind kind;
  final Money balance;
  final Money? confirmedBalance;
  final DateTime? confirmedAt;
}
