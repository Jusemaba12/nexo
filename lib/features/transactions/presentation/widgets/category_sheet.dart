import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_sheet.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';

/// Elige una categoría de ingreso o de gasto. Devuelve la elegida, o nulo si
/// se cierra sin elegir.
Future<TransactionCategory?> showCategorySheet({
  required BuildContext context,
  required bool income,
  TransactionCategory? selected,
}) => showNexoBottomSheet<TransactionCategory>(
  context: context,
  title: context.l10n.categoryChoose,
  child: _CategoryList(income: income, selected: selected),
);

class _CategoryList extends StatelessWidget {
  const _CategoryList({required this.income, required this.selected});

  final bool income;
  final TransactionCategory? selected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    return NexoGroupedList(
      children: <Widget>[
        for (final TransactionCategory category
            in TransactionCategory.forIncome(income: income))
          NexoListRow(
            title: categoryLabel(l10n, category),
            icon: categoryIcon(category),
            showChevron: false,
            trailing: category == selected
                ? Icon(LucideIcons.check, size: 18, color: colors.secondary)
                : null,
            onTap: () => Navigator.of(context).pop(category),
          ),
      ],
    );
  }
}
