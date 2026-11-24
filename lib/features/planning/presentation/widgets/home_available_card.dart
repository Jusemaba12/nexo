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
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';

/// «¿Cuánto podemos gastar?» (§5): el disponible hasta el próximo ingreso,
/// con el saldo, lo comprometido y lo reservado por separado.
class HomeAvailableCard extends ConsumerWidget {
  const HomeAvailableCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AvailableMoney? m = ref
        .watch(planningControllerProvider)
        .value
        ?.available;
    if (m == null) return const SizedBox.shrink();
    return NexoCard(
      elevated: true,
      onTap: () => const AvailableRoute().push<void>(context),
      child: AvailableBreakdown(available: m),
    );
  }
}

/// El disponible y de dónde sale. Se usa en Inicio y en el detalle.
class AvailableBreakdown extends StatelessWidget {
  const AvailableBreakdown({super.key, required this.available});

  final AvailableMoney available;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final AvailableMoney m = available;
    final NextIncome? next = m.nextIncome;
    final String until = next != null && next.date.isAfter(m.today)
        ? l10n.availableUntil(
            DateFormat('d MMM', l10n.localeName).format(next.date),
            next.name,
          )
        : l10n.availableNext30;
    Widget row(String label, Money amount) => Padding(
      padding: const EdgeInsets.only(top: NexoSizes.gap / 2),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: NexoTypography.label.copyWith(color: colors.textSecondary),
            ),
          ),
          NexoAmount(
            money: amount,
            size: NexoAmountSize.list,
            showDecimals: false,
            color: colors.textPrimary,
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.availableTitle,
          style: NexoTypography.label.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: NexoSizes.gap),
        NexoAmount(
          money: m.available,
          showDecimals: false,
          color: m.available.isNegative ? colors.error : null,
        ),
        const SizedBox(height: NexoSizes.gap / 2),
        Text(
          m.available.isNegative ? l10n.availableShort : until,
          style: NexoTypography.label.copyWith(
            color: m.available.isNegative ? colors.error : colors.textSecondary,
          ),
        ),
        const SizedBox(height: NexoSizes.gap),
        row(l10n.availableBalance, m.balance),
        row(l10n.availableCommitted, -m.committed),
        if (m.reserved.isPositive)
          row(
            (m.personalReserved?.isPositive ?? false)
                ? l10n.availableReservedAll
                : l10n.availableReserved,
            -m.reserved,
          ),
      ],
    );
  }
}
