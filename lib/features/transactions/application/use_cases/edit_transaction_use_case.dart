import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/features/transactions/domain/repositories/finance_repository.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'edit_transaction_use_case.g.dart';

/// Corrige un ingreso o gasto en su sitio (ADR-022). No crea otro
/// movimiento: el saldo de la cuenta anterior y el de la nueva, los
/// presupuestos y las estadísticas se recalculan al volver a leer.
///
/// Los que llegaron del banco solo cambian de cuenta: se les envía su
/// propio valor, fecha y descripción.
class EditTransactionUseCase {
  const EditTransactionUseCase({required this._repository});

  final FinanceRepository _repository;

  Future<Result<void>> call({
    required Transaction transaction,
    required String accountId,
    required Money amount,
    required DateTime occurredOn,
    required String description,
  }) {
    if (!transaction.canEdit) {
      return Future<Result<void>>.value(const Err<void>(NotEditableFailure()));
    }
    final bool details = transaction.canEditDetails;
    if (details && !amount.isPositive) {
      return Future<Result<void>>.value(
        const Err<void>(InvalidAmountFailure()),
      );
    }
    return _repository.editTransaction(
      transactionId: transaction.id,
      accountId: accountId,
      amount: details ? amount : transaction.amount,
      occurredOn: details ? occurredOn : transaction.occurredOn,
      description: details ? description : transaction.description,
    );
  }
}

@Riverpod(keepAlive: true)
EditTransactionUseCase editTransactionUseCase(Ref ref) =>
    EditTransactionUseCase(repository: ref.watch(financeRepositoryProvider));
