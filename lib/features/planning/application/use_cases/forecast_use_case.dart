import 'package:nexo/features/planning/domain/entities/forecast.dart';
import 'package:nexo/features/planning/domain/failures/planning_failures.dart';
import 'package:nexo/features/planning/domain/repositories/forecast_repository.dart';
import 'package:nexo/features/planning/infrastructure/di/forecast_providers.dart';
import 'package:nexo/shared/configurations/environment/env.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'forecast_use_case.g.dart';

/// Proyección del saldo y simulador de compras. Se calculan en el servidor:
/// sin él no están disponibles.
class ForecastUseCase {
  const ForecastUseCase({required this._repository, required this.isAvailable});

  final ForecastRepository _repository;
  final bool isAvailable;

  Future<Result<Projection>> projection() => isAvailable
      ? _repository.projection()
      : Future<Result<Projection>>.value(
          const Err<Projection>(ForecastUnavailableFailure()),
        );

  Future<Result<SimulationResult>> simulate(PurchaseDraft purchase) {
    if (!isAvailable) {
      return Future<Result<SimulationResult>>.value(
        const Err<SimulationResult>(ForecastUnavailableFailure()),
      );
    }
    final bool valid =
        purchase.amount.isPositive &&
        !purchase.extra.isNegative &&
        purchase.installments >= 1 &&
        purchase.installments <= PurchaseDraft.maxInstallments &&
        purchase.monthlyRatePercent >= 0 &&
        purchase.monthlyRatePercent <= PurchaseDraft.maxMonthlyRatePercent;
    if (!valid) {
      return Future<Result<SimulationResult>>.value(
        const Err<SimulationResult>(InvalidPurchaseFailure()),
      );
    }
    return _repository.simulate(purchase);
  }
}

@Riverpod(keepAlive: true)
ForecastUseCase forecastUseCase(Ref ref) => ForecastUseCase(
  repository: ref.watch(forecastRepositoryProvider),
  isAvailable: Env.hasBackend,
);
