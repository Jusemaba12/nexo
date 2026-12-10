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

  /// Las partes vigentes de un movimiento dividido (o solo él si no lo
  /// está).
  List<Transaction> partsOf(Transaction t) => t.splitId == null
      ? <Transaction>[t]
      : <Transaction>[
          for (final Transaction o in transactions)
            if (o.splitId == t.splitId && !o.isReversed) o,
        ];

  /// Todas las puntas de una transferencia (salidas y entrada).
  List<Transaction> legsOf(Transaction t) => t.transferId == null
      ? <Transaction>[t]
      : <Transaction>[
          for (final Transaction o in transactions)
            if (o.transferId == t.transferId) o,
        ];
}
