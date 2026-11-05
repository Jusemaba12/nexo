import 'package:nexo/features/household/domain/repositories/household_repository.dart';
import 'package:nexo/features/household/infrastructure/repositories/in_memory_household_repository.dart';
import 'package:nexo/features/household/infrastructure/repositories/supabase_household_repository.dart';
import 'package:nexo/shared/configurations/environment/env.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'household_providers.g.dart';

/// En modo local hay un único hogar de una persona.
@Riverpod(keepAlive: true)
HouseholdRepository householdRepository(Ref ref) => Env.hasBackend
    ? SupabaseHouseholdRepository(client: Supabase.instance.client)
    : InMemoryHouseholdRepository(
        household: InMemoryHouseholdRepository.localHousehold,
      );
