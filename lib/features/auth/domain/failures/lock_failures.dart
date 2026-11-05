import 'package:nexo/shared/domain/failures/failure.dart';

/// El PIN no tiene exactamente `pinLength` dígitos.
final class InvalidPinFailure extends Failure {
  const InvalidPinFailure();
}

/// PIN demasiado fácil de adivinar (todos iguales o seguidos).
final class WeakPinFailure extends Failure {
  const WeakPinFailure();
}

/// La confirmación no coincide con el PIN nuevo.
final class PinMismatchFailure extends Failure {
  const PinMismatchFailure();
}

/// PIN incorrecto. [remaining] son los intentos que quedan antes de tener
/// que esperar.
final class WrongPinFailure extends Failure {
  const WrongPinFailure({required this.remaining});

  final int remaining;

  @override
  bool operator ==(Object other) =>
      other is WrongPinFailure && other.remaining == remaining;

  @override
  int get hashCode => remaining.hashCode;

  @override
  String toString() => 'WrongPinFailure($remaining)';
}

/// Demasiados intentos: no se acepta ningún PIN hasta [until].
final class PinLockedFailure extends Failure {
  const PinLockedFailure({required this.until});

  final DateTime until;

  @override
  bool operator ==(Object other) =>
      other is PinLockedFailure && other.until == until;

  @override
  int get hashCode => until.hashCode;

  @override
  String toString() => 'PinLockedFailure($until)';
}

/// La persona canceló la huella o el rostro, o no la reconoció.
final class BiometricsCancelledFailure extends Failure {
  const BiometricsCancelledFailure();
}

/// El teléfono no tiene huella ni rostro configurados.
final class BiometricsUnavailableFailure extends Failure {
  const BiometricsUnavailableFailure();
}
