import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/features/transactions/domain/repositories/finance_repository.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'reverse_transaction_use_case.g.dart';

/// Anula un movimiento registrado a mano. No se borra: queda como anulado y
/// deja de contar en el saldo.
class ReverseTransactionUseCase {
  const ReverseTransactionUseCase({required this._repository});

  final FinanceRepository _repository;

  Future<Result<void>> call(Transaction transaction) => transaction.canReverse
      ? _repository.reverse(transaction.id)
      : Future<Result<void>>.value(const Err<void>(NotReversibleFailure()));
}

@Riverpod(keepAlive: true)
ReverseTransactionUseCase reverseTransactionUseCase(Ref ref) =>
    ReverseTransactionUseCase(repository: ref.watch(financeRepositoryProvider));
