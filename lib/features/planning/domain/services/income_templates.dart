import 'package:nexo/features/obligations/domain/entities/obligation.dart';

/// Ingresos frecuentes en Colombia. La prima se paga hasta el 30 de junio y
/// el 20 de diciembre; las cesantías van al fondo hasta el 14 de febrero (solo
/// son plata disponible si las retiran).
enum IncomeTemplate {
  salary(),
  biweeklySalary(frequency: ObligationFrequency.biweekly),
  juneBonus(frequency: ObligationFrequency.yearly, month: 6, day: 30),
  decemberBonus(frequency: ObligationFrequency.yearly, month: 12, day: 20),
  severance(frequency: ObligationFrequency.yearly, month: 2, day: 14);

  const IncomeTemplate({
    this.frequency = ObligationFrequency.monthly,
    this.month,
    this.day,
  });

  final ObligationFrequency frequency;
  final int? month;
  final int? day;

  /// Primera fecha sugerida desde [today].
  DateTime suggestedDate({required DateTime today}) {
    final int? m = month;
    final int? d = day;
    if (m == null || d == null) {
      return DateTime(today.year, today.month + 1);
    }
    final DateTime thisYear = DateTime(today.year, m, d);
    return thisYear.isAfter(today) ? thisYear : DateTime(today.year + 1, m, d);
  }
}
