import 'package:nexo/features/settings/domain/repositories/amount_privacy_repository.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/infrastructure/helpers/guard.dart';
import 'package:nexo/shared/utils/log.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Cifras ocultas o no, en `shared_preferences`.
class PreferencesAmountPrivacyRepository implements AmountPrivacyRepository {
  const PreferencesAmountPrivacyRepository({required this._preferences});

  final SharedPreferencesWithCache _preferences;

  static const String _key = 'hide_amounts';
  static const String _tag = 'PreferencesAmountPrivacyRepository';

  /// Lectura síncrona: las preferencias ya están en memoria.
  @override
  Result<bool> read() {
    try {
      return Ok<bool>(_preferences.getBool(_key) ?? false);
    } catch (error, stackTrace) {
      Log.e(
        tag: _tag,
        message: 'No se pudo leer si las cifras están ocultas',
        error: error,
        stackTrace: stackTrace,
      );
      return Err<bool>(failureFromError(error));
    }
  }

  @override
  Future<Result<void>> save({required bool hidden}) =>
      guard<void>(tag: _tag, run: () => _preferences.setBool(_key, hidden));
}
