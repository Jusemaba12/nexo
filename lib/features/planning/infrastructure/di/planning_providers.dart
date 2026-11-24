import 'package:nexo/features/goals/infrastructure/di/goal_providers.dart';
import 'package:nexo/features/obligations/infrastructure/di/obligation_providers.dart';
import 'package:nexo/features/planning/domain/repositories/planning_repository.dart';
import 'package:nexo/features/planning/infrastructure/repositories/in_memory_planning_repository.dart';
import 'package:nexo/features/planning/infrastructure/repositories/supabase_planning_repository.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/configurations/environment/env.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'planning_providers.g.dart';

@Riverpod(keepAlive: true)
PlanningRepository planningRepository(Ref ref) => Env.hasBackend
    ? SupabasePlanningRepository(client: Supabase.instance.client)
    : InMemoryPlanningRepository(
        finance: ref.watch(financeRepositoryProvider),
        obligations: ref.watch(obligationRepositoryProvider),
        goals: ref.watch(goalRepositoryProvider),
        clock: ref.watch(clockProvider),
      );
