import 'package:nexo/features/transactions/domain/repositories/finance_repository.dart';
import 'package:nexo/features/transactions/infrastructure/repositories/in_memory_finance_repository.dart';
import 'package:nexo/features/transactions/infrastructure/repositories/supabase_finance_repository.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/configurations/environment/env.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'finance_providers.g.dart';

@Riverpod(keepAlive: true)
FinanceRepository financeRepository(Ref ref) => Env.hasBackend
    ? SupabaseFinanceRepository(client: Supabase.instance.client)
    : InMemoryFinanceRepository(clock: ref.watch(clockProvider));
