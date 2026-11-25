import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/repositories/finance_repository.dart';
import 'package:nexo/features/transactions/domain/services/account_order.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'read_finance_use_case.g.dart';

/// El resumen financiero y los movimientos del hogar. Las cuentas llegan
/// ordenadas por categoría (`sortAccounts`), igual en todas las listas.
class ReadFinanceUseCase {
  const ReadFinanceUseCase({required this._repository});

  final FinanceRepository _repository;

  Future<Result<FinancialSnapshot>> snapshot() async =>
      (await _repository.snapshot()).map(
        (FinancialSnapshot s) => s.withAccounts(sortAccounts(s.accounts)),
      );

  Future<Result<List<Transaction>>> transactions() =>
      _repository.transactions();
}

@Riverpod(keepAlive: true)
ReadFinanceUseCase readFinanceUseCase(Ref ref) =>
    ReadFinanceUseCase(repository: ref.watch(financeRepositoryProvider));
