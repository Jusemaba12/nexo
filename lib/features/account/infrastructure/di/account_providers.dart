import 'package:nexo/features/account/domain/repositories/account_repository.dart';
import 'package:nexo/features/account/infrastructure/repositories/in_memory_account_repository.dart';
import 'package:nexo/features/account/infrastructure/repositories/supabase_account_repository.dart';
import 'package:nexo/shared/configurations/environment/env.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'account_providers.g.dart';

@Riverpod(keepAlive: true)
AccountRepository accountRepository(Ref ref) => Env.hasBackend
    ? SupabaseAccountRepository(client: Supabase.instance.client)
    : InMemoryAccountRepository();
