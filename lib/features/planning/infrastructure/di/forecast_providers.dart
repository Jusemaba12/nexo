import 'package:nexo/features/planning/domain/repositories/forecast_repository.dart';
import 'package:nexo/features/planning/infrastructure/repositories/supabase_forecast_repository.dart';
import 'package:nexo/shared/configurations/environment/env.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'forecast_providers.g.dart';

@Riverpod(keepAlive: true)
ForecastRepository forecastRepository(Ref ref) => Env.hasBackend
    ? SupabaseForecastRepository(client: Supabase.instance.client)
    : const UnavailableForecastRepository();
