import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/loans/domain/entities/loan.dart';
import 'package:nexo/features/loans/presentation/helpers/loan_helpers.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_summary_card.dart';

/// Un préstamo en la lista (NEXO 3): el icono en caja con el color del
/// estado, la persona, el estado con la fecha, lo que falta por recuperar y
/// la barra de lo recuperado.
class LoanCard extends StatelessWidget implements NexoIconLeading {
  const LoanCard({
    super.key,
    required this.loan,
    required this.today,
    this.onTap,
  });

  final Loan loan;
  final DateTime today;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final Color statusColor = loanStatusColor(colors, status: loan.status);
    final bool tinted =
        loan.status == LoanStatus.overdue || loan.status == LoanStatus.repaid;
    final double progress = loan.principal.isZero
        ? 0
        : loan.recovered.minor / loan.principal.minor;
    String money(Money m) =>
        formatMoney(money: m, locale: l10n.localeName, showDecimals: false);
    final DateTime? due = loan.dueOn;
    final String when = due != null
        ? l10n.loanDueOn(dayLabel(l10n, day: due, today: today))
        : l10n.loanLentOn(dayLabel(l10n, day: loan.lentOn, today: today));
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: NexoSizes.cardPadding,
          vertical: NexoSizes.gap,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: NexoSizes.small,
          children: <Widget>[
            Row(
              children: <Widget>[
                NexoIconBox(
                  icon: LucideIcons.users,
                  color: tinted ? statusColor : null,
                  background: tinted
                      ? statusColor.withValues(alpha: 0.14)
                      : null,
                ),
                const SizedBox(width: NexoSizes.gap),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        loan.borrower,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: NexoTypography.listRow.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        '${loanStatusLabel(l10n, loan.status)} · $when',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: NexoTypography.helper.copyWith(
                          color: loan.status == LoanStatus.overdue
                              ? colors.error
                              : colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: NexoSizes.small),
                NexoAmount(
                  money: loan.pending,
                  size: NexoAmountSize.list,
                  showDecimals: false,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: NexoIconBox.size + NexoSizes.gap,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: NexoSizes.tight,
                children: <Widget>[
                  NexoProgressBar(
                    value: progress,
                    color: colors.success,
                    height: 4,
                  ),
                  Text(
                    '${l10n.loanInitial}: ${money(loan.principal)} · '
                    '${l10n.loansRecovered}: ${money(loan.recovered)}',
                    style: NexoTypography.label.copyWith(
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Etiqueta del estado con su color y su texto.
class LoanStatusPill extends StatelessWidget {
  const LoanStatusPill({super.key, required this.status, required this.color});

  final LoanStatus status;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(NexoSizes.radiusList),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: NexoSizes.gap,
          vertical: NexoSizes.tight,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: NexoSizes.small,
              height: NexoSizes.small,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: NexoSizes.tight + NexoSizes.hairline),
            Text(
              loanStatusLabel(context.l10n, status),
              style: NexoTypography.label.copyWith(color: colors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}
