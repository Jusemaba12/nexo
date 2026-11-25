import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';

/// Tamaño de un importe: protagonista de Inicio, cifra principal (los dos
/// con decimales al 65 %) o fila de lista.
enum NexoAmountSize { hero, main, list }

/// Importe formateado según el idioma, con dígitos tabulares. Con
/// [colorBySign], los positivos (ingresos) van en verde; los negativos en el
/// color del texto, porque un gasto no es un error.
class NexoAmount extends StatelessWidget {
  const NexoAmount({
    super.key,
    required this.money,
    this.size = NexoAmountSize.main,
    this.signed = false,
    this.colorBySign = false,
    this.showDecimals = true,
    this.color,
  });

  final Money money;
  final NexoAmountSize size;

  /// Pone `+` a los positivos.
  final bool signed;
  final bool colorBySign;
  final bool showDecimals;

  /// Color fijo; tiene prioridad sobre [colorBySign].
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final String locale = Localizations.localeOf(context).languageCode;
    final MoneyParts parts = moneyParts(
      money: money,
      locale: locale,
      signed: signed,
      showDecimals: showDecimals,
    );
    final Color resolved =
        color ??
        (colorBySign && money.isPositive ? colors.success : colors.textPrimary);
    final TextStyle style = switch (size) {
      NexoAmountSize.hero => NexoTypography.amountHero,
      NexoAmountSize.main => NexoTypography.amount,
      NexoAmountSize.list => NexoTypography.listAmount,
    }.copyWith(color: resolved);
    final double decimalsSize = size == NexoAmountSize.list
        ? style.fontSize!
        : style.fontSize! * NexoTypography.decimalsScale;
    return Semantics(
      label: formatMoney(
        money: money,
        locale: locale,
        signed: signed,
        showDecimals: showDecimals,
      ),
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          style: style,
          children: <InlineSpan>[
            TextSpan(text: '${parts.sign}${parts.symbol} ${parts.whole}'),
            if (parts.decimals.isNotEmpty)
              TextSpan(
                text: parts.decimals,
                style: TextStyle(fontSize: decimalsSize),
              ),
          ],
        ),
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.fade,
      ),
    );
  }
}
