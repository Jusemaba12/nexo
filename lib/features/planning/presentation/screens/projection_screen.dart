import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';

/// Proyección del saldo (§6.8) a 7, 15, 30 y 90 días y 12 meses: saldo al
/// final, punto más bajo, riesgo, lo que viene (programado o esperado) y,
/// a 12 meses, la capacidad de ahorro.
class ProjectionScreen extends ConsumerStatefulWidget {
  const ProjectionScreen({super.key});

  @override
  ConsumerState<ProjectionScreen> createState() => _ProjectionScreenState();
}

class _ProjectionScreenState extends ConsumerState<ProjectionScreen> {
  static const List<int> _horizons = <int>[7, 15, 30, 90, 365];
  int _days = 30;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<Projection?> state = ref.watch(
      projectionControllerProvider,
    );
    final Widget body = switch (state) {
      AsyncValue<Projection?>(hasValue: true, :final Projection? value) =>
        value == null
            ? Center(
                child: Text(
                  l10n.forecastUnavailable,
                  textAlign: TextAlign.center,
                ),
              )
            : _content(context, value),
      AsyncError<Projection?>() => Center(
        child: NexoErrorView(
          onRetry: () => ref.invalidate(projectionControllerProvider),
        ),
      ),
      _ => const NexoLoadingView(),
    };
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NexoSizes.gutter),
          child: Column(
            children: <Widget>[
              const SizedBox(height: NexoSizes.gap),
              NexoAppBar(
                leading: NexoHeaderButton(
                  icon: LucideIcons.arrowLeft,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => context.pop(),
                ),
                center: const SizedBox.shrink(),
              ),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }

  String _horizonLabel(AppLocalizations l10n, int days) =>
      days == 365 ? l10n.horizon12Months : l10n.horizonDays(days);

  Widget _content(BuildContext context, Projection p) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    String money(Money m) =>
        formatMoney(money: m, locale: l10n.localeName, showDecimals: false);
    final DateFormat day = DateFormat('d MMM', l10n.localeName);
    final ForecastHorizon h = p.horizon(_days);
    final List<ForecastPoint> points = p.points.take(_days).toList();
    final List<ForecastEvent> events = <ForecastEvent>[
      for (final ForecastEvent e in p.events)
        if (!e.date.isAfter(h.endDate)) e,
    ];
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: NexoSizes.blockGap),
      children: <Widget>[
        NexoScreenHeader(title: l10n.projectionTitle),
        const SizedBox(height: NexoSizes.gap),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SegmentedButton<int>(
            showSelectedIcon: false,
            segments: <ButtonSegment<int>>[
              for (final int d in _horizons)
                ButtonSegment<int>(
                  value: d,
                  label: Text(_horizonLabel(l10n, d)),
                ),
            ],
            selected: <int>{_days},
            onSelectionChanged: (Set<int> s) =>
                setState(() => _days = s.single),
          ),
        ),
        const SizedBox(height: NexoSizes.blockGap),
        NexoCard(
          elevated: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.projectionEnd(day.format(h.endDate)),
                style: NexoTypography.label.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: NexoSizes.gap),
              NexoAmount(money: h.end, showDecimals: false),
              const SizedBox(height: NexoSizes.gap),
              ProjectionChart(
                points: points,
                reserved: p.reserved,
                semanticLabel: l10n.projectionChartLabel(
                  money(h.lowest),
                  day.format(h.lowestDate),
                ),
              ),
              const SizedBox(height: NexoSizes.gap),
              Text(
                l10n.projectionLowest(
                  money(h.lowest),
                  day.format(h.lowestDate),
                ),
                style: NexoTypography.listRow.copyWith(
                  color: colors.textPrimary,
                ),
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
        ),
        const SizedBox(height: NexoSizes.gap),
        Text(switch (p.variableBasis) {
          VariableBasis.history => l10n.projectionVariableHistory(
            money(p.dailyVariable),
          ),
          VariableBasis.budgets => l10n.projectionVariableBudgets(
            money(p.dailyVariable),
          ),
          VariableBasis.none => l10n.projectionVariableNone,
        }, style: NexoTypography.label.copyWith(color: colors.textSecondary)),
        if (p.receivables.pending.isPositive) ...<Widget>[
          const SizedBox(height: NexoSizes.gap),
          Text(
            l10n.projectionReceivables(
              money(p.receivables.pending),
              money(p.receivables.probable),
              money(p.receivables.unconfirmed),
            ),
            style: NexoTypography.label.copyWith(color: colors.textSecondary),
          ),
        ],
        const SizedBox(height: NexoSizes.blockGap),
        if (_days == 365) ...<Widget>[
          Text(
            l10n.projectionCapacity(money(p.savingsCapacity)),
            style: NexoTypography.cardTitle.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: NexoSizes.gap),
          NexoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                for (final ForecastMonth m in p.months)
                  ListTile(
                    title: Text(
                      toBeginningOfSentenceCase(
                        DateFormat('MMMM y', l10n.localeName).format(m.month),
                      ),
                    ),
                    subtitle: Text(
                      l10n.projectionMonthDetail(
                        money(m.incomes),
                        money(m.obligations),
                        money(m.variable),
                      ),
                    ),
                    trailing: NexoAmount(
                      money: m.net,
                      size: NexoAmountSize.list,
                      signed: true,
                      showDecimals: false,
                    ),
                  ),
              ],
            ),
          ),
        ] else ...<Widget>[
          Text(
            l10n.projectionUpcoming,
            style: NexoTypography.cardTitle.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: NexoSizes.gap),
          if (events.isEmpty)
            Text(
              l10n.projectionNoEvents,
              style: NexoTypography.listRow.copyWith(
                color: colors.textSecondary,
              ),
            )
          else
            NexoCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: <Widget>[
                  for (final ForecastEvent e in events)
                    ListTile(
                      title: Text(e.name),
                      subtitle: Text(
                        <String>[
                          day.format(e.date),
                          certaintyLabel(l10n, e.certainty),
                        ].join(' · '),
                      ),
                      trailing: NexoAmount(
                        money: e.amount,
                        size: NexoAmountSize.list,
                        signed: true,
                        showDecimals: false,
                      ),
                    ),
                ],
              ),
            ),
        ],
        const SizedBox(height: NexoSizes.gap),
        Text(
          l10n.projectionHelp,
          style: NexoTypography.label.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }
}
