import 'package:nexo/features/goals/domain/entities/goal.dart';
import 'package:nexo/features/goals/domain/repositories/goal_repository.dart';
import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/features/obligations/domain/repositories/obligation_repository.dart';
import 'package:nexo/features/obligations/domain/services/obligation_schedule.dart';
import 'package:nexo/features/planning/domain/entities/available_money.dart';
import 'package:nexo/features/planning/domain/entities/distribution.dart';
import 'package:nexo/features/planning/domain/entities/expected_income.dart';
import 'package:nexo/features/planning/domain/failures/planning_failures.dart';
import 'package:nexo/features/planning/domain/repositories/planning_repository.dart';
import 'package:nexo/features/planning/domain/services/available_calculator.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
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
        goalsSaved: goals.fold(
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
    if (transactionId != null) await prepareDistribution(transactionId);
    return ok;
  }

  // Reparto, versión sencilla: pagos fijos, metas (el fondo de emergencias
  // sin fecha, 10 %) y el resto flexible. El de referencia es el del
  // servidor (`prepare_distribution`), que también cuenta presupuestos y un
  // monto libre por miembro.
  final Map<String, _Distribution> _distributions = <String, _Distribution>{};

  @override
  Future<Result<List<Distribution>>> distributions() async =>
      Ok<List<Distribution>>(<Distribution>[
        for (final _Distribution d in _distributions.values)
          if (d.status == DistributionStatus.proposed) d.toEntity(),
        for (final _Distribution d in _distributions.values)
          if (d.status != DistributionStatus.proposed) d.toEntity(),
      ]);

  @override
  Future<Result<String>> prepareDistribution(String transactionId) async {
    final _Distribution? existing = _distributions.values
        .where((_Distribution d) => d.transaction.id == transactionId)
        .firstOrNull;
    if (existing != null) return Ok<String>(existing.id);
    final List<Transaction> all = switch (await _finance.transactions()) {
      Ok<List<Transaction>>(:final List<Transaction> value) => value,
      Err<List<Transaction>>() => const <Transaction>[],
    };
    final Transaction? tx = all
        .where((Transaction t) => t.id == transactionId)
        .firstOrNull;
    if (tx == null ||
        tx.status != TransactionStatus.posted ||
        tx.type != TransactionType.income) {
      return const Err<String>(NotDistributableFailure());
    }
    final AvailableMoney m = (await available()).valueOrNull!;
    final List<Goal> goals = (await _goals.goals()).valueOrNull ?? <Goal>[];
    int remaining = tx.amount.minor;
    int reservable = m.available.minor < 0 ? 0 : m.available.minor;
    final List<_Line> lines = <_Line>[];
    int take(int wanted) {
      final int amount = <int>[
        wanted,
        remaining,
      ].reduce((int a, int b) => a < b ? a : b);
      remaining -= amount;
      return amount;
    }

    final int obligations = take(m.committed.minor);
    if (obligations > 0) {
      lines.add(
        _Line(
          kind: DistributionKind.obligations,
          amount: obligations,
          basis: m.committed.minor,
          basisDate: m.horizonEnd,
        ),
      );
    }
    final List<Goal> pending =
        <Goal>[
          for (final Goal g in goals)
            if (!g.isAchieved) g,
        ]..sort(
          (Goal a, Goal b) => a.kind == GoalKind.emergency
              ? -1
              : (b.kind == GoalKind.emergency ? 1 : 0),
        );
    for (final Goal g in pending) {
      final int wanted =
          g.monthlyNeeded?.minor ??
          (g.kind == GoalKind.emergency ? (tx.amount.minor * 0.10).round() : 0);
      final int cap = <int>[
        wanted,
        reservable,
        g.remaining.minor,
      ].reduce((int a, int b) => a < b ? a : b);
      final int amount = take(cap);
      if (amount > 0) {
        reservable -= amount;
        lines.add(
          _Line(
            kind: DistributionKind.goal,
            amount: amount,
            goalId: g.id,
            goalName: g.name,
            basis: g.monthlyNeeded?.minor,
          ),
        );
      }
    }
    if (remaining > 0) {
      lines.add(_Line(kind: DistributionKind.flexible, amount: remaining));
    }
    final String id = 'distribution-${++_ids}';
    _distributions[id] = _Distribution(id: id, transaction: tx, lines: lines);
    return Ok<String>(id);
  }

  @override
  Future<Result<void>> approveDistribution({
    required String distributionId,
    required Map<String, Money> amounts,
  }) async {
    final _Distribution? d = _distributions[distributionId];
    if (d == null) return const Err<void>(DistributionNotFoundFailure());
    if (d.status != DistributionStatus.proposed) {
      return const Err<void>(DistributionNotPendingFailure());
    }
    final List<_Line> edited = <_Line>[
      for (final _Line l in d.lines)
        l.copyWith(amount: amounts[l.id]?.minor ?? l.amount),
    ];
    final int total = edited.fold(0, (int s, _Line l) => s + l.amount);
    if (total > d.transaction.amount.minor) {
      return const Err<void>(OverIncomeFailure());
    }
    final int reserving = edited
        .where((_Line l) => l.kind.reserves)
        .fold(0, (int s, _Line l) => s + l.amount);
    final int free = (await available()).valueOrNull!.available.minor;
    if (reserving > (free < 0 ? 0 : free)) {
      return const Err<void>(OverAvailableFailure());
    }
    for (final _Line l in edited) {
      final String? goalId = l.goalId;
      if (l.kind == DistributionKind.goal && goalId != null && l.amount > 0) {
        await _goals.contribute(
          goalId: goalId,
          amount: Money(minor: l.amount, currency: Currency.cop),
          note: 'Reparto',
        );
      }
    }
    d
      ..lines = edited
      ..status = DistributionStatus.approved
      ..decidedAt = _clock();
    return ok;
  }

  @override
  Future<Result<void>> rejectDistribution(String distributionId) async {
    final _Distribution? d = _distributions[distributionId];
    if (d == null || d.status != DistributionStatus.proposed) {
      return const Err<void>(DistributionNotPendingFailure());
    }
    d
      ..status = DistributionStatus.rejected
      ..decidedAt = _clock();
    return ok;
  }

  @override
  Future<Result<List<Reservation>>> reservations() async =>
      const Ok<List<Reservation>>(<Reservation>[]);

  @override
  Future<Result<void>> releaseReservation(String reservationId) async =>
      const Err<void>(ReservationNotFoundFailure());
}

