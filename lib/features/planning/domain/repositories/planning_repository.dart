import 'package:nexo/features/planning/domain/entities/available_money.dart';
import 'package:nexo/features/planning/domain/entities/expected_income.dart';
import 'package:nexo/shared/domain/result.dart';

/// Dinero disponible e ingresos esperados (fase 5).
abstract interface class PlanningRepository {
  Future<Result<AvailableMoney>> available();

  /// Activos, del más próximo al más lejano.
  Future<Result<List<ExpectedIncome>>> incomes();

  Future<Result<String>> saveIncome(ExpectedIncomeDraft draft);

  Future<Result<void>> archiveIncome(String incomeId);

  /// Marca recibido el ingreso de la fecha actual y pasa a la siguiente.
  Future<Result<void>> receiveIncome({
    required String incomeId,
    String? transactionId,
  });
}
