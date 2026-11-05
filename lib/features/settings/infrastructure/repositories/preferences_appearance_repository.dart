import 'package:nexo/features/settings/domain/entities/appearance.dart';
import 'package:nexo/features/settings/domain/repositories/appearance_repository.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/infrastructure/helpers/guard.dart';
import 'package:nexo/shared/utils/log.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Apariencia en `shared_preferences`, guardada con el nombre del enum.
class PreferencesAppearanceRepository implements AppearanceRepository {
  const PreferencesAppearanceRepository({required this._preferences});

  final SharedPreferencesWithCache _preferences;

  static const String _key = 'appearance';
  static const String _tag = 'PreferencesAppearanceRepository';

  /// Lectura síncrona (las preferencias ya están en memoria), para pintar
  /// la primera pantalla con el tema correcto.
  @override
  Result<Appearance?> read() {
    try {
      final String? stored = _preferences.getString(_key);
      return Ok<Appearance?>(
        Appearance.values.where((Appearance a) => a.name == stored).firstOrNull,
      );
    } catch (error, stackTrace) {
      Log.e(
        tag: _tag,
        message: 'No se pudo leer la apariencia',
        error: error,
        stackTrace: stackTrace,
      );
      return Err<Appearance?>(failureFromError(error));
    }
  }

  @override
  Future<Result<void>> save(Appearance appearance) => guard<void>(
    tag: _tag,
    run: () => _preferences.setString(_key, appearance.name),
  );
}
