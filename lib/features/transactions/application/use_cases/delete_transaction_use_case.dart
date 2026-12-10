import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/features/transactions/domain/repositories/finance_repository.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'delete_transaction_use_case.g.dart';

/// Elimina un movimiento (ADR-026): deja de contar en saldos, presupuestos y
/// estadísticas y sale del historial, con todo su grupo (las puntas de una
/// transferencia, las partes de uno dividido). No se borra: queda auditado
/// y lo del banco no vuelve a entrar. Lo de un préstamo se corrige desde el
/// préstamo.
class DeleteTransactionUseCase {
  const DeleteTransactionUseCase({required this._repository});

  final FinanceRepository _repository;

  Future<Result<void>> call(Transaction transaction) => transaction.canDelete
      ? _repository.delete(transaction.id)
      : Future<Result<void>>.value(const Err<void>(LoanMovementFailure()));
}

@Riverpod(keepAlive: true)
DeleteTransactionUseCase deleteTransactionUseCase(Ref ref) =>
    DeleteTransactionUseCase(repository: ref.watch(financeRepositoryProvider));
