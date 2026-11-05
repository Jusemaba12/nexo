import 'package:nexo/features/settings/domain/entities/appearance.dart';
import 'package:nexo/shared/domain/result.dart';

/// Guarda la apariencia en el propio teléfono: es de este dispositivo, no
/// del hogar.
abstract interface class AppearanceRepository {
  /// La apariencia guardada, o nulo si nunca se eligió.
  Result<Appearance?> read();

  Future<Result<void>> save(Appearance appearance);
}
