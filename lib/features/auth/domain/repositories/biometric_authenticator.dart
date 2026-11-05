import 'package:nexo/features/auth/domain/entities/biometric_kind.dart';
import 'package:nexo/shared/domain/result.dart';

/// Huella o rostro del teléfono.
abstract interface class BiometricAuthenticator {
  /// La biometría disponible y configurada, o nulo si no hay.
  Future<Result<BiometricKind?>> availableKind();

  /// Pide la huella o el rostro. Falso si la persona cancela o no se
  /// reconoce.
  Future<Result<bool>> authenticate({required String reason});
}
