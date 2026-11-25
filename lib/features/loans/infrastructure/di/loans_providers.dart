import 'package:nexo/features/loans/domain/repositories/loans_repository.dart';
import 'package:nexo/features/loans/infrastructure/repositories/in_memory_loans_repository.dart';
import 'package:nexo/features/loans/infrastructure/repositories/supabase_loans_repository.dart';
import 'package:nexo/features/transactions/domain/repositories/finance_repository.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/features/transactions/infrastructure/repositories/in_memory_finance_repository.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/configurations/environment/env.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'loans_providers.g.dart';

/// Sin servidor, los préstamos mueven el saldo del repositorio de finanzas
/// en memoria (tiene que ser ese mismo).
@Riverpod(keepAlive: true)
LoansRepository loansRepository(Ref ref) {
  if (Env.hasBackend) {
    return SupabaseLoansRepository(client: Supabase.instance.client);
  }
  final FinanceRepository finance = ref.watch(financeRepositoryProvider);
  if (finance is! InMemoryFinanceRepository) {
    throw StateError('Préstamos en memoria sin finanzas en memoria');
  }
  return InMemoryLoansRepository(
    finance: finance,
    clock: ref.watch(clockProvider),
  );
}
