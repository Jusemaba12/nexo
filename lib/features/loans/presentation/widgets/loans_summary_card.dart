import 'package:flutter/material.dart';
import 'package:nexo/features/loans/domain/entities/loan.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';

/// Totales de los préstamos: lo que falta por recuperar (lo más grande),
/// lo prestado, lo recuperado y cuántos están vencidos.
class LoansSummaryCard extends StatelessWidget {
  const LoansSummaryCard({super.key, required this.summary});

  final LoansSummary summary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    return NexoCard(
      elevated: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.loansPending,
            style: NexoTypography.label.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: NexoSizes.small),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: NexoAmount(money: summary.pending, showDecimals: false),
          ),
          const SizedBox(height: NexoSizes.gap * 1.5),
          Row(
            children: <Widget>[
              _Figure(label: l10n.loansLent, amount: summary.lent),
              _Figure(label: l10n.loansRecovered, amount: summary.recovered),
            ],
          ),
          const SizedBox(height: NexoSizes.gap),
          Text(
            l10n.loansOverdueCount(summary.overdueCount),
            style: NexoTypography.label.copyWith(
              color: summary.overdueCount > 0
                  ? colors.error
                  : colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.amount});

  final String label;
  final Money amount;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: NexoTypography.label.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        const SizedBox(height: NexoSizes.tight),
        NexoAmount(
          money: amount,
          size: NexoAmountSize.list,
          showDecimals: false,
        ),
      ],
    ),
  );
}
