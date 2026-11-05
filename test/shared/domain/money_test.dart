import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/shared/domain/money.dart';

Money _cop(int minor) => Money(minor: minor, currency: Currency.cop);

void main() {
  test('los pesos enteros se guardan en centavos', () {
    expect(Money.units(units: 700000, currency: Currency.cop).minor, 70000000);
    expect(const Money.zero(currency: Currency.cop).isZero, isTrue);
  });

  test('suma, resta y negación son exactas', () {
    // Con double, 0,1 + 0,2 no da 0,3; en centavos sí.
    expect(_cop(10) + _cop(20), _cop(30));
    expect(_cop(100) - _cop(250), _cop(-150));
    expect(-_cop(5), _cop(-5));
    expect(_cop(-150).abs(), _cop(150));
  });

  test('parte entera y centavos sin signo', () {
    final Money money = _cop(-123456789);
    expect(money.isNegative, isTrue);
    expect(money.wholeUnits, 1234567);
    expect(money.fraction, 89);
  });

  test('compara importes de la misma moneda', () {
    expect(_cop(1) < _cop(2), isTrue);
    expect(_cop(2) >= _cop(2), isTrue);
    expect(<Money>[_cop(3), _cop(1), _cop(2)]..sort(), <Money>[
      _cop(1),
      _cop(2),
      _cop(3),
    ]);
  });

  test('admite importes grandes sin perder precisión', () {
    // 90 billones de pesos en centavos caben en un int de 64 bits.
    final Money big = Money.units(
      units: 90000000000000,
      currency: Currency.cop,
    );
    expect(big + _cop(1), _cop(9000000000000001));
  });
}
