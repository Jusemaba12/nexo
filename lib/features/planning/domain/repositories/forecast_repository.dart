import 'package:nexo/features/planning/domain/entities/forecast.dart';
import 'package:nexo/shared/domain/result.dart';

/// Proyección y simulador (función `finance`, núcleo en TypeScript).
abstract interface class ForecastRepository {
  Future<Result<Projection>> projection();

  Future<Result<SimulationResult>> simulate(PurchaseDraft purchase);
}