int _lineIds = 0;

class _Line {
  _Line({
    required this.kind,
    required this.amount,
    this.goalId,
    this.goalName,
    this.basis,
    this.basisDate,
    String? id,
  }) : id = id ?? 'line-${++_lineIds}';

  final String id;
  final DistributionKind kind;
  final int amount;
  final String? goalId;
  final String? goalName;
  final int? basis;
  final DateTime? basisDate;

  _Line copyWith({required int amount}) => _Line(
    id: id,
    kind: kind,
    amount: amount,
    goalId: goalId,
    goalName: goalName,
    basis: basis,
    basisDate: basisDate,
  );
}

class _Distribution {
  _Distribution({
    required this.id,
    required this.transaction,
    required this.lines,
  });

  final String id;
  final Transaction transaction;
  List<_Line> lines;
  DistributionStatus status = DistributionStatus.proposed;
  DateTime? decidedAt;

  Distribution toEntity() => Distribution(
    id: id,
    transactionId: transaction.id,
    income: transaction.amount,
    status: status,
    description: transaction.description,
    occurredOn: transaction.occurredOn,
    decidedAt: decidedAt,
    lines: <DistributionLine>[
      for (final _Line l in lines)
        DistributionLine(
          id: l.id,
          kind: l.kind,
          amount: Money(minor: l.amount, currency: Currency.cop),
          goalName: l.goalName,
          basis: l.basis == null
              ? null
              : Money(minor: l.basis!, currency: Currency.cop),
          basisDate: l.basisDate,
        ),
    ],
  );
}

class _Stored {
  _Stored({required this.id, required this.draft});

  final String id;
  ExpectedIncomeDraft draft;
  int periodsDone = 0;
  bool archived = false;
}
