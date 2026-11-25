import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/budgets/domain/entities/budget_overview.dart';
import 'package:nexo/features/budgets/presentation/providers/budgets/budgets_provider.dart';
import 'package:nexo/features/budgets/presentation/widgets/budget_line_tile.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';

/// Inicio: las tres categorías más cerca de su límite, o cómo empezar.
class HomeBudgetsCard extends ConsumerWidget {
  const HomeBudgetsCard({super.key});

  static const int _shown = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final BudgetOverview? overview = ref.watch(budgetsControllerProvider).value;
    if (overview == null) return const SizedBox.shrink();
    return NexoCard(
      onTap: () => const BudgetsRoute().push<void>(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.budgetsTitle,
                  style: NexoTypography.cardTitle.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              Icon(FeatherIcons.chevronRight, color: colors.textSecondary),
            ],
          ),
          if (overview.lines.isEmpty) ...<Widget>[
            const SizedBox(height: NexoSizes.gap),
            Text(
              l10n.budgetsEmptyHome,
              style: NexoTypography.listRow.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ] else
            for (final BudgetLine line in overview.lines.take(_shown))
              BudgetLineTile(line: line, compact: true),
        ],
      ),
    );
  }
}
