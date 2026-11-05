import 'package:nexo/features/auth/domain/entities/biometric_kind.dart';
import 'package:nexo/features/auth/domain/repositories/biometric_authenticator.dart';
import 'package:nexo/shared/domain/result.dart';

/// Biometría simulada, para los tests. [kind] nulo: el teléfono no tiene.
class InMemoryBiometricAuthenticator implements BiometricAuthenticator {
  InMemoryBiometricAuthenticator({this.kind, this.succeeds = true});

  final BiometricKind? kind;
  bool succeeds;
  int requests = 0;

  @override
  Future<Result<BiometricKind?>> availableKind() async =>
      Ok<BiometricKind?>(kind);

  @override
  Future<Result<bool>> authenticate({required String reason}) async {
    requests++;
    return Ok<bool>(kind != null && succeeds);
  }
}
