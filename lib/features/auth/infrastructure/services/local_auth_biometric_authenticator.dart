import 'package:local_auth/local_auth.dart';
import 'package:nexo/features/auth/domain/entities/biometric_kind.dart';
import 'package:nexo/features/auth/domain/repositories/biometric_authenticator.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/infrastructure/helpers/guard.dart';

/// Huella o rostro con `local_auth`. Solo biometría: el código del teléfono
/// no sirve para entrar, porque NEXO ya tiene su propio PIN.
class LocalAuthBiometricAuthenticator implements BiometricAuthenticator {
  LocalAuthBiometricAuthenticator({LocalAuthentication? auth})
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  static const String _tag = 'LocalAuthBiometricAuthenticator';

  /// Cancelaciones: no son errores, la persona puede usar el PIN.
  static const Set<LocalAuthExceptionCode> _cancelled =
      <LocalAuthExceptionCode>{
        LocalAuthExceptionCode.userCanceled,
        LocalAuthExceptionCode.systemCanceled,
        LocalAuthExceptionCode.timeout,
        LocalAuthExceptionCode.userRequestedFallback,
        LocalAuthExceptionCode.authInProgress,
        LocalAuthExceptionCode.uiUnavailable,
      };

  @override
  Future<Result<BiometricKind?>> availableKind() => guard<BiometricKind?>(
    tag: _tag,
    run: () async {
      if (!await _auth.isDeviceSupported() || !await _auth.canCheckBiometrics) {
        return null;
      }
      final List<BiometricType> types = await _auth.getAvailableBiometrics();
      if (types.isEmpty) return null;
      if (types.contains(BiometricType.face)) return BiometricKind.face;
      if (types.contains(BiometricType.fingerprint)) {
        return BiometricKind.fingerprint;
      }
      return BiometricKind.other;
    },
  );

  @override
  Future<Result<bool>> authenticate({required String reason}) => guard<bool>(
    tag: _tag,
    run: () async {
      try {
        return await _auth.authenticate(
          localizedReason: reason,
          biometricOnly: true,
          persistAcrossBackgrounding: true,
        );
      } on LocalAuthException catch (error) {
        if (_cancelled.contains(error.code)) return false;
        rethrow;
      }
    },
  );
}
