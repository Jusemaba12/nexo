import 'package:flutter/material.dart';
import 'package:nexo/features/budgets/domain/entities/budget_overview.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';

/// Una categoría con su barra: verde, amarilla desde el 80 % y roja si se
/// pasaron. [compact] es la versión de Inicio.
class BudgetLineTile extends StatelessWidget {
  const BudgetLineTile({
    super.key,
    required this.line,
    this.compact = false,
    this.onTap,
  });

  final BudgetLine line;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    String money(Money m) =>
        formatMoney(money: m, locale: l10n.localeName, showDecimals: false);
    final Color bar = line.isOver
        ? colors.error
        : (line.isNear ? colors.warning : colors.success);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(NexoSizes.radiusList),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: NexoSizes.gap),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  categoryIcon(line.category),
                  size: 20,
                  color: colors.textSecondary,
                ),
                const SizedBox(width: NexoSizes.gap),
                Expanded(
                  child: Text(
                    categoryLabel(l10n, line.category),
                    style: NexoTypography.listRow.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                Text(
                  l10n.budgetSpentOf(money(line.spent), money(line.limit)),
                  style: NexoTypography.label.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: NexoSizes.gap / 2),
            Semantics(
              label: l10n.budgetPercent((line.ratio * 100).round()),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(NexoSizes.radiusBar),
                child: LinearProgressIndicator(
                  value: line.ratio.clamp(0, 1).toDouble(),
                  minHeight: 8,
                  color: bar,
                  backgroundColor: colors.surfaceElevated,
                ),
              ),
            ),
            if (!compact) ...<Widget>[
              const SizedBox(height: NexoSizes.gap / 2),
              Text(
                line.isOver
                    ? l10n.budgetOver(money(-line.remaining))
                    : l10n.budgetLeft(money(line.remaining)),
                style: NexoTypography.label.copyWith(
                  color: line.isOver ? colors.error : colors.textSecondary,
                ),
              ),
              if (line.previousSpent.isPositive)
                Text(
                  l10n.budgetPrevious(money(line.previousSpent)),
                  style: NexoTypography.label.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
