import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:nexo/features/budgets/domain/entities/budget_overview.dart';
import 'package:nexo/features/budgets/presentation/providers/budgets/budgets_provider.dart';
import 'package:nexo/features/planning/domain/entities/available_money.dart';
import 'package:nexo/features/planning/presentation/providers/planning/planning_provider.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/hidden_amounts.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';

/// Ritmo del gasto del mes frente a sus presupuestos.
enum SpendPace { good, ahead, over }

/// Cómo van: [SpendPace.over] si se pasaron del total de los
/// presupuestos, [SpendPace.ahead] si gastaron una parte mayor que la del
/// mes que ya pasó (con un margen de 10 puntos) y [SpendPace.good] si no.
SpendPace spendPace({required BudgetOverview budgets, required DateTime now}) {
  if (budgets.totalSpent.minor > budgets.totalLimit.minor) {
    return SpendPace.over;
  }
  return budgetRatio(budgets) > monthElapsed(now) + 0.1
      ? SpendPace.ahead
      : SpendPace.good;
}

/// Lo gastado sobre el total de los presupuestos (1 = justo en el total).
double budgetRatio(BudgetOverview budgets) => budgets.totalLimit.isPositive
    ? budgets.totalSpent.minor / budgets.totalLimit.minor
    : 0;

/// Parte del mes que ya pasó, contando hoy (el día 15 de 30 es 0,5).
double monthElapsed(DateTime now) =>
    now.day / DateUtils.getDaysInMonth(now.year, now.month);

/// Cifra protagonista de Inicio (NEXO 3): cuánto pueden gastar hasta el
/// próximo ingreso y cuánto es por día. Si tienen presupuestos, una barra
/// con lo gastado del mes frente a su total y una marca en el día de hoy
/// dice si van a buen ritmo; sin presupuestos no hay barra. Tocarla abre
/// el detalle del disponible.
class HomeSpendHero extends ConsumerWidget {
  const HomeSpendHero({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AvailableMoney? m = ref
        .watch(planningControllerProvider)
        .value
        ?.available;
    if (m == null) return const SizedBox.shrink();
    final BudgetOverview? budgets = ref.watch(budgetsControllerProvider).value;
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    String money(Money value) => shownMoney(
      context,
      formatted: formatMoney(
        money: value,
        locale: l10n.localeName,
        showDecimals: false,
      ),
    );
    final int days = spendDays(available: m);
    final NextIncome? next = m.nextIncome;
    final String title = next != null && next.date.isAfter(m.today)
        ? l10n.homeSpendUntil(
            DateFormat('d MMM', l10n.localeName).format(next.date),
          )
        : l10n.homeSpendNext30;
    final bool short = m.available.isNegative;
    final Money perDay = Money(
      minor: m.available.minor ~/ days,
      currency: m.available.currency,
    );
    return InkWell(
      onTap: () => const AvailableRoute().push<void>(context),
      borderRadius: BorderRadius.circular(NexoSizes.radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: NexoTypography.helper.copyWith(
              fontWeight: FontWeight.w500,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: NexoAmount(
              money: m.available,
              size: NexoAmountSize.hero,
              showDecimals: false,
              color: short ? colors.error : null,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            short
                ? l10n.availableShort
                : l10n.homeSpendPerDay(money(perDay), days),
            style: NexoTypography.listRow.copyWith(
              fontSize: 14,
              color: short ? colors.error : colors.textSecondary,
            ),
          ),
          if (budgets != null && budgets.totalLimit.isPositive)
            _PaceBar(
              budgets: budgets,
              now: m.today,
              spent: money(budgets.totalSpent),
              limit: money(budgets.totalLimit),
            ),
        ],
      ),
    );
  }
}

/// Barra del mes: lo gastado de los presupuestos, la marca de hoy y cómo
/// van.
class _PaceBar extends StatelessWidget {
  const _PaceBar({
    required this.budgets,
    required this.now,
    required this.spent,
    required this.limit,
  });

  final BudgetOverview budgets;
  final DateTime now;
  final String spent;
  final String limit;

  static const double _height = 6;
  static const double _markWidth = 2;
  static const double _markHeight = 14;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final SpendPace pace = spendPace(budgets: budgets, now: now);
    final double fill = budgetRatio(budgets).clamp(0.0, 1.0);
    final double today = monthElapsed(now);
    final (Color tone, String label) = switch (pace) {
      SpendPace.good => (colors.success, l10n.homePaceGood),
      SpendPace.ahead => (colors.warning, l10n.homePaceAhead),
      SpendPace.over => (colors.error, l10n.homePaceOver),
    };
    final Color bar = switch (pace) {
      SpendPace.good => colors.avatarBackground,
      SpendPace.ahead => colors.warning,
      SpendPace.over => colors.error,
    };
    final TextStyle small = NexoTypography.label.copyWith(
      fontWeight: FontWeight.w400,
      color: colors.textSecondary,
    );
    return Padding(
      padding: const EdgeInsets.only(top: NexoSizes.gap + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            height: _markHeight,
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double width = constraints.maxWidth;
                return Stack(
                  alignment: AlignmentDirectional.centerStart,
                  children: <Widget>[
                    Container(
                      height: _height,
                      decoration: BoxDecoration(
                        color: colors.surfaceElevated,
                        borderRadius: BorderRadius.circular(_height / 2),
                      ),
                    ),
                    Container(
                      width: width * fill,
                      height: _height,
                      decoration: BoxDecoration(
                        color: bar,
                        borderRadius: BorderRadius.circular(_height / 2),
                      ),
                    ),
                    PositionedDirectional(
                      start: math.min(width * today, width - _markWidth),
                      child: Container(
                        width: _markWidth,
                        height: _markHeight,
                        decoration: BoxDecoration(
                          color: colors.textPrimary,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.homeBudgetSpent(spent, limit),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: small,
                ),
              ),
              const SizedBox(width: NexoSizes.small),
              Text(
                label,
                style: small.copyWith(color: tone, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Días que cubre el disponible: de hoy al día antes del próximo ingreso
/// o, sin ingreso esperado, los 30 del horizonte por defecto; al menos uno.
int spendDays({required AvailableMoney available}) {
  final DateTime today = DateUtils.dateOnly(available.today);
  final NextIncome? next = available.nextIncome;
  if (next == null || !next.date.isAfter(available.today)) {
    return AvailableMoney.defaultHorizonDays;
  }
  return math.max(1, DateUtils.dateOnly(next.date).difference(today).inDays);
}
