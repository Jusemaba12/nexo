import 'package:nexo/features/obligations/domain/failures/obligation_failures.dart';
import 'package:nexo/features/planning/domain/entities/available_money.dart';
import 'package:nexo/features/planning/domain/entities/distribution.dart';
import 'package:nexo/features/planning/domain/entities/expected_income.dart';
import 'package:nexo/features/planning/domain/failures/planning_failures.dart';
import 'package:nexo/features/planning/domain/repositories/planning_repository.dart';
import 'package:nexo/features/planning/infrastructure/di/planning_providers.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/shared/domain/money.dart';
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

  Future<Result<List<Distribution>>> distributions() =>
      _repository.distributions();

  Future<Result<String>> prepareDistribution(String transactionId) =>
      _repository.prepareDistribution(transactionId);

  /// Aprueba con las partidas editadas. La suma no puede pasar del ingreso
  /// (el servidor revisa además el disponible).
  Future<Result<void>> approveDistribution(Distribution distribution) {
    if (distribution.assigned.minor > distribution.income.minor) {
      return Future<Result<void>>.value(const Err<void>(OverIncomeFailure()));
    }
    return _repository.approveDistribution(
      distributionId: distribution.id,
      amounts: <String, Money>{
        for (final DistributionLine l in distribution.lines) l.id: l.amount,
      },
    );
  }

  Future<Result<void>> rejectDistribution(Distribution distribution) =>
      _repository.rejectDistribution(distribution.id);

  Future<Result<List<Reservation>>> reservations() =>
      _repository.reservations();

  Future<Result<void>> releaseReservation(Reservation reservation) =>
      _repository.releaseReservation(reservation.id);
}

@Riverpod(keepAlive: true)
PlanningUseCase planningUseCase(Ref ref) =>
    PlanningUseCase(repository: ref.watch(planningRepositoryProvider));
