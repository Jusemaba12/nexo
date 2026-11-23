import 'package:nexo/features/goals/domain/entities/goal.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';

/// Metas del hogar y sus aportes.
abstract interface class GoalRepository {
  /// Activas: primero las pendientes por fecha, luego las alcanzadas.
  Future<Result<List<Goal>>> goals();

  /// Crea ([GoalDraft.id] nulo) o edita; devuelve el id.
  Future<Result<String>> save(GoalDraft draft);

  Future<Result<void>> archive(String goalId);

  /// Aporte si [amount] es positivo; retiro si es negativo.
  Future<Result<void>> contribute({
    required String goalId,
    required Money amount,
    required String note,
  });
}
