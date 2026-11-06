import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:nexo/shared/domain/money.dart';

/// Campo de pesos: solo dígitos, con separador de miles mientras se escribe
/// (`1.250.000` en español). Sin centavos: en COP casi nunca se usan.
class MoneyInputFormatter extends TextInputFormatter {
  MoneyInputFormatter({required String locale})
    : _format = NumberFormat('#,##0', locale);

  final NumberFormat _format;

  /// Hasta billones de pesos, de sobra para un hogar.
  static const int maxDigits = 13;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String digits = newValue.text.replaceAll(RegExp('[^0-9]'), '');
    if (digits.length > maxDigits) digits = digits.substring(0, maxDigits);
    digits = digits.replaceFirst(RegExp('^0+(?=[0-9])'), '');
    if (digits.isEmpty) return const TextEditingValue();
    final String text = _format.format(int.parse(digits));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Pesos de un campo con [MoneyInputFormatter], o nulo si está vacío.
Money? parseMoneyInput(String text) {
  final String digits = text.replaceAll(RegExp('[^0-9]'), '');
  if (digits.isEmpty) return null;
  return Money.units(units: int.parse(digits), currency: Currency.cop);
}

/// Texto inicial para un campo de pesos (sin centavos).
String moneyInputText(Money money, {required String locale}) =>
    NumberFormat('#,##0', locale).format(money.wholeUnits);
