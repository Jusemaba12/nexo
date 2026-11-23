import 'package:nexo/shared/domain/money.dart';

/// Meses que quedan hasta [targetDate] contando el mes empezado (al menos
/// 1). Igual que `household_goals` en SQL.
int goalMonthsLeft({required DateTime today, required DateTime targetDate}) {
  final int months =
      (targetDate.year - today.year) * 12 +
      targetDate.month -
      today.month +
      (targetDate.day > today.day ? 1 : 0);
  return months < 1 ? 1 : months;
}

/// Aporte mensual para llegar a [target] desde [saved] en [months] meses,
/// redondeado hacia arriba al centavo; nulo si ya se llegó.
Money? goalMonthlyNeeded({
  required Money target,
  required Money saved,
  required int months,
}) {
  final int missing = target.minor - saved.minor;
  if (missing <= 0) return null;
  return Money(
    minor: (missing + months - 1) ~/ months,
    currency: target.currency,
  );
}

/// Fondo de emergencias sugerido: seis meses de gasto.
const int emergencyMonths = 6;
