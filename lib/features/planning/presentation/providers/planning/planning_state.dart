import 'package:nexo/features/planning/domain/entities/available_money.dart';
import 'package:nexo/features/planning/domain/entities/expected_income.dart';

/// Dinero disponible e ingresos esperados, leídos juntos.
class PlanningState {
  const PlanningState({required this.available, required this.incomes});

  final AvailableMoney available;
  final List<ExpectedIncome> incomes;

  ExpectedIncome? incomeById(String id) =>
      incomes.where((ExpectedIncome i) => i.id == id).firstOrNull;
}
