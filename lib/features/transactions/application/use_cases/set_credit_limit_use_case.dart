import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/features/transactions/domain/repositories/finance_repository.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'set_credit_limit_use_case.g.dart';

/// Cambia el cupo de una tarjeta de crédito; nulo lo quita.
class SetCreditLimitUseCase {
  const SetCreditLimitUseCase({required this._repository});

  final FinanceRepository _repository;

  Future<Result<void>> call({
    required String accountId,
    required Money? limit,
  }) {
    if (limit != null && !limit.isPositive) {
      return Future<Result<void>>.value(
        const Err<void>(InvalidAmountFailure()),
      );
    }
    return _repository.setCreditLimit(accountId: accountId, limit: limit);
  }
}

@Riverpod(keepAlive: true)
SetCreditLimitUseCase setCreditLimitUseCase(Ref ref) =>
    SetCreditLimitUseCase(repository: ref.watch(financeRepositoryProvider));
