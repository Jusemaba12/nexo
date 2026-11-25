import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_sheet.dart';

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
    return Column(
      children: <Widget>[
        for (final TransactionCategory category
            in TransactionCategory.forIncome(income: income))
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(categoryIcon(category)),
            title: Text(categoryLabel(l10n, category)),
            trailing: category == selected
                ? Icon(FeatherIcons.check, color: colors.primary)
                : null,
            selected: category == selected,
            onTap: () => Navigator.of(context).pop(category),
          ),
      ],
    );
  }
}
