import 'package:nexo/shared/domain/money.dart';

enum AccountKind { savings, checking, cash, creditCard, other }

/// Cuenta del hogar con su saldo conciliado: el último saldo confirmado
/// ([confirmedBalance], el [confirmedAt]) más los movimientos posteriores.
///
/// En las tarjetas de crédito el saldo es negativo cuando se debe: una
/// deuda de $1.500.000 es un saldo de −$1.500.000. Comprar con la tarjeta
/// la baja (más deuda); pagarla desde otra cuenta es una transferencia.
class FinancialAccount {
  const FinancialAccount({
    required this.id,
    required this.name,
    required this.institution,
    required this.kind,
    required this.balance,
    required this.confirmedBalance,
    required this.confirmedAt,
    this.creditLimit,
    this.matchDigits = const <String>[],
    this.gmfExempt = false,
  });

  final String id;
  final String name;

  /// Banco o entidad; vacío si no aplica (efectivo).
  final String institution;
  final AccountKind kind;
  final Money balance;
  final Money? confirmedBalance;
  final DateTime? confirmedAt;

  /// Cupo de la tarjeta, si lo escribieron.
  final Money? creditLimit;

  /// Últimos 4 dígitos de la cuenta y de sus tarjetas débito: con ellos los
  /// correos del banco encuentran la cuenta.
  final List<String> matchDigits;

  /// Exenta del 4x1000 (cada persona puede tener una cuenta exenta).
  final bool gmfExempt;

  bool get isCreditCard => kind == AccountKind.creditCard;

  /// Lo que se debe en una tarjeta (positivo); cero si no hay deuda.
  Money get debt => balance.isNegative ? -balance : balance - balance;

  /// Cupo menos deuda, o nulo sin cupo.
  Money? get availableCredit {
    final Money? limit = creditLimit;
    return limit == null ? null : limit - debt;
  }
}
