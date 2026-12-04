import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';

/// El movimiento ya está dentro del saldo confirmado de [account] y por
/// eso no lo cambia (ADR-023). Es la regla de `financial_snapshot`: cuenta
/// lo posterior al saldo confirmado; del mismo día, lo registrado después.
/// Sirve para avisarlo en la app; el saldo lo calcula el servidor.
bool inConfirmedBalance(Transaction t, {required FinancialAccount account}) {
  final DateTime? confirmed = account.confirmedAt?.toLocal();
  if (confirmed == null) return false;
  final DateTime day = DateTime(confirmed.year, confirmed.month, confirmed.day);
  if (t.occurredOn.isBefore(day)) return true;
  if (t.occurredOn.isAfter(day)) return false;
  return t.createdAt.toLocal().isBefore(confirmed);
}

/// Día al que corresponde el saldo confirmado de [account], o nulo.
DateTime? confirmedDay(FinancialAccount account) {
  final DateTime? confirmed = account.confirmedAt?.toLocal();
  return confirmed == null
      ? null
      : DateTime(confirmed.year, confirmed.month, confirmed.day);
}
