import 'package:nexo/features/obligations/domain/entities/obligation.dart';

/// Vencimiento número [n] (0 = el primero) desde [anchor]. Igual que
/// `obligation_due` en SQL: los meses se suman desde la primera fecha, así
/// que un 31 pasa a 28 en febrero y vuelve a 31 en marzo.
DateTime obligationDue(
  DateTime anchor, {
  required ObligationFrequency frequency,
  required int n,
}) => switch (frequency) {
  ObligationFrequency.once => anchor,
  ObligationFrequency.weekly => _addDays(anchor, days: 7 * n),
  ObligationFrequency.biweekly => _addDays(anchor, days: 14 * n),
  ObligationFrequency.monthly => _addMonths(anchor, months: n),
  ObligationFrequency.quarterly => _addMonths(anchor, months: 3 * n),
  ObligationFrequency.yearly => _addMonths(anchor, months: 12 * n),
};

DateTime _addDays(DateTime day, {required int days}) =>
    DateTime(day.year, day.month, day.day + days);

DateTime _addMonths(DateTime day, {required int months}) {
  final DateTime firstOfTarget = DateTime(day.year, day.month + months);
  final int lastDay = DateTime(
    firstOfTarget.year,
    firstOfTarget.month + 1,
    0,
  ).day;
  return DateTime(
    firstOfTarget.year,
    firstOfTarget.month,
    day.day > lastDay ? lastDay : day.day,
  );
}
