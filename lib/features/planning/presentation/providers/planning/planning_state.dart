import 'package:nexo/features/planning/domain/entities/available_money.dart';
import 'package:nexo/features/planning/domain/entities/distribution.dart';
import 'package:nexo/features/planning/domain/entities/expected_income.dart';

/// Dinero disponible e ingresos esperados, leídos juntos.
class PlanningState {
  const PlanningState({
    required this.available,
    required this.incomes,
    this.distributions = const <Distribution>[],
    this.reservations = const <Reservation>[],
  });

  final AvailableMoney available;
  final List<ExpectedIncome> incomes;

  /// Pendientes primero.
  final List<Distribution> distributions;
  final List<Reservation> reservations;

  Distribution? get pendingDistribution =>
      distributions.where((Distribution d) => d.isPending).firstOrNull;

  Distribution? distributionById(String id) =>
      distributions.where((Distribution d) => d.id == id).firstOrNull;

  ExpectedIncome? incomeById(String id) =>
      incomes.where((ExpectedIncome i) => i.id == id).firstOrNull;
}
