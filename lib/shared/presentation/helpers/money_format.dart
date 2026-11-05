import 'package:intl/intl.dart';
import 'package:nexo/shared/domain/money.dart';

/// Partes de un importe ya formateado, para dibujar los decimales más
/// pequeños que la cifra (especificación §4.2).
typedef MoneyParts = ({
  String sign,
  String symbol,
  String whole,
  String decimals,
});

/// Símbolo que se muestra para cada moneda.
String currencySymbol(Currency currency) => switch (currency) {
  Currency.cop => r'$',
};

/// Separa [money] en signo, símbolo, parte entera con separador de miles y
/// decimales (con su separador) según [locale]: `es` → `$ 1.234.567,89`,
/// `en` → `$ 1,234,567.89`. Con [signed], los positivos llevan `+`. Sin
/// [showDecimals], los decimales quedan vacíos (el importe no se redondea:
/// solo se oculta la fracción, que en COP casi siempre es cero).
MoneyParts moneyParts({
  required Money money,
  required String locale,
  bool signed = false,
  bool showDecimals = true,
}) {
  final NumberFormat whole = NumberFormat('#,##0', locale);
  final String decimalSeparator = whole.symbols.DECIMAL_SEP;
  final String sign = money.isNegative
      ? '−'
      : (signed && money.isPositive ? '+' : '');
  final int digits = money.currency.minorUnits.toString().length - 1;
  return (
    sign: sign,
    symbol: currencySymbol(money.currency),
    whole: whole.format(money.wholeUnits),
    decimals: showDecimals && digits > 0
        ? '$decimalSeparator${money.fraction.toString().padLeft(digits, '0')}'
        : '',
  );
}

/// El importe completo en una sola cadena (lectores de pantalla, avisos).
String formatMoney({
  required Money money,
  required String locale,
  bool signed = false,
  bool showDecimals = true,
}) {
  final MoneyParts p = moneyParts(
    money: money,
    locale: locale,
    signed: signed,
    showDecimals: showDecimals,
  );
  return '${p.sign}${p.symbol} ${p.whole}${p.decimals}';
}
