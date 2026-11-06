import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/features/transactions/domain/repositories/finance_repository.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'annotate_transaction_use_case.g.dart';

/// Cambia la categoría o la nota de un movimiento. Con una categoría, NEXO
/// aprende el comercio para los siguientes.
class AnnotateTransactionUseCase {
  const AnnotateTransactionUseCase({required this._repository});

  /// Igual que la columna `transaction_annotations.note`.
  static const int maxNoteLength = 500;

  final FinanceRepository _repository;

  Future<Result<void>> call({
    required Transaction transaction,
    required TransactionCategory? category,
    required String note,
  }) {
    final bool income = transaction.direction == TransactionDirection.incoming;
    // Una transferencia no es ingreso ni gasto: no lleva categoría.
    if (category != null &&
        (transaction.isTransfer || category.isIncome != income)) {
      return Future<Result<void>>.value(
        const Err<void>(InvalidCategoryFailure()),
      );
    }
    final String trimmed = note.trim();
    return _repository.annotate(
      transactionId: transaction.id,
      category: category,
      note: trimmed.length > maxNoteLength
          ? trimmed.substring(0, maxNoteLength)
          : trimmed,
    );
  }
}

@Riverpod(keepAlive: true)
AnnotateTransactionUseCase annotateTransactionUseCase(Ref ref) =>
    AnnotateTransactionUseCase(
      repository: ref.watch(financeRepositoryProvider),
    );
