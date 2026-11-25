import 'package:nexo/shared/domain/failures/failure.dart';

/// Nombre vacío o de más de 60 caracteres.
final class InvalidDisplayNameFailure extends Failure {
  const InvalidDisplayNameFailure();
}

/// El archivo elegido no es una imagen que se pueda leer.
final class InvalidImageFailure extends Failure {
  const InvalidImageFailure();
}
