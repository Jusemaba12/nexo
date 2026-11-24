import 'package:nexo/features/planning/domain/entities/available_money.dart';
import 'package:nexo/features/planning/domain/entities/distribution.dart';
import 'package:nexo/features/planning/domain/entities/expected_income.dart';
import 'package:nexo/shared/domain/money.dart';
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

  /// Pendientes primero y las últimas decididas.
  Future<Result<List<Distribution>>> distributions();

  /// Prepara (o devuelve, si ya existe) la propuesta de un ingreso.
  Future<Result<String>> prepareDistribution(String transactionId);

  /// Aprueba con los valores editados (id de partida → valor).
  Future<Result<void>> approveDistribution({
    required String distributionId,
    required Map<String, Money> amounts,
  });

  Future<Result<void>> rejectDistribution(String distributionId);

  /// Montos libres reservados y sin usar.
  Future<Result<List<Reservation>>> reservations();

  Future<Result<void>> releaseReservation(String reservationId);
}
