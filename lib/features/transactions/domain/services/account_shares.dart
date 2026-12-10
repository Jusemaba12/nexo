import 'package:nexo/features/transactions/domain/entities/account_share.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';

/// Máximo de cuentas en un movimiento dividido o una transferencia.
const int maxShares = 10;

/// Suma de lo que pone cada cuenta.
Money sharesTotal(List<AccountShare> shares, {required Currency currency}) =>
    shares.fold(
      Money.zero(currency: currency),
      (Money sum, AccountShare s) => sum + s.amount,
    );

/// Qué falla en un reparto entre cuentas, o nulo si está bien: entre
/// [minimum] y [maxShares] cuentas sin repetir, cada una con un valor
/// positivo y, con [total], que sumen exactamente eso.
Failure? sharesFailure(
  List<AccountShare> shares, {
  required int minimum,
  Money? total,
}) {
  final Set<String> accounts = <String>{
    for (final AccountShare s in shares) s.accountId,
  };
  if (shares.length < minimum ||
      shares.length > maxShares ||
      accounts.length != shares.length) {
    return const InvalidPartsFailure();
  }
  if (shares.any((AccountShare s) => !s.amount.isPositive)) {
    return const InvalidAmountFailure();
  }
  if (total != null && sharesTotal(shares, currency: total.currency) != total) {
    return const SplitMismatchFailure();
  }
  return null;
}
