import 'package:nexo/features/transactions/domain/entities/account_share.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/domain/entities/manual_transaction_draft.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/domain/repositories/finance_repository.dart';
import 'package:nexo/features/transactions/infrastructure/mappers/finance_mapper.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/infrastructure/helpers/guard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Finanzas con las funciones de las migraciones `20261106000000_transactions`
/// y `20261107000000_cards_transfers`.
class SupabaseFinanceRepository implements FinanceRepository {
  const SupabaseFinanceRepository({required this._client});

  final SupabaseClient _client;

  static const String _tag = 'SupabaseFinanceRepository';

  Future<Object?> _rpc(String function, {Map<String, Object?>? params}) async {
    try {
      return await _client.rpc<Object?>(function, params: params);
    } on PostgrestException catch (error) {
      final Failure? failure = financeFailureFromMessage(error.message);
      if (failure != null) throw failure;
      rethrow;
    }
  }

  @override
  Future<Result<FinancialSnapshot>> snapshot() => guard<FinancialSnapshot>(
    tag: _tag,
    run: () async => snapshotFromJson(
      await _rpc('financial_snapshot') as Map<String, dynamic>,
    ),
  );

  @override
  Future<Result<List<Transaction>>> transactions() => guard<List<Transaction>>(
    tag: _tag,
    run: () async => <Transaction>[
      for (final Object? row
          in await _rpc('household_transactions') as List<Object?>)
        transactionFromJson(row! as Map<String, dynamic>),
    ],
  );

  @override
  Future<Result<void>> createAccount({
    required String name,
    required String institution,
    required AccountKind kind,
    required Money balance,
    required AccountCategory category,
    required String categoryLabel,
    Money? creditLimit,
  }) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'create_account',
      params: <String, Object?>{
        'p_name': name,
        'p_institution': institution,
        'p_kind': accountKindKey(kind),
        'p_balance_cents': balance.minor,
        'p_credit_limit_cents': creditLimit?.minor,
        'p_category': category.key,
        'p_category_label': categoryLabel,
      },
    ),
  );

  @override
  Future<Result<void>> updateAccount({
    required String accountId,
    required String name,
    required String institution,
    required AccountCategory category,
    required String categoryLabel,
  }) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'update_account',
      params: <String, Object?>{
        'p_account_id': accountId,
        'p_name': name,
        'p_institution': institution,
        'p_category': category.key,
        'p_category_label': categoryLabel,
      },
    ),
  );

  @override
  Future<Result<void>> setCreditLimit({
    required String accountId,
    required Money? limit,
  }) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'set_credit_limit',
      params: <String, Object?>{
        'p_account_id': accountId,
        'p_limit_cents': limit?.minor,
      },
    ),
  );

  @override
  Future<Result<void>> createTransfer({
    required String fromAccountId,
    required String toAccountId,
    required Money amount,
    required DateTime occurredOn,
    required String description,
    required String note,
    required String idempotencyKey,
  }) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'create_transfer',
      params: <String, Object?>{
        'p_from_account_id': fromAccountId,
        'p_to_account_id': toAccountId,
        'p_amount_cents': amount.minor,
        'p_occurred_on': dateKey(occurredOn),
        'p_description': description,
        'p_note': note,
        'p_idempotency_key': idempotencyKey,
      },
    ),
  );

  @override
  Future<Result<void>> setAccountDigits({
    required String accountId,
    required List<String> digits,
  }) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'set_account_digits',
      params: <String, Object?>{'p_account_id': accountId, 'p_digits': digits},
    ),
  );

  @override
  Future<Result<void>> setGmfExempt({
    required String accountId,
    required bool exempt,
  }) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'set_account_gmf_exempt',
      params: <String, Object?>{'p_account_id': accountId, 'p_exempt': exempt},
    ),
  );

  @override
  Future<Result<void>> convertToTransfer({
    required String transactionId,
    required String otherAccountId,
  }) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'convert_to_transfer',
      params: <String, Object?>{
        'p_transaction_id': transactionId,
        'p_other_account_id': otherAccountId,
      },
    ),
  );

  @override
  Future<Result<void>> recordBalance({
    required String accountId,
    required Money balance,
    DateTime? asOf,
  }) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'record_balance',
      params: <String, Object?>{
        'p_account_id': accountId,
        'p_balance_cents': balance.minor,
        'p_as_of': asOf == null ? null : dateKey(asOf),
      },
    ),
  );

  @override
  Future<Result<String>> createManual({
    required ManualTransactionDraft draft,
    required String idempotencyKey,
  }) => guard<String>(
    tag: _tag,
    run: () async => await _rpc(
      'create_manual_transaction',
      params: <String, Object?>{
        'p_account_id': draft.accountId,
        'p_type': draft.isIncome ? 'income' : 'expense',
        'p_amount_cents': draft.amount.minor,
        'p_occurred_on': dateKey(draft.occurredOn),
        'p_description': draft.description,
        'p_category': draft.category?.key,
        'p_note': draft.note,
        'p_idempotency_key': idempotencyKey,
      },
    ) as String,
  );

  @override
  Future<Result<void>> annotate({
    required String transactionId,
    required TransactionCategory? category,
    required String note,
  }) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'annotate_transaction',
      params: <String, Object?>{
        'p_transaction_id': transactionId,
        'p_category': category?.key,
        'p_note': note,
      },
    ),
  );

  @override
  Future<Result<void>> editTransaction({
    required String transactionId,
    required String accountId,
    required Money amount,
    required DateTime occurredOn,
    required String description,
  }) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'edit_transaction',
      params: <String, Object?>{
        'p_transaction_id': transactionId,
        'p_account_id': accountId,
        'p_amount_cents': amount.minor,
        'p_occurred_on': dateKey(occurredOn),
        'p_description': description,
      },
    ),
  );

  @override
  Future<Result<void>> reverse(String transactionId) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'reverse_transaction',
      params: <String, Object?>{'p_transaction_id': transactionId},
    ),
  );

  @override
  Future<Result<void>> delete(String transactionId) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'delete_transaction',
      params: <String, Object?>{'p_transaction_id': transactionId},
    ),
  );

  @override
  Future<Result<void>> split({
    required String transactionId,
    required List<AccountShare> shares,
    required String idempotencyKey,
  }) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'split_transaction',
      params: <String, Object?>{
        'p_transaction_id': transactionId,
        'p_parts': _shares(shares),
        'p_idempotency_key': idempotencyKey,
      },
    ),
  );

  @override
  Future<Result<void>> createTransferFromMany({
    required List<AccountShare> sources,
    required String toAccountId,
    required DateTime occurredOn,
    required String description,
    required String note,
    required String idempotencyKey,
  }) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'create_transfer_multi',
      params: <String, Object?>{
        'p_sources': _shares(sources),
        'p_to_account_id': toAccountId,
        'p_occurred_on': dateKey(occurredOn),
        'p_description': description,
        'p_note': note,
        'p_idempotency_key': idempotencyKey,
      },
    ),
  );

  List<Map<String, Object?>> _shares(List<AccountShare> shares) =>
      <Map<String, Object?>>[
        for (final AccountShare s in shares)
          <String, Object?>{
            'account_id': s.accountId,
            'amount_cents': s.amount.minor,
          },
      ];
}
