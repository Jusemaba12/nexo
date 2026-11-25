import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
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
import 'package:nexo/shared/presentation/widgets/nexo_action_row.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';

/// Análisis (NEXO 2.0): la proyección a 30 días a la vista, con su gráfica,
/// el punto más bajo y el riesgo. Tocarla abre la proyección completa. Si
/// aún no hay proyección, queda la entrada de siempre.
class ProjectionSummaryCard extends ConsumerWidget {
  const ProjectionSummaryCard({super.key});

  static const int _days = 30;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final Projection? p = ref.watch(projectionControllerProvider).value;
    final ForecastHorizon? h = p?.horizons
        .where((ForecastHorizon h) => h.days == _days)
        .firstOrNull;
    if (p == null || h == null) {
      return NexoActionRow(
        icon: FeatherIcons.activity,
        title: l10n.projectionTitle,
        subtitle: l10n.projectionEntry,
        onTap: () => const ProjectionRoute().push<void>(context),
      );
    }
    final DateFormat day = DateFormat('d MMM', l10n.localeName);
    String money(Money m) =>
        formatMoney(money: m, locale: l10n.localeName, showDecimals: false);
    return NexoCard(
      elevated: true,
      onTap: () => const ProjectionRoute().push<void>(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.analysisProjectionTitle,
                  style: NexoTypography.cardTitle.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              Icon(FeatherIcons.chevronRight, color: colors.textSecondary),
            ],
          ),
          const SizedBox(height: NexoSizes.gap),
          Text(
            l10n.projectionEnd(day.format(h.endDate)),
            style: NexoTypography.label.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: NexoSizes.tight),
          NexoAmount(
            money: h.end,
            showDecimals: false,
            color: h.end.isNegative ? colors.error : null,
          ),
          const SizedBox(height: NexoSizes.gap),
          ProjectionChart(
            points: p.points.take(_days).toList(),
            reserved: p.reserved,
            semanticLabel: l10n.projectionChartLabel(
              money(h.lowest),
              day.format(h.lowestDate),
            ),
          ),
          const SizedBox(height: NexoSizes.gap),
          Text(
            l10n.projectionLowest(money(h.lowest), day.format(h.lowestDate)),
            style: NexoTypography.listRow.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: NexoSizes.hairline),
          Text(
            riskMessage(l10n, h.risk),
            style: NexoTypography.label.copyWith(
              color: riskColor(colors, risk: h.risk),
            ),
          ),
        ],
      ),
    );
  }
}
