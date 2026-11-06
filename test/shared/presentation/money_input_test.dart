import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/helpers/money_input.dart';

String _type(String text, {String locale = 'es'}) =>
    MoneyInputFormatter(locale: locale)
        .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: text))
        .text;

void main() {
  test('pone separador de miles según el idioma', () {
    expect(_type('1250000'), '1.250.000');
    expect(_type('1250000', locale: 'en'), '1,250,000');
    expect(_type('\$ 15.000'), '15.000');
  });

  test('ignora letras, ceros a la izquierda y vacíos', () {
    expect(_type('00150'), '150');
    expect(_type('abc'), '');
    expect(_type(''), '');
  });

  test('lee los pesos sin centavos', () {
    expect(
      parseMoneyInput('1.250.000'),
      Money.units(units: 1250000, currency: Currency.cop),
    );
    expect(parseMoneyInput(''), isNull);
    expect(
      moneyInputText(
        Money.units(units: 85000, currency: Currency.cop),
        locale: 'es',
      ),
      '85.000',
    );
  });
}
