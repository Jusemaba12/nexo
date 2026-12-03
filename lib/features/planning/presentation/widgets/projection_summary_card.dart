import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/planning/domain/entities/forecast.dart';
import 'package:nexo/features/planning/presentation/helpers/planning_helpers.dart';
import 'package:nexo/features/planning/presentation/providers/projection/projection_provider.dart';
import 'package:nexo/features/planning/presentation/widgets/projection_chart.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/hidden_amounts.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';

/// Análisis → «Próximos 30 días» (NEXO 3): el día del saldo más bajo con la
/// cifra en el color del riesgo y una gráfica pequeña con lo reservado
/// punteado. Si toca lo reservado o no alcanza, lo dice también en texto.
/// Tocarla abre la proyección completa. Si aún no hay proyección, queda la
/// fila de entrada.
class ProjectionSummaryCard extends ConsumerWidget {
  const ProjectionSummaryCard({super.key});

  static const int _days = 30;
  static const double _chartHeight = 76;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final Projection? p = ref.watch(projectionControllerProvider).value;
    final ForecastHorizon? h = p?.horizons
        .where((ForecastHorizon h) => h.days == _days)
        .firstOrNull;
    if (p == null || h == null) {
      return NexoGroupedList(
        children: <Widget>[
          NexoListRow(
            icon: LucideIcons.activity,
            title: l10n.projectionTitle,
            subtitle: l10n.projectionEntry,
            onTap: () => const ProjectionRoute().push<void>(context),
          ),
        ],
      );
    }
    final DateFormat day = DateFormat('d MMM', l10n.localeName);
    String money(Money m) =>
        formatMoney(money: m, locale: l10n.localeName, showDecimals: false);
    final Color risk = riskColor(colors, risk: h.risk);
    final TextStyle small = NexoTypography.helper.copyWith(
      color: colors.textSecondary,
    );
    // La frase se parte donde va la cifra para darle el color del riesgo.
    const String mark = '\u0000';
    final List<String> parts = l10n
        .analysisLowestOn(day.format(h.lowestDate), mark)
        .split(mark);
    return NexoCard(
      onTap: () => const ProjectionRoute().push<void>(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.analysisProjectionTitle,
                  style: NexoTypography.listRow.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              Icon(
                LucideIcons.chevronRight,
                size: NexoSizes.iconSmall,
                color: colors.textSecondary,
              ),
            ],
          ),
          Text.rich(
            TextSpan(
              style: small,
              children: <InlineSpan>[
                TextSpan(text: parts.first),
                TextSpan(
                  text: shownMoney(context, formatted: money(h.lowest)),
                  style: TextStyle(fontWeight: FontWeight.w600, color: risk),
                ),
                TextSpan(text: parts.last),
              ],
            ),
          ),
          ProjectionChart(
            points: p.points.take(_days).toList(),
            reserved: p.reserved,
            height: _chartHeight,
            lowestColor: risk,
            semanticLabel: l10n.projectionChartLabel(
              shownMoney(context, formatted: money(h.lowest)),
              day.format(h.lowestDate),
            ),
          ),
          if (h.risk != LiquidityRisk.ok)
            Text(riskMessage(l10n, h.risk), style: small.copyWith(color: risk)),
        ],
      ),
    );
  }
}
