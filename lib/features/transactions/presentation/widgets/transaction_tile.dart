import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/presentation/helpers/bank_identity.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/widgets/bank_mark.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';

/// Fila de un movimiento (como las del Figma): icono de la categoría en un
/// círculo con la marca del banco de su cuenta encima, descripción,
/// categoría y cuenta, y el importe con signo. Los anulados se ven
/// tachados y atenuados. El banco sale de la cuenta del movimiento, nunca
/// de la descripción.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    this.account,
    this.onTap,
  });

  final Transaction transaction;

  /// Cuenta del movimiento; nula si no se encuentra (no muestra banco).
  final FinancialAccount? account;
  final VoidCallback? onTap;

  static const double _badge = 22;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final Transaction t = transaction;
    final bool reversed = t.isReversed;
    final String? loanKind = switch (t.type) {
      TransactionType.loanDisbursement => l10n.transactionKindLoanOut,
      TransactionType.loanRepayment => l10n.transactionKindLoanIn,
      _ => null,
    };
    final String title = t.description.isEmpty
        ? (loanKind ??
              (t.isTransfer
                  ? l10n.transactionKindTransfer
                  : t.category == null
                  ? l10n.transactionNoDescription
                  : categoryLabel(l10n, t.category!)))
        : t.description;
    final String kind = reversed
        ? l10n.transactionReversed
        : loanKind ??
              (t.isTransfer
                  ? l10n.transactionKindTransfer
                  : (t.category == null
                        ? l10n.categoryNone
                        : categoryLabel(l10n, t.category!)));
    final FinancialAccount? account = this.account;
    final String subtitle = account == null ? kind : '$kind · ${account.name}';
    return Opacity(
      opacity: reversed ? 0.55 : 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(NexoSizes.radiusList),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: NexoSizes.gap),
          child: Row(
            children: <Widget>[
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Container(
                    width: NexoSizes.listAvatar,
                    height: NexoSizes.listAvatar,
                    decoration: BoxDecoration(
                      color: colors.surfaceElevated,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      t.isLoan
                          ? FeatherIcons.users
                          : t.isTransfer
                          ? FeatherIcons.repeat
                          : categoryIcon(t.category),
                      color:
                          !t.isTransfer &&
                              !t.isLoan &&
                              t.direction == TransactionDirection.incoming
                          ? colors.success
                          : colors.textPrimary,
                    ),
                  ),
                  if (account != null)
                    PositionedDirectional(
                      end: -NexoSizes.tight,
                      bottom: -NexoSizes.hairline,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: colors.surface,
                            width: NexoSizes.hairline,
                          ),
                        ),
                        child: BankMark(
                          identity: accountIdentity(
                            account: account,
                            colors: colors,
                          ),
                          size: _badge,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: NexoSizes.gap * 1.5),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      // Figma: el nombre en gris claro y el importe en blanco.
                      style: NexoTypography.listRow.copyWith(
                        color: colors.textSecondary,
                        decoration: reversed
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: NexoSizes.hairline),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NexoTypography.label.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: NexoSizes.gap),
              NexoAmount(
                money: t.signedAmount,
                size: NexoAmountSize.list,
                signed: true,
                // Una transferencia o un préstamo no es ingreso ni gasto:
                // sin color.
                colorBySign: !reversed && !t.isTransfer && !t.isLoan,
                showDecimals: false,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
