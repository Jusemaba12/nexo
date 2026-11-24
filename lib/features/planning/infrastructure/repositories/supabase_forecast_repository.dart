import 'package:nexo/features/planning/domain/entities/forecast.dart';
import 'package:nexo/features/planning/domain/failures/planning_failures.dart';
import 'package:nexo/features/planning/domain/repositories/forecast_repository.dart';
import 'package:nexo/features/planning/infrastructure/mappers/forecast_mapper.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/infrastructure/helpers/guard.dart';
import 'package:nexo/shared/infrastructure/services/ai_invoker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Proyección y simulador con la función `finance`.
class SupabaseForecastRepository implements ForecastRepository {
  const SupabaseForecastRepository({required this._client});

  final SupabaseClient _client;

  static const String _tag = 'SupabaseForecastRepository';

  Future<Map<String, dynamic>> _call(Map<String, Object?> body) async {
    try {
      final FunctionResponse response = await _client.functions.invoke(
        'finance',
        body: body,
      );
      final Map<String, dynamic> data = (response.data as Map<dynamic, dynamic>)
          .cast<String, dynamic>();
      return (data['data'] as Map<dynamic, dynamic>).cast<String, dynamic>();
    } on FunctionException catch (error) {
      if (functionErrorCode(error) == 'invalid_purchase') {
        throw const InvalidPurchaseFailure();
      }
      rethrow;
    }
  }

  @override
  Future<Result<Projection>> projection() => guard<Projection>(
    tag: _tag,
    run: () async => projectionFromJson(
      await _call(<String, Object?>{'action': 'projection'}),
    ),
  );

  @override
  Future<Result<SimulationResult>> simulate(PurchaseDraft purchase) =>
      guard<SimulationResult>(
        tag: _tag,
        run: () async =>
            simulationFromJson(await _call(purchaseToJson(purchase))),
      );
}

/// Sin servidor: el caso de uso ya responde que no está disponible.
class UnavailableForecastRepository implements ForecastRepository {
  const UnavailableForecastRepository();

  @override
  Future<Result<Projection>> projection() async =>
      const Err<Projection>(ForecastUnavailableFailure());

  @override
  Future<Result<SimulationResult>> simulate(PurchaseDraft purchase) async =>
      const Err<SimulationResult>(ForecastUnavailableFailure());
}
