import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/features/obligations/domain/failures/obligation_failures.dart';
import 'package:nexo/features/obligations/domain/repositories/obligation_repository.dart';
import 'package:nexo/features/obligations/domain/services/obligation_schedule.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/repositories/finance_repository.dart';
import 'package:nexo/shared/domain/result.dart';

/// Obligaciones en memoria, para el modo local y los tests. Sugiere el pago
/// con las mismas reglas que `household_obligations`: sale dinero, de la
/// misma cuenta si la tiene, ±10 días del vencimiento, ±10 % del valor y sin
/// pagar ya otra obligación.
class InMemoryObligationRepository implements ObligationRepository {
  InMemoryObligationRepository({required this._finance});

  final FinanceRepository _finance;
  final Map<String, _Stored> _obligations = <String, _Stored>{};
  final Set<String> _usedTransactions = <String>{};
  int _ids = 0;

  @override
  Future<Result<List<Obligation>>> obligations() async {
    final List<Transaction> all = switch (await _finance.transactions()) {
      Ok<List<Transaction>>(:final List<Transaction> value) => value,
      Err<List<Transaction>>() => const <Transaction>[],
    };
    final List<Obligation> list = <Obligation>[
      for (final _Stored s in _obligations.values)
        if (!s.archived) _toObligation(s, transactions: all),
    ]..sort((Obligation a, Obligation b) => a.nextDue.compareTo(b.nextDue));
    return Ok<List<Obligation>>(list);
  }

  Obligation _toObligation(
    _Stored s, {
    required List<Transaction> transactions,
  }) {
    final DateTime next = obligationDue(
      s.draft.firstDue,
      frequency: s.draft.frequency,
      n: s.periodsDone,
    );
    final List<Transaction> candidates = <Transaction>[
      for (final Transaction t in transactions)
        if (t.status == TransactionStatus.posted &&
            t.direction == TransactionDirection.outgoing &&
            (t.type == TransactionType.expense ||
                t.type == TransactionType.transfer) &&
            (s.draft.accountId == null || t.accountId == s.draft.accountId) &&
            t.occurredOn.difference(next).inDays.abs() <= 10 &&
            t.amount.minor >= s.draft.amount.minor * 0.9 &&
            t.amount.minor <= s.draft.amount.minor * 1.1 &&
            !_usedTransactions.contains(t.id))
          t,
    ];
    candidates.sort((Transaction a, Transaction b) {
      final int byAmount = (a.amount.minor - s.draft.amount.minor)
          .abs()
          .compareTo((b.amount.minor - s.draft.amount.minor).abs());
      return byAmount != 0
          ? byAmount
          : a.occurredOn
                .difference(next)
                .inDays
                .abs()
                .compareTo(b.occurredOn.difference(next).inDays.abs());
    });
    final Transaction? best = candidates.firstOrNull;
    return Obligation(
      id: s.id,
      name: s.draft.name,
      amount: s.draft.amount,
      category: s.draft.category,
      frequency: s.draft.frequency,
      firstDue: s.draft.firstDue,
      nextDue: next,
      accountId: s.draft.accountId,
      lastPaidOn: s.lastPaidOn,
      suggestion: best == null
          ? null
          : ObligationSuggestion(
              transactionId: best.id,
              description: best.description,
              amount: best.amount,
              occurredOn: best.occurredOn,
            ),
    );
  }

  @override
  Future<Result<String>> save(ObligationDraft draft) async {
    final String? id = draft.id;
    if (id == null) {
      final String newId = 'obligation-${++_ids}';
      _obligations[newId] = _Stored(id: newId, draft: draft);
      return Ok<String>(newId);
    }
    final _Stored? current = _obligations[id];
    if (current == null || current.archived) {
      return const Err<String>(ObligationNotFoundFailure());
    }
    final bool sameSchedule =
        current.draft.firstDue == draft.firstDue &&
        current.draft.frequency == draft.frequency;
    current
      ..draft = draft
      ..periodsDone = sameSchedule ? current.periodsDone : 0;
    return Ok<String>(id);
  }

  @override
  Future<Result<void>> archive(String obligationId) async {
    final _Stored? s = _obligations[obligationId];
    if (s == null || s.archived) {
      return const Err<void>(ObligationNotFoundFailure());
    }
    s.archived = true;
    return ok;
  }

  @override
  Future<Result<void>> pay({
    required String obligationId,
    String? transactionId,
  }) async {
    final _Stored? s = _obligations[obligationId];
    if (s == null || s.archived) {
      return const Err<void>(ObligationNotFoundFailure());
    }
    if (transactionId != null) {
      if (!_usedTransactions.add(transactionId)) {
        return const Err<void>(NotPayableFailure());
      }
    }
    s
      ..lastPaidOn = obligationDue(
        s.draft.firstDue,
        frequency: s.draft.frequency,
        n: s.periodsDone,
      )
      ..periodsDone += 1
      ..archived = s.draft.frequency == ObligationFrequency.once;
    return ok;
  }
}

class _Stored {
  _Stored({required this.id, required this.draft});

  final String id;
  ObligationDraft draft;
  int periodsDone = 0;
  DateTime? lastPaidOn;
  bool archived = false;
}
