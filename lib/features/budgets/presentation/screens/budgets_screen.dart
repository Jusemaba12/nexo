import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/budgets/domain/entities/budget_overview.dart';
import 'package:nexo/features/budgets/presentation/providers/budgets/budgets_provider.dart';
import 'package:nexo/features/budgets/presentation/widgets/budget_line_tile.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/widgets/category_sheet.dart';
import 'package:nexo/features/transactions/presentation/widgets/money_sheet.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';
import 'package:nexo/shared/presentation/widgets/nexo_summary_card.dart';

/// Presupuestos del mes por categoría (§6.4): cuánto llevan, cuánto queda y
/// cómo iba el mes pasado. Tocar una categoría cambia su límite. Con
/// [header] (la pestaña Plan) usa ese encabezado en vez de volver atrás y
/// del título propio.
class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key, this.header});

  final Widget? header;

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref, {
    required TransactionCategory category,
    Money? current,
  }) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool saved = await showMoneySheet(
      context: context,
      title: l10n.budgetEditTitle(categoryLabel(l10n, category)),
      message: current == null ? l10n.budgetNewMessage : l10n.budgetEditMessage,
      label: l10n.budgetLimitLabel,
      initial: current,
      onSave: (Money limit) async {
        final Result<void> result = await ref
            .read(budgetsControllerProvider.notifier)
            .setBudget(category: category, limit: limit);
        return switch (result) {
          Ok<void>() => null,
          Err<void>(:final Failure failure) => financeFailureMessage(
            l10n,
            failure: failure,
          ),
        };
      },
    );
    if (saved) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.budgetSaved)));
    }
  }

  Future<void> _add(
    BuildContext context,
    WidgetRef ref, {
    required BudgetOverview overview,
  }) async {
    final TransactionCategory? category = await showCategorySheet(
      context: context,
      income: false,
    );
    if (category == null || !context.mounted) return;
    await _edit(
      context,
      ref,
      category: category,
      current: overview.lineFor(category)?.limit,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final AsyncValue<BudgetOverview> state = ref.watch(
      budgetsControllerProvider,
    );
    String money(Money m) =>
        formatMoney(money: m, locale: l10n.localeName, showDecimals: false);
    final Widget? embedded = header;
    final Widget top =
        embedded ??
        NexoAppBar(
          leading: NexoHeaderButton(
            icon: LucideIcons.arrowLeft,
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => context.pop(),
          ),
          center: const SizedBox.shrink(),
        );
    Future<void> refresh() async => ref.invalidate(budgetsControllerProvider);
    return switch (state) {
      AsyncValue<BudgetOverview>(:final BudgetOverview value?) => NexoScaffold(
        onRefresh: refresh,
        header: top,
        children: <Widget>[
          if (embedded == null)
            NexoScreenHeader(
              title: l10n.budgetsTitle,
              subtitle: toBeginningOfSentenceCase(
                DateFormat('MMMM y', l10n.localeName).format(value.month),
              ),
            ),
          if (value.lines.isNotEmpty)
            NexoSummaryCard(
              label: l10n.planBudgetSpent,
              amount: NexoAmount(money: value.totalSpent, showDecimals: false),
              suffix: l10n.planOf(money(value.totalLimit)),
              progress: value.totalLimit.isPositive
                  ? value.totalSpent.minor / value.totalLimit.minor
                  : 0,
              progressColor: value.totalSpent.minor > value.totalLimit.minor
                  ? colors.error
                  : null,
              helper: value.totalSpent.minor > value.totalLimit.minor
                  ? l10n.budgetOver(money(value.totalSpent - value.totalLimit))
                  : l10n.planBudgetCanSpend(
                      money(value.totalLimit - value.totalSpent),
                    ),
              helperColor: value.totalSpent.minor > value.totalLimit.minor
                  ? colors.error
                  : null,
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: NexoSizes.gap,
            children: <Widget>[
              NexoGroupedList(
                children: <Widget>[
                  if (value.lines.isEmpty)
                    NexoListRow(title: l10n.budgetsEmpty),
                  for (final BudgetLine line in value.lines)
                    BudgetLineTile(
                      line: line,
                      onTap: () => _edit(
                        context,
                        ref,
                        category: line.category,
                        current: line.limit,
                      ),
                    ),
                  NexoAddRow(
                    label: l10n.budgetAdd,
                    onTap: () => _add(context, ref, overview: value),
                  ),
                ],
              ),
              if (value.unbudgetedSpent.isPositive)
                Text(
                  l10n.budgetsUnbudgeted(money(value.unbudgetedSpent)),
                  style: NexoTypography.helper.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              if (value.lines.isNotEmpty)
                Text(
                  l10n.budgetRemoveHelp,
                  style: NexoTypography.helper.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
            ],
          ),
        ],
      ),
      AsyncError<BudgetOverview>() => NexoScaffold(
        header: top,
        fill: NexoErrorView(onRetry: refresh),
      ),
      _ => NexoScaffold(header: top, fill: const NexoLoadingView()),
    };
  }
}
