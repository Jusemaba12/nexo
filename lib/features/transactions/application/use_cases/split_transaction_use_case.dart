import 'package:nexo/features/transactions/domain/entities/account_share.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/features/transactions/domain/repositories/finance_repository.dart';
import 'package:nexo/features/transactions/domain/services/account_shares.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'split_transaction_use_case.g.dart';

/// Divide un ingreso o gasto entre cuentas, o cambia su división (ADR-026):
/// cada cuenta pone su parte, y las partes suman exactamente [total] (el
/// valor del movimiento; si ya está dividido, la suma de sus partes).
class SplitTransactionUseCase {
  const SplitTransactionUseCase({required this._repository});

  final FinanceRepository _repository;

  Future<Result<void>> call({
    required Transaction transaction,
    required Money total,
    required List<AccountShare> shares,
    required String idempotencyKey,
  }) {
    final Failure? invalid = !transaction.canSplit
        ? const NotSplittableFailure()
        : sharesFailure(shares, total: total, minimum: 2);
    if (invalid != null) {
      return Future<Result<void>>.value(Err<void>(invalid));
    }
    return _repository.split(
      transactionId: transaction.id,
      shares: shares,
      idempotencyKey: idempotencyKey,
    );
  }
}

@Riverpod(keepAlive: true)
SplitTransactionUseCase splitTransactionUseCase(Ref ref) =>
    SplitTransactionUseCase(repository: ref.watch(financeRepositoryProvider));
