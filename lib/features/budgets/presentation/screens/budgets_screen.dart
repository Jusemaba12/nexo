import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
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
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';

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
            icon: FeatherIcons.arrowLeft,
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
          if (value.lines.isEmpty)
            Text(
              l10n.budgetsEmpty,
              style: NexoTypography.listRow.copyWith(
                color: colors.textSecondary,
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  l10n.budgetsTotal(
                    money(value.totalSpent),
                    money(value.totalLimit),
                  ),
                  style: NexoTypography.listRow.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: NexoSizes.gap),
                NexoCard(
                  child: Column(
                    children: <Widget>[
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
                    ],
                  ),
                ),
                if (value.unbudgetedSpent.isPositive) ...<Widget>[
                  const SizedBox(height: NexoSizes.gap),
                  Text(
                    l10n.budgetsUnbudgeted(money(value.unbudgetedSpent)),
                    style: NexoTypography.label.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              NexoPrimaryButton(
                label: l10n.budgetAdd,
                icon: FeatherIcons.plus,
                onPressed: () => _add(context, ref, overview: value),
              ),
              const SizedBox(height: NexoSizes.gap),
              Text(
                l10n.budgetRemoveHelp,
                style: NexoTypography.label.copyWith(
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
