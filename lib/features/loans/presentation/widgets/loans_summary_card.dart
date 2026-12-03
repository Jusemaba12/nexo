import 'package:flutter/material.dart';
import 'package:nexo/features/loans/domain/entities/loan.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_summary_card.dart';

/// Totales de los préstamos (NEXO 3): lo que falta por recuperar en
/// grande y, debajo, lo prestado, lo recuperado y cuántos están vencidos.
class LoansSummaryCard extends StatelessWidget {
  const LoansSummaryCard({super.key, required this.summary});

  final LoansSummary summary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    String money(Money m) =>
        formatMoney(money: m, locale: l10n.localeName, showDecimals: false);
    return NexoSummaryCard(
      label: l10n.loansPending,
      amount: NexoAmount(money: summary.pending, showDecimals: false),
      progress: summary.lent.isPositive
          ? summary.recovered.minor / summary.lent.minor
          : null,
      progressColor: colors.success,
      helper: <String>[
        '${l10n.loansLent} ${money(summary.lent)}',
        '${l10n.loansRecovered} ${money(summary.recovered)}',
        l10n.loansOverdueCount(summary.overdueCount),
      ].join(' · '),
      helperColor: summary.overdueCount > 0 ? colors.error : null,
    );
  }
}
