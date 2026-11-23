import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/shared/domain/money.dart';

enum ObligationFrequency {
  once('once'),
  weekly('weekly'),
  biweekly('biweekly'),
  monthly('monthly'),
  quarterly('quarterly'),
  yearly('yearly');

  const ObligationFrequency(this.key);

  /// Clave de la base de datos.
  final String key;

  static ObligationFrequency fromKey(String? key) => values.firstWhere(
    (ObligationFrequency f) => f.key == key,
    orElse: () => ObligationFrequency.monthly,
  );
}

/// Cómo va el próximo vencimiento.
enum ObligationStatus { overdue, dueSoon, upcoming }

/// Movimiento que parece ser el pago del vencimiento actual.
class ObligationSuggestion {
  const ObligationSuggestion({
    required this.transactionId,
    required this.description,
    required this.amount,
    required this.occurredOn,
  });

  final String transactionId;
  final String description;
  final Money amount;
  final DateTime occurredOn;
}

/// Pago que se repite: arriendo, servicios, cuotas… (§6.5).
class Obligation {
  const Obligation({
    required this.id,
    required this.name,
    required this.amount,
    required this.category,
    required this.frequency,
    required this.firstDue,
    required this.nextDue,
    this.accountId,
    this.lastPaidOn,
    this.suggestion,
  });

  /// Días antes del vencimiento en que pasa a «vence pronto».
  static const int soonDays = 7;

  final String id;
  final String name;
  final Money amount;
  final TransactionCategory category;
  final ObligationFrequency frequency;
  final DateTime firstDue;
  final DateTime nextDue;

  /// Cuenta desde la que se suele pagar, si la escribieron.
  final String? accountId;
  final DateTime? lastPaidOn;
  final ObligationSuggestion? suggestion;

  ObligationStatus status({required DateTime today}) {
    final DateTime day = DateTime(today.year, today.month, today.day);
    if (nextDue.isBefore(day)) return ObligationStatus.overdue;
    return nextDue.difference(day).inDays <= soonDays
        ? ObligationStatus.dueSoon
        : ObligationStatus.upcoming;
  }

  int daysUntilDue({required DateTime today}) =>
      nextDue.difference(DateTime(today.year, today.month, today.day)).inDays;
}

/// Lo que se escribe al crear o editar una obligación.
class ObligationDraft {
  const ObligationDraft({
    required this.name,
    required this.amount,
    required this.category,
    required this.frequency,
    required this.firstDue,
    this.id,
    this.accountId,
  });

  /// Nula al crear.
  final String? id;
  final String name;
  final Money amount;
  final TransactionCategory category;
  final ObligationFrequency frequency;
  final DateTime firstDue;
  final String? accountId;
}
