import 'package:nexo/features/loans/domain/entities/loan.dart';
import 'package:nexo/features/loans/domain/entities/loan_draft.dart';
import 'package:nexo/features/loans/domain/failures/loan_failures.dart';
import 'package:nexo/features/loans/domain/repositories/loans_repository.dart';
import 'package:nexo/features/loans/domain/services/loan_rules.dart';
import 'package:nexo/features/loans/infrastructure/di/loans_providers.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'loans_use_case.g.dart';

/// Registrar, abonar, corregir y consultar préstamos. Valida antes de ir al
/// servidor, que vuelve a validar (ADR-019).
class LoansUseCase {
  const LoansUseCase({required this._repository, required this._clock});

  final LoansRepository _repository;
  final DateTime Function() _clock;

  DateTime get _today {
    final DateTime now = _clock();
    return DateTime(now.year, now.month, now.day);
  }

  Future<Result<LoansOverview>> overview() => _repository.overview();

  Result<void>? _invalidTexts({
    required String description,
    required String notes,
  }) =>
      description.trim().length > loanDescriptionMaxLength ||
          notes.trim().length > loanNotesMaxLength
      ? const Err<void>(InvalidLoanTextFailure())
      : null;

  Future<Result<String>> create({
    required LoanDraft draft,
    required String idempotencyKey,
  }) {
    final Failure? invalid = !isValidBorrower(draft.borrower)
        ? const InvalidBorrowerFailure()
        : !draft.amount.isPositive
        ? const InvalidAmountFailure()
        : draft.fromTransactionId == null && draft.lentOn.isAfter(_today)
        ? const InvalidDateFailure()
        : draft.dueOn != null &&
              draft.fromTransactionId == null &&
              draft.dueOn!.isBefore(draft.lentOn)
        ? const InvalidDueDateFailure()
        : switch (_invalidTexts(
            description: draft.description,
            notes: draft.notes,
          )) {
            Err<void>(:final Failure failure) => failure,
            _ => null,
          };
    if (invalid != null) {
      return Future<Result<String>>.value(Err<String>(invalid));
    }
    return _repository.create(draft: draft, idempotencyKey: idempotencyKey);
  }

  /// No se abona más de lo que falta del préstamo.
  Future<Result<void>> recordRepayment({
    required RepaymentDraft draft,
    required Loan loan,
    required String idempotencyKey,
  }) {
    final Failure? invalid = !loan.status.isOpen
        ? const LoanNotActiveFailure()
        : !draft.amount.isPositive
        ? const InvalidAmountFailure()
        : draft.amount > loan.pending
        ? const OverPendingFailure()
        : draft.fromTransactionId == null &&
              draft.accountId != loan.sourceAccountId
        ? const NotSourceAccountFailure()
        : draft.fromTransactionId == null &&
              (draft.receivedOn.isAfter(_today) ||
                  draft.receivedOn.isBefore(loan.lentOn))
        ? const InvalidDateFailure()
        : draft.description.trim().length > loanDescriptionMaxLength
        ? const InvalidLoanTextFailure()
        : null;
    if (invalid != null) return Future<Result<void>>.value(Err<void>(invalid));
    return _repository.recordRepayment(
      draft: draft,
      idempotencyKey: idempotencyKey,
    );
  }

  /// Reparte [income] entre préstamos abiertos: la suma tiene que ser el
  /// ingreso y ninguna parte pasa de lo que falta de su préstamo.
  Future<Result<void>> recordRepaymentsFromIncome({
    required Transaction income,
    required List<({Loan loan, Money amount})> shares,
    required String idempotencyKey,
  }) {
    final Money total = shares.fold(
      const Money.zero(currency: Currency.cop),
      (Money sum, ({Loan loan, Money amount}) s) => sum + s.amount,
    );
    final Failure? invalid =
        income.type != TransactionType.income ||
            income.status != TransactionStatus.posted
        ? const NotConvertibleFailure()
        : shares.isEmpty
        ? const AmountMismatchFailure()
        : shares.any((({Loan loan, Money amount}) s) => !s.loan.status.isOpen)
        ? const LoanNotActiveFailure()
        : shares.any((({Loan loan, Money amount}) s) => !s.amount.isPositive)
        ? const InvalidAmountFailure()
        : shares.any(
            (({Loan loan, Money amount}) s) => s.amount > s.loan.pending,
          )
        ? const OverPendingFailure()
        : total != income.amount
        ? const AmountMismatchFailure()
        : null;
    if (invalid != null) return Future<Result<void>>.value(Err<void>(invalid));
    return _repository.recordRepaymentsFromIncome(
      transactionId: income.id,
      shares: <RepaymentShare>[
        for (final ({Loan loan, Money amount}) s in shares)
          RepaymentShare(loanId: s.loan.id, amount: s.amount),
      ],
      idempotencyKey: idempotencyKey,
    );
  }

  Future<Result<void>> reverseRepayment(LoanEvent event) =>
      event.isReversibleRepayment
      ? _repository.reverseRepayment(eventId: event.id)
      : Future<Result<void>>.value(const Err<void>(NotReversibleFailure()));

  Future<Result<void>> update({
    required Loan loan,
    required String borrower,
    required DateTime? dueOn,
    required String description,
    required String notes,
    String? sourceAccountId,
  }) {
    final Failure? invalid = !isValidBorrower(borrower)
        ? const InvalidBorrowerFailure()
        : dueOn != null && dueOn.isBefore(loan.lentOn)
        ? const InvalidDueDateFailure()
        : switch (_invalidTexts(description: description, notes: notes)) {
            Err<void>(:final Failure failure) => failure,
            _ => null,
          };
    if (invalid != null) return Future<Result<void>>.value(Err<void>(invalid));
    return _repository.update(
      loanId: loan.id,
      borrower: borrower.trim(),
      dueOn: dueOn,
      description: description.trim(),
      notes: notes.trim(),
      sourceAccountId: sourceAccountId ?? loan.sourceAccountId,
    );
  }

  Future<Result<void>> cancel(Loan loan) => loan.canCancel
      ? _repository.cancel(loanId: loan.id)
      : Future<Result<void>>.value(
          Err<void>(
            loan.status.isOpen
                ? const HasRepaymentsFailure()
                : const LoanNotActiveFailure(),
          ),
        );
}

@Riverpod(keepAlive: true)
LoansUseCase loansUseCase(Ref ref) => LoansUseCase(
  repository: ref.watch(loansRepositoryProvider),
  clock: ref.watch(clockProvider),
);
