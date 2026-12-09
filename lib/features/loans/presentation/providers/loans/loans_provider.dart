import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/features/household/domain/entities/household.dart';
import 'package:nexo/features/household/presentation/providers/household/household_provider.dart';
import 'package:nexo/features/loans/application/use_cases/loans_use_case.dart';
import 'package:nexo/features/loans/domain/entities/loan.dart';
import 'package:nexo/features/loans/domain/entities/loan_draft.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'loans_provider.g.dart';

/// Préstamos del hogar; nulo sin hogar. Cada acción que mueve dinero vuelve
/// a leer los préstamos y las finanzas (cambian los saldos).
@Riverpod(keepAlive: true)
class LoansController extends _$LoansController {
  @override
  Future<LoansOverview?> build() async {
    ref.watch(sessionChangesProvider);
    final Household? household = await ref.watch(
      householdControllerProvider.future,
    );
    if (household == null) return null;
    return (await ref.watch(loansUseCaseProvider).overview()).getOrThrow();
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<Result<T>> _reload<T>(
    Future<Result<T>> action, {
    bool money = true,
  }) async {
    final Result<T> result = await action;
    if (result.isOk) {
      ref.invalidateSelf();
      if (money) await ref.read(financeControllerProvider.notifier).refresh();
    }
    return result;
  }

  Future<Result<String>> create({
    required LoanDraft draft,
    required String idempotencyKey,
  }) => _reload(
    ref
        .read(loansUseCaseProvider)
        .create(draft: draft, idempotencyKey: idempotencyKey),
  );

  Future<Result<void>> recordRepayment({
    required RepaymentDraft draft,
    required Loan loan,
    required String idempotencyKey,
  }) => _reload(
    ref
        .read(loansUseCaseProvider)
        .recordRepayment(
          draft: draft,
          loan: loan,
          idempotencyKey: idempotencyKey,
        ),
  );

  Future<Result<void>> recordRepaymentsFromIncome({
    required Transaction income,
    required List<({Loan loan, Money amount})> shares,
    required String idempotencyKey,
  }) => _reload(
    ref
        .read(loansUseCaseProvider)
        .recordRepaymentsFromIncome(
          income: income,
          shares: shares,
          idempotencyKey: idempotencyKey,
        ),
  );

  Future<Result<void>> reverseRepayment(LoanEvent event) =>
      _reload(ref.read(loansUseCaseProvider).reverseRepayment(event));

  Future<Result<void>> edit({
    required Loan loan,
    required String borrower,
    required DateTime? dueOn,
    required String description,
    required String notes,
    String? sourceAccountId,
  }) => _reload(
    ref
        .read(loansUseCaseProvider)
        .update(
          loan: loan,
          borrower: borrower,
          dueOn: dueOn,
          description: description,
          notes: notes,
          sourceAccountId: sourceAccountId,
        ),
    // El saldo solo cambia si el dinero sale de otra cuenta.
    money: sourceAccountId != null && sourceAccountId != loan.sourceAccountId,
  );

  Future<Result<void>> cancel(Loan loan) =>
      _reload(ref.read(loansUseCaseProvider).cancel(loan));
}
