import 'package:nexo/features/goals/domain/repositories/goal_repository.dart';
import 'package:nexo/features/goals/infrastructure/repositories/in_memory_goal_repository.dart';
import 'package:nexo/features/goals/infrastructure/repositories/supabase_goal_repository.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/configurations/environment/env.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'goal_providers.g.dart';

@Riverpod(keepAlive: true)
GoalRepository goalRepository(Ref ref) => Env.hasBackend
    ? SupabaseGoalRepository(client: Supabase.instance.client)
    : InMemoryGoalRepository(clock: ref.watch(clockProvider));
