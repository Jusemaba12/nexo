import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';

/// Plantillas de pagos frecuentes en Colombia (§6.5). El nombre lo pone la
/// pantalla según el idioma; aquí van la categoría, la frecuencia y, en los
/// anuales, el mes en que suelen vencer (nulo si depende de cada caso).
enum ObligationTemplate {
  rent(category: TransactionCategory.housing),
  administration(category: TransactionCategory.housing),
  utilities(category: TransactionCategory.utilities),
  internet(category: TransactionCategory.utilities),
  phone(category: TransactionCategory.utilities),
  creditCard(category: TransactionCategory.debt),
  soat(
    category: TransactionCategory.transport,
    frequency: ObligationFrequency.yearly,
  ),
  vehicleTax(
    category: TransactionCategory.transport,
    frequency: ObligationFrequency.yearly,
  ),
  propertyTax(
    category: TransactionCategory.housing,
    frequency: ObligationFrequency.yearly,
  ),
  incomeTax(
    category: TransactionCategory.otherExpense,
    frequency: ObligationFrequency.yearly,
    month: 8,
  );

  const ObligationTemplate({
    required this.category,
    this.frequency = ObligationFrequency.monthly,
    this.month,
  });

  final TransactionCategory category;
  final ObligationFrequency frequency;

  /// Mes habitual de vencimiento (la renta de personas vence entre agosto y
  /// octubre según la cédula).
  final int? month;

  /// Primer vencimiento sugerido a partir de [today]: el próximo mes [month]
  /// o, si no hay, dentro de un mes.
  DateTime suggestedDue({required DateTime today}) {
    final int? m = month;
    if (m == null) return DateTime(today.year, today.month + 1, today.day);
    final DateTime thisYear = DateTime(today.year, m, 1);
    return thisYear.isAfter(today) ? thisYear : DateTime(today.year + 1, m, 1);
  }
}
