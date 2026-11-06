import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/shared/domain/money.dart';

/// Ingreso o gasto que el hogar escribe a mano (p. ej. un pago en efectivo).
class ManualTransactionDraft {
  const ManualTransactionDraft({
    required this.accountId,
    required this.isIncome,
    required this.amount,
    required this.occurredOn,
    required this.description,
    this.category,
    this.note = '',
  });

  final String accountId;
  final bool isIncome;
  final Money amount;
  final DateTime occurredOn;
  final String description;

  /// Nula: la pone la clasificación automática.
  final TransactionCategory? category;
  final String note;
}
