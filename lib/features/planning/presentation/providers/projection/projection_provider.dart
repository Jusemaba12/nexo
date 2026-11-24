import 'package:nexo/features/planning/application/use_cases/forecast_use_case.dart';
import 'package:nexo/features/planning/domain/entities/forecast.dart';
import 'package:nexo/features/planning/presentation/providers/planning/planning_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'projection_provider.g.dart';

/// Proyección del saldo; nula sin servidor. Se vuelve a pedir cuando cambia
/// el disponible (movimientos, pagos fijos, metas, ingresos, repartos).
@Riverpod(keepAlive: true)
class ProjectionController extends _$ProjectionController {
  @override
  Future<Projection?> build() async {
    final ForecastUseCase forecast = ref.watch(forecastUseCaseProvider);
    if (!forecast.isAvailable) return null;
    if (await ref.watch(planningControllerProvider.future) == null) return null;
    return (await forecast.projection()).getOrThrow();
  }
}
