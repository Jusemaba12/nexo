import 'package:nexo/features/budgets/domain/entities/budget_overview.dart';
import 'package:nexo/features/budgets/domain/repositories/budget_repository.dart';
import 'package:nexo/features/budgets/infrastructure/mappers/budget_mapper.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/infrastructure/mappers/finance_mapper.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/infrastructure/helpers/guard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Presupuestos con las funciones de `20261110000000_budgets_obligations`.
class SupabaseBudgetRepository implements BudgetRepository {
  const SupabaseBudgetRepository({required this._client});

  final SupabaseClient _client;

  static const String _tag = 'SupabaseBudgetRepository';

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
  Future<Result<BudgetOverview>> overview() => guard<BudgetOverview>(
    tag: _tag,
    run: () async => budgetOverviewFromJson(
      await _rpc('budget_overview') as Map<String, dynamic>,
    ),
  );

  @override
  Future<Result<void>> setBudget({
    required TransactionCategory category,
    required Money limit,
  }) => guard<void>(
    tag: _tag,
    run: () => _rpc(
      'set_budget',
      params: <String, Object?>{
        'p_category': category.key,
        'p_limit_cents': limit.minor,
      },
    ),
  );
}
