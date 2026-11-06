import 'package:flutter/material.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';

/// Fila de un movimiento (como las del Figma): icono de la categoría en un
/// círculo, descripción, categoría y el importe con signo. Los anulados se
/// ven tachados y atenuados.
class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.transaction, this.onTap});

  final Transaction transaction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final Transaction t = transaction;
    final bool reversed = t.isReversed;
    final String title = t.description.isEmpty
        ? (t.isTransfer
              ? l10n.transactionKindTransfer
              : t.category == null
              ? l10n.transactionNoDescription
              : categoryLabel(l10n, t.category!))
        : t.description;
    final String subtitle = reversed
        ? l10n.transactionReversed
        : t.isTransfer
        ? l10n.transactionKindTransfer
        : (t.category == null
              ? l10n.categoryNone
              : categoryLabel(l10n, t.category!));
    return Opacity(
      opacity: reversed ? 0.55 : 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(NexoSizes.radiusList),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: NexoSizes.gap),
          child: Row(
            children: <Widget>[
              Container(
                width: NexoSizes.listAvatar,
                height: NexoSizes.listAvatar,
                decoration: BoxDecoration(
                  color: colors.surfaceElevated,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  t.isTransfer
                      ? Icons.swap_horiz_rounded
                      : categoryIcon(t.category),
                  color:
                      !t.isTransfer &&
                          t.direction == TransactionDirection.incoming
                      ? colors.success
                      : colors.textPrimary,
                ),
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
                      style: NexoTypography.listRow.copyWith(
                        color: colors.textPrimary,
                        decoration: reversed
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 2),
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
                // Una transferencia no es ingreso ni gasto: sin color.
                colorBySign: !reversed && !t.isTransfer,
                showDecimals: false,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
