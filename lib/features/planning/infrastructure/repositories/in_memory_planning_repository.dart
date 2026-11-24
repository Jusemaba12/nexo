import 'package:nexo/features/goals/domain/entities/goal.dart';
import 'package:nexo/features/goals/domain/repositories/goal_repository.dart';
import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/features/obligations/domain/repositories/obligation_repository.dart';
import 'package:nexo/features/obligations/domain/services/obligation_schedule.dart';
import 'package:nexo/features/planning/domain/entities/available_money.dart';
import 'package:nexo/features/planning/domain/entities/expected_income.dart';
import 'package:nexo/features/planning/domain/failures/planning_failures.dart';
import 'package:nexo/features/planning/domain/repositories/planning_repository.dart';
import 'package:nexo/features/planning/domain/services/available_calculator.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/domain/repositories/finance_repository.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';

/// Disponible e ingresos en memoria, para el modo local y los tests. El
/// disponible sale de [computeAvailable] con las cuentas, los pagos fijos y
/// las metas de los otros repositorios.
class InMemoryPlanningRepository implements PlanningRepository {
  InMemoryPlanningRepository({
    required this._finance,
    required this._obligations,
    required this._goals,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final FinanceRepository _finance;
  final ObligationRepository _obligations;
  final GoalRepository _goals;
  final DateTime Function() _clock;
  final Map<String, _Stored> _incomes = <String, _Stored>{};
  final Set<String> _used = <String>{};
  int _ids = 0;

  @override
  Future<Result<AvailableMoney>> available() async {
    final List<FinancialAccount> accounts = switch (await _finance.snapshot()) {
      Ok<FinancialSnapshot>(:final FinancialSnapshot value) => value.accounts,
      Err<FinancialSnapshot>() => const <FinancialAccount>[],
    };
    final List<Obligation> obligations = switch (await _obligations
        .obligations()) {
      Ok<List<Obligation>>(:final List<Obligation> value) => value,
      Err<List<Obligation>>() => const <Obligation>[],
    };
    final List<Goal> goals = switch (await _goals.goals()) {
      Ok<List<Goal>>(:final List<Goal> value) => value,
      Err<List<Goal>>() => const <Goal>[],
    };
    final List<ExpectedIncome> incomes = switch (await this.incomes()) {
      Ok<List<ExpectedIncome>>(:final List<ExpectedIncome> value) => value,
      Err<List<ExpectedIncome>>() => const <ExpectedIncome>[],
    };
    return Ok<AvailableMoney>(
      computeAvailable(
        today: _clock(),
        accounts: accounts,
        obligations: obligations,
        incomes: incomes,
        reserved: goals.fold(
          const Money.zero(currency: Currency.cop),
          (Money total, Goal g) => total + g.saved,
        ),
      ),
    );
  }

  @override
  Future<Result<List<ExpectedIncome>>> incomes() async {
    final List<ExpectedIncome> list =
        <ExpectedIncome>[
          for (final _Stored s in _incomes.values)
            if (!s.archived)
              ExpectedIncome(
                id: s.id,
                name: s.draft.name,
                amount: s.draft.amount,
                frequency: s.draft.frequency,
                firstDate: s.draft.firstDate,
                nextDate: obligationDue(
                  s.draft.firstDate,
                  frequency: s.draft.frequency,
                  n: s.periodsDone,
                ),
                accountId: s.draft.accountId,
              ),
        ]..sort(
          (ExpectedIncome a, ExpectedIncome b) =>
              a.nextDate.compareTo(b.nextDate),
        );
    return Ok<List<ExpectedIncome>>(list);
  }

  @override
  Future<Result<String>> saveIncome(ExpectedIncomeDraft draft) async {
    final String? id = draft.id;
    if (id == null) {
      final String newId = 'income-${++_ids}';
      _incomes[newId] = _Stored(id: newId, draft: draft);
      return Ok<String>(newId);
    }
    final _Stored? s = _incomes[id];
    if (s == null || s.archived) {
      return const Err<String>(IncomeNotFoundFailure());
    }
    final bool same =
        s.draft.firstDate == draft.firstDate &&
        s.draft.frequency == draft.frequency;
    s
      ..draft = draft
      ..periodsDone = same ? s.periodsDone : 0;
    return Ok<String>(id);
  }

  @override
  Future<Result<void>> archiveIncome(String incomeId) async {
    final _Stored? s = _incomes[incomeId];
    if (s == null || s.archived) {
      return const Err<void>(IncomeNotFoundFailure());
    }
    s.archived = true;
    return ok;
  }

  @override
  Future<Result<void>> receiveIncome({
    required String incomeId,
    String? transactionId,
  }) async {
    final _Stored? s = _incomes[incomeId];
    if (s == null || s.archived) {
      return const Err<void>(IncomeNotFoundFailure());
    }
    if (transactionId != null && !_used.add(transactionId)) {
      return const Err<void>(NotReceivableFailure());
    }
    s
      ..periodsDone += 1
      ..archived = s.draft.frequency == ObligationFrequency.once;
    return ok;
  }
}

class _Stored {
  _Stored({required this.id, required this.draft});

  final String id;
  ExpectedIncomeDraft draft;
  int periodsDone = 0;
  bool archived = false;
}
