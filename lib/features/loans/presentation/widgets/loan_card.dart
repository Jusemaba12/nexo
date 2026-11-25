import 'package:flutter/material.dart';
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
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';

/// Un préstamo en la lista: persona, estado, lo que falta (lo más grande),
/// el valor inicial, la barra de lo recuperado y las fechas.
class LoanCard extends StatelessWidget {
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
    final double progress = loan.principal.isZero
        ? 0
        : (loan.recovered.minor / loan.principal.minor).clamp(0, 1).toDouble();
    String money(Money m) =>
        formatMoney(money: m, locale: l10n.localeName, showDecimals: false);
    return NexoCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  loan.borrower,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NexoTypography.cardTitle.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: NexoSizes.gap),
              LoanStatusPill(status: loan.status, color: statusColor),
            ],
          ),
          const SizedBox(height: NexoSizes.gap),
          Text(
            l10n.loansPending,
            style: NexoTypography.label.copyWith(color: colors.textSecondary),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: NexoAmount(money: loan.pending, showDecimals: false),
          ),
          const SizedBox(height: NexoSizes.small),
          // La barra solo dibuja: lo recuperado se lee en el texto de abajo.
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(NexoSizes.radiusBar),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: NexoSizes.small,
                color: colors.success,
                backgroundColor: colors.surfaceElevated,
              ),
            ),
          ),
          const SizedBox(height: NexoSizes.small),
          Text(
            '${l10n.loanInitial}: ${money(loan.principal)} · '
            '${l10n.loansRecovered}: ${money(loan.recovered)}',
            style: NexoTypography.label.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: NexoSizes.tight),
          Text(
            <String>[
              l10n.loanLentOn(dayLabel(l10n, day: loan.lentOn, today: today)),
              if (loan.dueOn case final DateTime due?)
                l10n.loanDueOn(dayLabel(l10n, day: due, today: today))
              else
                l10n.loanNoDue,
            ].join(' · '),
            style: NexoTypography.label.copyWith(
              color: loan.status == LoanStatus.overdue
                  ? colors.error
                  : colors.textSecondary,
            ),
          ),
        ],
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
