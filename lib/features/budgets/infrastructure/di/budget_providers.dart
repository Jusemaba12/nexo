import 'package:nexo/features/budgets/domain/repositories/budget_repository.dart';
import 'package:nexo/features/budgets/infrastructure/repositories/in_memory_budget_repository.dart';
import 'package:nexo/features/budgets/infrastructure/repositories/supabase_budget_repository.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/configurations/environment/env.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'budget_providers.g.dart';

@Riverpod(keepAlive: true)
BudgetRepository budgetRepository(Ref ref) => Env.hasBackend
    ? SupabaseBudgetRepository(client: Supabase.instance.client)
    : InMemoryBudgetRepository(
        finance: ref.watch(financeRepositoryProvider),
        clock: ref.watch(clockProvider),
      );
