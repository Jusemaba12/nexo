import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/features/transactions/domain/repositories/finance_repository.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'convert_to_transfer_use_case.g.dart';

/// «Fue entre nuestras cuentas»: un ingreso o gasto que en realidad fue
/// mover plata entre cuentas del hogar (p. ej. de Nu a Bancolombia). El
/// original no se edita: se anula y queda una transferencia, que no es
/// ingreso ni gasto.
class ConvertToTransferUseCase {
  const ConvertToTransferUseCase({required this._repository});

  final FinanceRepository _repository;

  static bool canConvert(Transaction transaction) =>
      transaction.status == TransactionStatus.posted &&
      !transaction.isSplit &&
      (transaction.type == TransactionType.income ||
          transaction.type == TransactionType.expense);

  Future<Result<void>> call({
    required Transaction transaction,
    required String otherAccountId,
  }) {
    if (!canConvert(transaction)) {
      return Future<Result<void>>.value(
        const Err<void>(NotConvertibleFailure()),
      );
    }
    if (transaction.accountId == otherAccountId) {
      return Future<Result<void>>.value(const Err<void>(SameAccountFailure()));
    }
    return _repository.convertToTransfer(
      transactionId: transaction.id,
      otherAccountId: otherAccountId,
    );
  }
}

@Riverpod(keepAlive: true)
ConvertToTransferUseCase convertToTransferUseCase(Ref ref) =>
    ConvertToTransferUseCase(repository: ref.watch(financeRepositoryProvider));
