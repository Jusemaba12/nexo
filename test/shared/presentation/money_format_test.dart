import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';

Money _cop(int minor) => Money(minor: minor, currency: Currency.cop);

void main() {
  test('en español usa punto de miles y coma decimal', () {
    expect(
      formatMoney(money: _cop(123456789), locale: 'es'),
      r'$ 1.234.567,89',
    );
    expect(formatMoney(money: _cop(5), locale: 'es'), r'$ 0,05');
  });

  test('en inglés usa coma de miles y punto decimal', () {
    expect(
      formatMoney(money: _cop(123456789), locale: 'en'),
      r'$ 1,234,567.89',
    );
  });

  test('signo de los negativos y, si se pide, de los positivos', () {
    expect(formatMoney(money: _cop(-70000000), locale: 'es'), r'−$ 700.000,00');
    expect(
      formatMoney(money: _cop(70000000), locale: 'es', signed: true),
      r'+$ 700.000,00',
    );
    expect(formatMoney(money: _cop(0), locale: 'es', signed: true), r'$ 0,00');
  });

  test('sin decimales oculta la fracción sin redondear', () {
    expect(
      formatMoney(money: _cop(99999), locale: 'es', showDecimals: false),
      r'$ 999',
    );
  });

  test('separa las partes para dibujar los decimales pequeños', () {
    final MoneyParts parts = moneyParts(money: _cop(-123456), locale: 'es');
    expect(parts.sign, '−');
    expect(parts.symbol, r'$');
    expect(parts.whole, '1.234');
    expect(parts.decimals, ',56');
  });
}
