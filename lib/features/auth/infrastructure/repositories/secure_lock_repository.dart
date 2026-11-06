import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:nexo/features/auth/domain/entities/failed_attempts.dart';
import 'package:nexo/features/auth/domain/entities/lock_settings.dart';
import 'package:nexo/features/auth/domain/repositories/lock_repository.dart';
import 'package:nexo/features/auth/domain/services/pin_rules.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/infrastructure/helpers/guard.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Bloqueo en el llavero de iOS / Keystore de Android
/// (`flutter_secure_storage`). Del PIN solo se guarda un hash con sal
/// (HMAC-SHA256 repetido [_iterations] veces), nunca el PIN.
///
/// En iOS el llavero sobrevive a desinstalar la app. Para que reinstalar
/// sirva como salida si se olvida el PIN, se borra el bloqueo cuando las
/// preferencias (que sí se borran) no tienen la marca de instalación.
///
/// Cada PIN guarda su número de dígitos; uno de otra longitud (los de 6 de
/// las primeras versiones) se descarta y la app pide crear uno nuevo.
class SecureLockRepository implements LockRepository {
  SecureLockRepository({
    required this._storage,
    required this._preferences,
    Random? random,
  }) : _random = random ?? Random.secure();

  final FlutterSecureStorage _storage;
  final SharedPreferencesWithCache _preferences;
  final Random _random;
  Future<void>? _freshInstallCheck;

  static const String _pinKey = 'lock.pin';
  static const String _biometricsKey = 'lock.biometrics';
  static const String _attemptsKey = 'lock.attempts';
  static const String _installedKey = 'lock.installed';
  static const int _iterations = 10000;
  static const String _tag = 'SecureLockRepository';

  /// Solo en este dispositivo y sin copias en iCloud.
  static const IOSOptions iosOptions = IOSOptions(
    accessibility: KeychainAccessibility.unlocked_this_device,
  );

  Future<void> _ensureFreshInstallCleared() => _freshInstallCheck ??= () async {
    if (_preferences.getBool(_installedKey) ?? false) return;
    await _deleteAll();
    await _preferences.setBool(_installedKey, true);
  }();

  Future<String?> _read(String key) async {
    await _ensureFreshInstallCleared();
    return _storage.read(key: key, iOptions: iosOptions);
  }

  Future<void> _write({required String key, required String value}) async {
    await _ensureFreshInstallCleared();
    await _storage.write(key: key, value: value, iOptions: iosOptions);
  }

  Future<void> _deleteAll() async {
    for (final String key in <String>[_pinKey, _biometricsKey, _attemptsKey]) {
      await _storage.delete(key: key, iOptions: iosOptions);
    }
  }

  /// El PIN guardado, o nulo si no hay o es de otra longitud (y entonces se
  /// borra).
  Future<Map<String, dynamic>?> _readPin() async {
    final String? stored = await _read(_pinKey);
    if (stored == null) return null;
    final Map<String, dynamic> json =
        jsonDecode(stored) as Map<String, dynamic>;
    if (json['length'] != pinLength) {
      await _deleteAll();
      return null;
    }
    return json;
  }

  @override
  Future<Result<LockSettings>> read() => guard<LockSettings>(
    tag: _tag,
    run: () async {
      final bool enabled = await _readPin() != null;
      return LockSettings(
        enabled: enabled,
        biometrics: enabled && await _read(_biometricsKey) == 'true',
      );
    },
  );

  @override
  Future<Result<void>> savePin(String pin) => guard<void>(
    tag: _tag,
    run: () async {
      final List<int> salt = List<int>.generate(
        16,
        (_) => _random.nextInt(256),
      );
      await _write(
        key: _pinKey,
        value: jsonEncode(<String, Object>{
          'salt': base64Encode(salt),
          'hash': base64Encode(_hash(pin: pin, salt: salt)),
          'length': pin.length,
        }),
      );
    },
  );

  @override
  Future<Result<bool>> matches(String pin) => guard<bool>(
    tag: _tag,
    run: () async {
      final Map<String, dynamic>? json = await _readPin();
      if (json == null) return false;
      final List<int> expected = base64Decode(json['hash'] as String);
      final List<int> actual = _hash(
        pin: pin,
        salt: base64Decode(json['salt'] as String),
      );
      return _sameBytes(a: expected, b: actual);
    },
  );

  @override
  Future<Result<void>> saveBiometrics(bool enabled) => guard<void>(
    tag: _tag,
    run: () => _write(key: _biometricsKey, value: '$enabled'),
  );

  @override
  Future<Result<void>> clear() => guard<void>(
    tag: _tag,
    run: () async {
      await _ensureFreshInstallCleared();
      await _deleteAll();
    },
  );

  @override
  Future<Result<FailedAttempts>> readAttempts() => guard<FailedAttempts>(
    tag: _tag,
    run: () async {
      final String? stored = await _read(_attemptsKey);
      if (stored == null) return FailedAttempts.none;
      final Map<String, dynamic> json =
          jsonDecode(stored) as Map<String, dynamic>;
      final int? until = json['locked_until'] as int?;
      return FailedAttempts(
        count: json['count'] as int,
        lockedUntil: until == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(until),
      );
    },
  );

  @override
  Future<Result<void>> saveAttempts(FailedAttempts attempts) => guard<void>(
    tag: _tag,
    run: () => _write(
      key: _attemptsKey,
      value: jsonEncode(<String, Object?>{
        'count': attempts.count,
        'locked_until': attempts.lockedUntil?.millisecondsSinceEpoch,
      }),
    ),
  );

  List<int> _hash({required String pin, required List<int> salt}) {
    final Hmac hmac = Hmac(sha256, salt);
    List<int> digest = utf8.encode(pin);
    for (int i = 0; i < _iterations; i++) {
      digest = hmac.convert(digest).bytes;
    }
    return digest;
  }

  /// Comparación en tiempo constante.
  bool _sameBytes({required List<int> a, required List<int> b}) {
    if (a.length != b.length) return false;
    int difference = 0;
    for (int i = 0; i < a.length; i++) {
      difference |= a[i] ^ b[i];
    }
    return difference == 0;
  }
}
