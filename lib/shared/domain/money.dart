/// Monedas que maneja NEXO. Por ahora solo pesos colombianos; la moneda va
/// explícita en cada importe para no mezclar nunca dos (especificación §10).
enum Currency {
  cop(code: 'COP', minorUnits: 100);

  const Currency({required this.code, required this.minorUnits});

  /// Código ISO 4217.
  final String code;

  /// Unidades menores por unidad: 100 centavos por peso.
  final int minorUnits;
}

/// Importe exacto en la unidad menor de [currency] (centavos de peso).
///
/// Nunca `double`: en la base de datos es `bigint` y aquí un `int` de 64
/// bits (ADR-004). Sumar o comparar importes de monedas distintas es un
/// error de programación y lanza [ArgumentError].
final class Money implements Comparable<Money> {
  const Money({required this.minor, required this.currency});

  /// [units] pesos enteros (sin centavos).
  factory Money.units({required int units, required Currency currency}) =>
      Money(minor: units * currency.minorUnits, currency: currency);

  const Money.zero({required this.currency}) : minor = 0;

  /// Importe en la unidad menor (centavos).
  final int minor;
  final Currency currency;

  bool get isZero => minor == 0;
  bool get isNegative => minor < 0;
  bool get isPositive => minor > 0;

  /// Parte entera en unidades (pesos), sin signo.
  int get wholeUnits => minor.abs() ~/ currency.minorUnits;

  /// Parte menor (centavos), sin signo.
  int get fraction => minor.abs() % currency.minorUnits;

  Money abs() => Money(minor: minor.abs(), currency: currency);

  Money operator -() => Money(minor: -minor, currency: currency);

  Money operator +(Money other) =>
      Money(minor: minor + _same(other).minor, currency: currency);

  Money operator -(Money other) =>
      Money(minor: minor - _same(other).minor, currency: currency);

  bool operator <(Money other) => compareTo(other) < 0;
  bool operator >(Money other) => compareTo(other) > 0;
  bool operator <=(Money other) => compareTo(other) <= 0;
  bool operator >=(Money other) => compareTo(other) >= 0;

  @override
  int compareTo(Money other) => minor.compareTo(_same(other).minor);

  Money _same(Money other) {
    if (other.currency != currency) {
      throw ArgumentError(
        'No se pueden operar ${currency.code} y ${other.currency.code}',
      );
    }
    return other;
  }

  @override
  bool operator ==(Object other) =>
      other is Money && other.minor == minor && other.currency == currency;

  @override
  int get hashCode => Object.hash(minor, currency);

  @override
  String toString() => 'Money($minor ${currency.code})';
}
