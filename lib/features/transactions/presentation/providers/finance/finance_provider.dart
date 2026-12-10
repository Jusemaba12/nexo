import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/features/household/domain/entities/household.dart';
import 'package:nexo/features/household/presentation/providers/household/household_provider.dart';
import 'package:nexo/features/transactions/application/use_cases/annotate_transaction_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/convert_to_transfer_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/create_account_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/create_manual_transaction_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/create_transfer_from_many_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/create_transfer_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/delete_transaction_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/edit_transaction_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/read_finance_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/record_balance_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/reverse_transaction_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/set_account_digits_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/set_credit_limit_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/split_transaction_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/update_account_use_case.dart';
import 'package:nexo/features/transactions/domain/entities/account_share.dart';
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

  /// Registra un movimiento a mano; con [shares], lo divide entre esas
  /// cuentas (ADR-026). Si la división falla, el movimiento queda en
  /// [ManualTransactionDraft.accountId] y, con la misma clave, se puede
  /// reintentar sin duplicarlo.
  Future<Result<void>> addTransaction({
    required ManualTransactionDraft draft,
    required String idempotencyKey,
    List<AccountShare>? shares,
  }) async {
    final Result<String> created = await ref
        .read(createManualTransactionUseCaseProvider)
        .call(draft: draft, idempotencyKey: idempotencyKey);
    if (shares == null) return _reloadIfOk(created);
    final Transaction? tx = switch (created) {
      Ok<String>(:final String value) => await _created(value),
      Err<String>() => null,
    };
    if (tx == null) return _reloadIfOk(created);
    return _reloadIfOk(
      await ref
          .read(splitTransactionUseCaseProvider)
          .call(
            transaction: tx,
            total: draft.amount,
            shares: shares,
            idempotencyKey: '$idempotencyKey:split',
          ),
    );
  }

  /// El movimiento recién creado, leído del servidor.
  Future<Transaction?> _created(String id) async {
    final Result<List<Transaction>> all = await ref
        .read(readFinanceUseCaseProvider)
        .transactions();
    return switch (all) {
      Ok<List<Transaction>>(:final List<Transaction> value) =>
        value.where((Transaction t) => t.id == id).firstOrNull,
      Err<List<Transaction>>() => null,
    };
  }

  /// En un movimiento dividido, la categoría y la nota van a todas sus
  /// partes.
  Future<Result<void>> annotate({
    required Transaction transaction,
    required TransactionCategory? category,
    required String note,
  }) async {
    final List<Transaction> parts =
        state.value?.partsOf(transaction) ?? <Transaction>[transaction];
    Result<void> result = ok;
    for (final Transaction part in parts) {
      result = await ref
          .read(annotateTransactionUseCaseProvider)
          .call(transaction: part, category: category, note: note);
      if (!result.isOk) break;
    }
    return _reloadIfOk(result);
  }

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

  Future<Result<void>> delete(Transaction transaction) async => _reloadIfOk(
    await ref.read(deleteTransactionUseCaseProvider).call(transaction),
  );

  Future<Result<void>> split({
    required Transaction transaction,
    required Money total,
    required List<AccountShare> shares,
    required String idempotencyKey,
  }) async => _reloadIfOk(
    await ref
        .read(splitTransactionUseCaseProvider)
        .call(
          transaction: transaction,
          total: total,
          shares: shares,
          idempotencyKey: idempotencyKey,
        ),
  );

  Future<Result<void>> addTransferFromMany({
    required List<AccountShare> sources,
    required String toAccountId,
    required DateTime occurredOn,
    required String description,
    required String note,
    required String idempotencyKey,
  }) async => _reloadIfOk(
    await ref
        .read(createTransferFromManyUseCaseProvider)
        .call(
          sources: sources,
          toAccountId: toAccountId,
          occurredOn: occurredOn,
          description: description,
          note: note,
          idempotencyKey: idempotencyKey,
        ),
  );
}
