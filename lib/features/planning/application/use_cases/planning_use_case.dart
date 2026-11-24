import 'package:nexo/features/obligations/domain/failures/obligation_failures.dart';
import 'package:nexo/features/planning/domain/entities/available_money.dart';
import 'package:nexo/features/planning/domain/entities/expected_income.dart';
import 'package:nexo/features/planning/domain/repositories/planning_repository.dart';
import 'package:nexo/features/planning/infrastructure/di/planning_providers.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'planning_use_case.g.dart';

/// Dinero disponible e ingresos esperados.
class PlanningUseCase {
  const PlanningUseCase({required this._repository});

  static const int maxNameLength = 60;

  final PlanningRepository _repository;

  Future<Result<AvailableMoney>> available() => _repository.available();

  Future<Result<List<ExpectedIncome>>> incomes() => _repository.incomes();

  Future<Result<String>> saveIncome(ExpectedIncomeDraft draft) {
    final String name = draft.name.trim();
    if (name.isEmpty || name.length > maxNameLength) {
      return Future<Result<String>>.value(
        const Err<String>(InvalidObligationNameFailure()),
      );
    }
    if (!draft.amount.isPositive) {
      return Future<Result<String>>.value(
        const Err<String>(InvalidAmountFailure()),
      );
    }
    return _repository.saveIncome(
      ExpectedIncomeDraft(
        id: draft.id,
        name: name,
        amount: draft.amount,
        frequency: draft.frequency,
        firstDate: draft.firstDate,
        accountId: draft.accountId,
      ),
    );
  }

  Future<Result<void>> archiveIncome(ExpectedIncome income) =>
      _repository.archiveIncome(income.id);

  Future<Result<void>> receiveIncome({
    required ExpectedIncome income,
    String? transactionId,
  }) => _repository.receiveIncome(
    incomeId: income.id,
    transactionId: transactionId,
  );
}

@Riverpod(keepAlive: true)
PlanningUseCase planningUseCase(Ref ref) =>
    PlanningUseCase(repository: ref.watch(planningRepositoryProvider));
