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
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_summary_card.dart';

/// Color de la barra de un presupuesto: el acento, ámbar desde el 80 % y
/// rojo si se pasaron.
Color budgetColor(NexoColors colors, {required BudgetLine line}) => line.isOver
    ? colors.error
    : (line.isNear ? colors.warning : colors.avatarBackground);

/// Una categoría en la lista de presupuestos (NEXO 3): el icono en caja, lo
/// que queda (ámbar cerca del límite, rojo si se pasaron), lo gastado de
/// lo presupuestado y la barra debajo. Tocarla cambia el límite.
class BudgetLineTile extends StatelessWidget implements NexoIconLeading {
  const BudgetLineTile({super.key, required this.line, this.onTap});

  final BudgetLine line;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    String money(Money m) =>
        formatMoney(money: m, locale: l10n.localeName, showDecimals: false);
    final Color status = line.isOver
        ? colors.error
        : (line.isNear ? colors.warning : colors.textSecondary);
    return Semantics(
      label: l10n.budgetPercent((line.ratio * 100).round()),
      child: InkWell(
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
                  NexoIconBox(icon: categoryIcon(line.category)),
                  const SizedBox(width: NexoSizes.gap),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          categoryLabel(l10n, line.category),
                          style: NexoTypography.listRow.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        Text(
                          line.isOver
                              ? l10n.budgetOver(money(-line.remaining))
                              : l10n.budgetLeft(money(line.remaining)),
                          style: NexoTypography.helper.copyWith(color: status),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: NexoSizes.small),
                  Text(
                    l10n.budgetSpentOf(money(line.spent), money(line.limit)),
                    style: NexoTypography.helper.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: NexoIconBox.size + NexoSizes.gap,
                ),
                child: NexoProgressBar(
                  value: line.ratio,
                  color: budgetColor(colors, line: line),
                  height: 4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
