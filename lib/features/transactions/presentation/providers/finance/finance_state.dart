import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';

/// Resumen y movimientos del hogar, leídos juntos para que no se
/// contradigan.
class FinanceState {
  const FinanceState({required this.snapshot, required this.transactions});

  final FinancialSnapshot snapshot;

  /// Del más reciente al más antiguo.
  final List<Transaction> transactions;

  Transaction? byId(String id) =>
      transactions.where((Transaction t) => t.id == id).firstOrNull;
}
