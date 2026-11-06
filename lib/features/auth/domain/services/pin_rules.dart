/// Reglas del PIN de la app (especificación §14). Puras, sin estado.
library;

/// Dígitos del PIN, como en el Figma. Los intentos limitados
/// ([freePinAttempts] y `pinLockoutFor`) compensan que sean pocos.
const int pinLength = 4;

/// Fallos seguidos permitidos antes de tener que esperar.
const int freePinAttempts = 5;

/// Tiempo en segundo plano tras el que la app vuelve a pedir el PIN.
const Duration relockAfter = Duration(minutes: 1);

final RegExp _digits = RegExp('^[0-9]{$pinLength}\$');

/// Exactamente [pinLength] dígitos.
bool isWellFormedPin(String pin) => _digits.hasMatch(pin);

/// Todos los dígitos iguales (1111) o seguidos (1234, 9876).
bool isWeakPin(String pin) {
  final List<int> digits = pin.codeUnits;
  bool step(int delta) =>
      <int>[for (int i = 1; i < digits.length; i++) digits[i] - digits[i - 1]]
          .every((int d) => d == delta);
  return step(0) || step(1) || step(-1);
}

/// Espera tras [failures] fallos seguidos: ninguna hasta [freePinAttempts]
/// y después 30 s, 1 min, 5 min y 15 min.
Duration pinLockoutFor(int failures) {
  final int extra = failures - freePinAttempts;
  if (extra < 0) return Duration.zero;
  return switch (extra) {
    0 => const Duration(seconds: 30),
    1 => const Duration(minutes: 1),
    2 => const Duration(minutes: 5),
    _ => const Duration(minutes: 15),
  };
}

/// Si al volver de segundo plano tras [away] hay que pedir el PIN.
bool shouldRelock(Duration away) => away >= relockAfter;
