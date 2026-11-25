import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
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
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';

/// Cifra protagonista de Inicio (NEXO 2.0): cuánto pueden gastar hasta el
/// próximo ingreso, cuánto es por día y una barra con la parte del saldo
/// que queda libre (el resto son pagos fijos y reservas). Tocarla abre el
/// detalle del disponible.
class HomeSpendHero extends ConsumerWidget {
  const HomeSpendHero({super.key});

  static const double _barHeight = 8;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AvailableMoney? m = ref
        .watch(planningControllerProvider)
        .value
        ?.available;
    if (m == null) return const SizedBox.shrink();
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    String money(Money value) =>
        formatMoney(money: value, locale: l10n.localeName, showDecimals: false);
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
    final double free = m.balance.isPositive && !short
        ? (m.available.minor / m.balance.minor).clamp(0.0, 1.0)
        : 0;
    final TextStyle small = NexoTypography.label.copyWith(
      color: colors.textSecondary,
    );
    return InkWell(
      onTap: () => const AvailableRoute().push<void>(context),
      borderRadius: BorderRadius.circular(NexoSizes.radiusCard),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: NexoSizes.gap / 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: small),
            const SizedBox(height: NexoSizes.gap / 2),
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
            const SizedBox(height: NexoSizes.tight),
            Text(
              short
                  ? l10n.availableShort
                  : l10n.homeSpendPerDay(money(perDay), days),
              style: NexoTypography.listRow.copyWith(
                color: short ? colors.error : colors.textSecondary,
              ),
            ),
            const SizedBox(height: NexoSizes.gap * 1.4),
            ClipRRect(
              borderRadius: BorderRadius.circular(_barHeight / 2),
              child: SizedBox(
                height: _barHeight,
                child: Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: ColoredBox(color: colors.surfaceElevated),
                    ),
                    FractionallySizedBox(
                      widthFactor: free,
                      heightFactor: 1,
                      child: ColoredBox(color: colors.avatarBackground),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: NexoSizes.gap / 2),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.homeSpendBalance(money(m.balance)),
                    style: small,
                  ),
                ),
                Text(
                  l10n.homeSpendCommitted(money(m.committed + m.reserved)),
                  style: small,
                ),
              ],
            ),
          ],
        ),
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
