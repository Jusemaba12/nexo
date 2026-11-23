import 'package:nexo/features/obligations/domain/repositories/obligation_repository.dart';
import 'package:nexo/features/obligations/infrastructure/repositories/in_memory_obligation_repository.dart';
import 'package:nexo/features/obligations/infrastructure/repositories/supabase_obligation_repository.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/shared/configurations/environment/env.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'obligation_providers.g.dart';

@Riverpod(keepAlive: true)
ObligationRepository obligationRepository(Ref ref) => Env.hasBackend
    ? SupabaseObligationRepository(client: Supabase.instance.client)
    : InMemoryObligationRepository(
        finance: ref.watch(financeRepositoryProvider),
      );
