import 'package:nexo/shared/domain/money.dart';

enum AccountKind { savings, checking, cash, creditCard, other }

/// Para qué usa el hogar la cuenta. Ordena las listas
/// (`account_order.dart`) y no toca el saldo ni los movimientos. Se guarda
/// en `financial_accounts.account_category` con [key].
enum AccountCategory {
  monthlyBudget('monthly_budget'),
  savings('savings'),
  other('other');

  const AccountCategory(this.key);

  final String key;

  /// La de [key]; las desconocidas (de una versión más nueva) son «otra».
  static AccountCategory fromKey(String? key) => AccountCategory.values
      .firstWhere((AccountCategory c) => c.key == key, orElse: () => other);
}

/// Máximo de caracteres del nombre propio de una categoría «otra».
const int accountCategoryLabelMaxLength = 30;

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
    this.category = AccountCategory.other,
    this.categoryLabel = '',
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

  final AccountCategory category;

  /// Nombre propio de la categoría «otra» (por ejemplo, «Viajes»); vacío en
  /// las demás.
  final String categoryLabel;

  bool get isCreditCard => kind == AccountKind.creditCard;

  /// Lo que se debe en una tarjeta (positivo); cero si no hay deuda.
  Money get debt => balance.isNegative ? -balance : balance - balance;

  /// Cupo menos deuda, o nulo sin cupo.
  Money? get availableCredit {
    final Money? limit = creditLimit;
    return limit == null ? null : limit - debt;
  }
}
