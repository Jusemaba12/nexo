import 'package:nexo/shared/domain/result.dart';

/// Guarda en el propio teléfono si las cifras de Inicio se ven u ocultan:
/// es de este dispositivo, no del hogar.
abstract interface class AmountPrivacyRepository {
  /// Si están ocultas; falso si nunca se eligió.
  Result<bool> read();

  Future<Result<void>> save({required bool hidden});
}
