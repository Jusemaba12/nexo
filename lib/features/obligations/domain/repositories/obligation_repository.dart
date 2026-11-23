import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/shared/domain/result.dart';

/// Obligaciones del hogar (§6.5). Solo quedan pagadas con un movimiento o
/// con la confirmación de un miembro.
abstract interface class ObligationRepository {
  /// Activas, de la que vence antes a la que vence después.
  Future<Result<List<Obligation>>> obligations();

  /// Crea ([ObligationDraft.id] nulo) o edita; devuelve el id.
  Future<Result<String>> save(ObligationDraft draft);

  Future<Result<void>> archive(String obligationId);

  /// Marca pagado el vencimiento actual, con el movimiento que lo pagó o,
  /// sin él, por confirmación.
  Future<Result<void>> pay({
    required String obligationId,
    String? transactionId,
  });
}
