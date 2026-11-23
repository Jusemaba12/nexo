import 'package:nexo/features/sources/domain/repositories/bank_email_repository.dart';
import 'package:nexo/features/sources/infrastructure/repositories/in_memory_bank_email_repository.dart';
import 'package:nexo/features/sources/infrastructure/repositories/supabase_bank_email_repository.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/configurations/environment/env.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'bank_email_providers.g.dart';

@Riverpod(keepAlive: true)
BankEmailRepository bankEmailRepository(Ref ref) => Env.hasBackend
    ? SupabaseBankEmailRepository(client: Supabase.instance.client)
    : InMemoryBankEmailRepository(clock: ref.watch(clockProvider));

/// Dirección de la función `bank-ingest` a la que escribe el script.
@Riverpod(keepAlive: true)
String bankIngestEndpoint(Ref ref) => Env.hasBackend
    ? '${Env.supabaseUrl}/functions/v1/bank-ingest'
    : 'https://example.invalid/functions/v1/bank-ingest';
