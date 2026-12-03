import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexo/features/intelligence/presentation/helpers/month_analysis.dart';
import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/widgets/hidden_amounts.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_summary_card.dart';

/// Análisis → el mes (NEXO 3): «Entró», «Salió» y «Quedó», cuánto más o
/// menos gastaron que el mes anterior y «En qué se fue», con las tres
/// categorías de más gasto y su parte del total.
class AnalysisMonthCard extends StatelessWidget {
  const AnalysisMonthCard({
    super.key,
    required this.analysis,
    required this.month,
  });

  final MonthAnalysis analysis;

  /// Primer día del mes que se ve.
  final DateTime month;

  static const int _categories = 3;

  /// Opacidad del acento en la barra [index]: la primera entera y las
  /// siguientes más suaves, sin bajar de 3:1 sobre la tarjeta (lo comprueba
  /// `contrast_test.dart`).
  static double barOpacity(int index) => 1 - index * 0.17;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final Money left = analysis.income - analysis.expense;
    final List<CategorySpend> top = analysis.byCategory
        .take(_categories)
        .toList();
    final int spentTotal = analysis.byCategory.fold(
      0,
      (int total, CategorySpend s) => total + s.amount.minor,
    );
    final TextStyle small = NexoTypography.helper.copyWith(
      color: colors.textSecondary,
    );
    return NexoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: <Widget>[
          Row(
            children: <Widget>[
              _Figure(
                label: l10n.homeMonthIncome,
                amount: analysis.income,
                color: colors.success,
              ),
              _Figure(label: l10n.homeMonthExpense, amount: analysis.expense),
              _Figure(
                label: l10n.analysisLeft,
                amount: left,
                color: left.isNegative ? colors.error : null,
              ),
            ],
          ),
          if (analysis.previousExpense.isPositive)
            _Comparison(
              current: analysis.expense,
              previous: analysis.previousExpense,
              previousMonth: DateTime(month.year, month.month - 1),
            ),
          Divider(height: 1, thickness: 1, color: colors.divider),
          Text(
            l10n.analysisWhereTitle,
            style: NexoTypography.helper.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          if (top.isEmpty)
            Text(l10n.analysisNoSpending, style: small)
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: <Widget>[
                for (final (int i, CategorySpend spend) in top.indexed)
                  _CategoryBar(
                    spend: spend,
                    share: spentTotal == 0
                        ? 0
                        : spend.amount.minor / spentTotal,
                    // La primera en el acento y las siguientes más suaves.
                    color: colors.secondary.withValues(alpha: barOpacity(i)),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Una de las tres cifras del mes, con su etiqueta encima.
class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.amount, this.color});

  final String label;
  final Money amount;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: <Widget>[
          Text(
            label,
            style: NexoTypography.label.copyWith(color: colors.textSecondary),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: NexoAmount(
              money: amount,
              size: NexoAmountSize.tile,
              showDecimals: false,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// «Gastaron 12 % menos que en octubre», con la diferencia resaltada: verde
/// si gastaron menos, ámbar si gastaron más.
class _Comparison extends StatelessWidget {
  const _Comparison({
    required this.current,
    required this.previous,
    required this.previousMonth,
  });

  final Money current;
  final Money previous;
  final DateTime previousMonth;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final TextStyle style = NexoTypography.helper.copyWith(
      color: colors.textSecondary,
    );
    final String monthName = DateFormat(
      'MMMM',
      l10n.localeName,
    ).format(previousMonth);
    final int percent =
        ((current.minor - previous.minor) * 100 / previous.minor).round();
    if (percent == 0) return Text(l10n.analysisSame(monthName), style: style);
    // La frase se parte donde va la diferencia para resaltarla.
    const String mark = '\u0000';
    final List<String> parts = l10n
        .analysisComparison(mark, monthName)
        .split(mark);
    return Text.rich(
      TextSpan(
        style: style,
        children: <InlineSpan>[
          TextSpan(text: parts.first),
          TextSpan(
            text: percent > 0
                ? l10n.analysisMore(percent)
                : l10n.analysisLess(-percent),
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: percent > 0 ? colors.warning : colors.success,
            ),
          ),
          TextSpan(text: parts.last),
        ],
      ),
    );
  }
}

/// Una categoría de «En qué se fue»: nombre, cifra y porcentaje, y la barra
/// con su parte del gasto del mes.
class _CategoryBar extends StatelessWidget {
  const _CategoryBar({
    required this.spend,
    required this.share,
    required this.color,
  });

  final CategorySpend spend;

  /// De 0 a 1.
  final double share;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final String amount = shownMoney(
      context,
      formatted: formatMoney(
        money: spend.amount,
        locale: l10n.localeName,
        showDecimals: false,
      ),
    );
    final TextStyle style = NexoTypography.helper;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 5,
      children: <Widget>[
        // En una línea si cabe; con el texto grande, la cifra baja.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: NexoSizes.small,
          children: <Widget>[
            Text(
              categoryLabel(l10n, spend.category),
              style: style.copyWith(color: colors.textPrimary),
            ),
            Text(
              l10n.analysisCategoryShare(amount, (share * 100).round()),
              style: style.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
        NexoProgressBar(value: share, color: color),
      ],
    );
  }
}
