import 'package:nexo/features/transactions/domain/repositories/finance_repository.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'record_balance_use_case.g.dart';

/// Confirma el saldo actual de una cuenta (el que muestra el banco). Desde
/// ahí se vuelve a calcular el saldo conciliado.
class RecordBalanceUseCase {
  const RecordBalanceUseCase({required this._repository});

  final FinanceRepository _repository;

  Future<Result<void>> call({
    required String accountId,
    required Money balance,
  }) => _repository.recordBalance(accountId: accountId, balance: balance);
}

@Riverpod(keepAlive: true)
RecordBalanceUseCase recordBalanceUseCase(Ref ref) =>
    RecordBalanceUseCase(repository: ref.watch(financeRepositoryProvider));
