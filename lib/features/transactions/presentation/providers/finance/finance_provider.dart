import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/features/household/domain/entities/household.dart';
import 'package:nexo/features/household/presentation/providers/household/household_provider.dart';
import 'package:nexo/features/transactions/application/use_cases/annotate_transaction_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/convert_to_transfer_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/create_account_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/create_manual_transaction_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/create_transfer_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/edit_transaction_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/read_finance_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/record_balance_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/reverse_transaction_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/set_account_digits_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/set_credit_limit_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/update_account_use_case.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/domain/entities/manual_transaction_draft.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_state.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'finance_provider.g.dart';

/// Finanzas del hogar con sesión. Cada cambio vuelve a leer el resumen y los
/// movimientos del servidor, que es quien calcula las cifras. Al volver a la
/// app también, porque los correos del banco llegan mientras está cerrada.
@Riverpod(keepAlive: true)
class FinanceController extends _$FinanceController {
  @override
  Future<FinanceState> build() async {
    ref.watch(sessionChangesProvider);
    final AppLifecycleListener lifecycle = AppLifecycleListener(
      onResume: ref.invalidateSelf,
    );
    ref.onDispose(lifecycle.dispose);
    final Household? household = await ref.watch(
      householdControllerProvider.future,
    );
    if (household == null) {
      return FinanceState(
        snapshot: FinancialSnapshot.empty(today: ref.read(clockProvider)()),
        transactions: const <Transaction>[],
      );
    }
    final ReadFinanceUseCase read = ref.watch(readFinanceUseCaseProvider);
    final Result<FinancialSnapshot> snapshot = await read.snapshot();
    final Result<List<Transaction>> transactions = await read.transactions();
    return FinanceState(
      snapshot: snapshot.getOrThrow(),
      transactions: transactions.getOrThrow(),
    );
  }

  /// Vuelve a leer todo (deslizar para actualizar).
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<Result<void>> _reloadIfOk(Result<void> result) async {
    if (result.isOk) await refresh();
    return result;
  }

  Future<Result<void>> createAccount({
    required String name,
    required String institution,
    required AccountKind kind,
    required Money balance,
    required AccountCategory category,
    required String categoryLabel,
    Money? creditLimit,
  }) async => _reloadIfOk(
    await ref
        .read(createAccountUseCaseProvider)
        .call(
          name: name,
          institution: institution,
          kind: kind,
          balance: balance,
          category: category,
          categoryLabel: categoryLabel,
          creditLimit: creditLimit,
        ),
  );

  Future<Result<void>> updateAccount({
    required String accountId,
    required String name,
    required String institution,
    required AccountCategory category,
    required String categoryLabel,
  }) async => _reloadIfOk(
    await ref
        .read(updateAccountUseCaseProvider)
        .call(
          accountId: accountId,
          name: name,
          institution: institution,
          category: category,
          categoryLabel: categoryLabel,
        ),
  );

  Future<Result<void>> setCreditLimit({
    required String accountId,
    required Money? limit,
  }) async => _reloadIfOk(
    await ref
        .read(setCreditLimitUseCaseProvider)
        .call(accountId: accountId, limit: limit),
  );

  Future<Result<void>> addTransfer({
    required String fromAccountId,
    required String toAccountId,
    required Money amount,
    required DateTime occurredOn,
    required String description,
    required String note,
    required String idempotencyKey,
  }) async => _reloadIfOk(
    await ref
        .read(createTransferUseCaseProvider)
        .call(
          fromAccountId: fromAccountId,
          toAccountId: toAccountId,
          amount: amount,
          occurredOn: occurredOn,
          description: description,
          note: note,
          idempotencyKey: idempotencyKey,
        ),
  );

  Future<Result<void>> recordBalance({
    required String accountId,
    required Money balance,
    DateTime? asOf,
  }) async => _reloadIfOk(
    await ref
        .read(recordBalanceUseCaseProvider)
        .call(accountId: accountId, balance: balance, asOf: asOf),
  );

  Future<Result<void>> addTransaction({
    required ManualTransactionDraft draft,
    required String idempotencyKey,
  }) async => _reloadIfOk(
    await ref
        .read(createManualTransactionUseCaseProvider)
        .call(draft: draft, idempotencyKey: idempotencyKey),
  );

  Future<Result<void>> annotate({
    required Transaction transaction,
    required TransactionCategory? category,
    required String note,
  }) async => _reloadIfOk(
    await ref
        .read(annotateTransactionUseCaseProvider)
        .call(transaction: transaction, category: category, note: note),
  );

  Future<Result<void>> setAccountDigits({
    required String accountId,
    required String text,
  }) async => _reloadIfOk(
    await ref
        .read(setAccountDigitsUseCaseProvider)
        .call(accountId: accountId, text: text),
  );

  Future<Result<void>> setGmfExempt({
    required String accountId,
    required bool exempt,
  }) async => _reloadIfOk(
    await ref
        .read(financeRepositoryProvider)
        .setGmfExempt(accountId: accountId, exempt: exempt),
  );

  Future<Result<void>> convertToTransfer({
    required Transaction transaction,
    required String otherAccountId,
  }) async => _reloadIfOk(
    await ref
        .read(convertToTransferUseCaseProvider)
        .call(transaction: transaction, otherAccountId: otherAccountId),
  );

  Future<Result<void>> editTransaction({
    required Transaction transaction,
    required String accountId,
    required Money amount,
    required DateTime occurredOn,
    required String description,
  }) async => _reloadIfOk(
    await ref
        .read(editTransactionUseCaseProvider)
        .call(
          transaction: transaction,
          accountId: accountId,
          amount: amount,
          occurredOn: occurredOn,
          description: description,
        ),
  );

  Future<Result<void>> reverse(Transaction transaction) async => _reloadIfOk(
    await ref.read(reverseTransactionUseCaseProvider).call(transaction),
  );
}
