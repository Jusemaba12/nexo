import 'package:nexo/features/loans/domain/entities/loan.dart';
import 'package:nexo/features/loans/domain/entities/loan_draft.dart';
import 'package:nexo/features/loans/domain/repositories/loans_repository.dart';
import 'package:nexo/features/loans/infrastructure/mappers/loan_mapper.dart';
import 'package:nexo/features/transactions/infrastructure/mappers/finance_mapper.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/infrastructure/helpers/guard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Préstamos con las funciones de `20261117100000_loans`.
class SupabaseLoansRepository implements LoansRepository {
  const SupabaseLoansRepository({required this._client});

  final SupabaseClient _client;

  static const String _tag = 'SupabaseLoansRepository';

  Future<Object?> _rpc(String function, {Map<String, Object?>? params}) async {
    try {
      return await _client.rpc<Object?>(function, params: params);
    } on PostgrestException catch (error) {
      final Failure? failure = loanFailureFromMessage(error.message);
      if (failure != null) throw failure;
      rethrow;
    }
  }

  @override
  Future<Result<LoansOverview>> overview() => guard<LoansOverview>(
    tag: _tag,
    run: () async =>
        loansFromJson(await _rpc('household_loans') as Map<String, dynamic>),
  );

  @override
  Future<Result<String>> create({
    required LoanDraft draft,
    required String idempotencyKey,
  }) => guard<String>(
    tag: _tag,
    run: () async => await _rpc(
      'create_loan',
      params: <String, Object?>{
        'p_borrower_name': draft.borrower,
        'p_amount_cents': draft.amount.minor,
        'p_source_account_id': draft.sourceAccountId,
        'p_lent_on': dateKey(draft.lentOn),
        'p_due_on': draft.dueOn == null ? null : dateKey(draft.dueOn!),
        'p_description': draft.description,
        'p_notes': draft.notes,
        'p_idempotency_key': idempotencyKey,
        'p_transaction_id': draft.fromTransactionId,
      },
    ) as String,
  );

  @override
  Future<Result<void>> recordRepayment({
    required RepaymentDraft draft,
    required String idempotencyKey,
  }) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'record_loan_repayment',
      params: <String, Object?>{
        'p_loan_id': draft.loanId,
        'p_amount_cents': draft.amount.minor,
        'p_account_id': draft.accountId,
        'p_received_on': dateKey(draft.receivedOn),
        'p_description': draft.description,
        'p_idempotency_key': idempotencyKey,
        'p_transaction_id': draft.fromTransactionId,
      },
    ),
  );

  @override
  Future<Result<void>> recordRepaymentsFromIncome({
    required String transactionId,
    required List<RepaymentShare> shares,
    required String idempotencyKey,
  }) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'record_loan_repayments_from_income',
      params: <String, Object?>{
        'p_transaction_id': transactionId,
        'p_items': <Map<String, Object>>[
          for (final RepaymentShare s in shares)
            <String, Object>{
              'loan_id': s.loanId,
              'amount_cents': s.amount.minor,
            },
        ],
        'p_idempotency_key': idempotencyKey,
      },
    ),
  );

  @override
  Future<Result<void>> reverseRepayment({required String eventId}) =>
      guard<void>(
        tag: _tag,
        run: () => _rpc(
          'reverse_loan_repayment',
          params: <String, Object?>{'p_event_id': eventId},
        ),
      );

  @override
  Future<Result<void>> update({
    required String loanId,
    required String borrower,
    required DateTime? dueOn,
    required String description,
    required String notes,
    required String sourceAccountId,
  }) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'update_loan',
      params: <String, Object?>{
        'p_loan_id': loanId,
        'p_borrower_name': borrower,
        'p_due_on': dueOn == null ? null : dateKey(dueOn),
        'p_description': description,
        'p_notes': notes,
        'p_source_account_id': sourceAccountId,
      },
    ),
  );

  @override
  Future<Result<void>> cancel({required String loanId}) => guard<void>(
    tag: _tag,
    run: () =>
        _rpc('cancel_loan', params: <String, Object?>{'p_loan_id': loanId}),
  );
}
