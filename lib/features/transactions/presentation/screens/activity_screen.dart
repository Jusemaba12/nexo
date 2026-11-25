import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/sources/presentation/widgets/bank_email_widgets.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/domain/services/transaction_filter.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/activity_filter/activity_filter_provider.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_state.dart';
import 'package:nexo/features/transactions/presentation/widgets/category_sheet.dart';
import 'package:nexo/features/transactions/presentation/widgets/transaction_tile.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/nexo_drawer.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_empty_state.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';

/// Actividad: los movimientos del hogar por día, con filtros por tipo y
/// categoría y búsqueda.
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  Future<void> _pickCategory(
    BuildContext context,
    WidgetRef ref, {
    required TransactionFilter filter,
  }) async {
    final TransactionCategory? picked = await showCategorySheet(
      context: context,
      income: filter.kind == TransactionKindFilter.income,
      selected: filter.category,
    );
    if (picked != null) {
      ref
          .read(activityFilterControllerProvider.notifier)
          .set(filter.copyWith(category: () => picked));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<FinanceState> finance = ref.watch(
      financeControllerProvider,
    );
    final TransactionFilter filter = ref.watch(
      activityFilterControllerProvider,
    );
    final Future<void> Function() refresh = ref
        .read(financeControllerProvider.notifier)
        .refresh;
    final Widget header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            const NexoMenuButton(),
            Expanded(child: NexoScreenHeader(title: l10n.tabActivity)),
            NexoHeaderButton(
              icon: Icons.add_rounded,
              tooltip: l10n.transactionAdd,
              onPressed: () => const TransactionNewRoute().push(context),
            ),
          ],
        ),
        const BankReviewBanner(),
      ],
    );
    return switch (finance) {
      AsyncValue<FinanceState>(:final FinanceState value?) => _content(
        context,
        ref,
        header: header,
        finance: value,
        filter: filter,
      ),
      AsyncError<FinanceState>() => NexoScaffold(
        onRefresh: refresh,
        header: header,
        fill: NexoErrorView(
          onRetry: () => ref.read(financeControllerProvider.notifier).refresh(),
        ),
      ),
      _ => NexoScaffold(
        onRefresh: refresh,
        header: header,
        fill: const NexoLoadingView(),
      ),
    };
  }

  Widget _content(
    BuildContext context,
    WidgetRef ref, {
    required Widget header,
    required FinanceState finance,
    required TransactionFilter filter,
  }) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final Future<void> Function() refresh = ref
        .read(financeControllerProvider.notifier)
        .refresh;
    final Map<String, FinancialAccount> accounts = accountsById(
      finance.snapshot.accounts,
    );
    if (finance.transactions.isEmpty) {
      return NexoScaffold(
        onRefresh: refresh,
        header: header,
        fill: NexoEmptyState(
          icon: Icons.receipt_long_rounded,
          title: l10n.activityEmptyTitle,
          message: l10n.activityEmptyMessage,
          action: NexoPrimaryButton(
            label: l10n.transactionAdd,
            icon: Icons.add_rounded,
            onPressed: () => const TransactionNewRoute().push(context),
          ),
        ),
      );
    }
    final ActivityFilterController filters = ref.read(
      activityFilterControllerProvider.notifier,
    );
    final List<Transaction> shown = filterTransactions(
      finance.transactions,
      filter: filter,
    );
    final List<({DateTime day, List<Transaction> items})> days = groupByDay(
      shown,
    );
    return NexoScaffold(
      onRefresh: refresh,
      header: header,
      children: <Widget>[
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SegmentedButton<TransactionKindFilter>(
              segments: <ButtonSegment<TransactionKindFilter>>[
                ButtonSegment<TransactionKindFilter>(
                  value: TransactionKindFilter.all,
                  label: Text(l10n.filterAll),
                ),
                ButtonSegment<TransactionKindFilter>(
                  value: TransactionKindFilter.income,
                  label: Text(l10n.filterIncome),
                ),
                ButtonSegment<TransactionKindFilter>(
                  value: TransactionKindFilter.expense,
                  label: Text(l10n.filterExpense),
                ),
              ],
              selected: <TransactionKindFilter>{filter.kind},
              showSelectedIcon: false,
              onSelectionChanged: (Set<TransactionKindFilter> selected) {
                final TransactionKindFilter kind = selected.single;
                // La categoría elegida puede no ser de este tipo.
                final bool keep =
                    filter.category == null ||
                    kind == TransactionKindFilter.all ||
                    filter.category!.isIncome ==
                        (kind == TransactionKindFilter.income);
                filters.set(
                  filter.copyWith(
                    kind: kind,
                    category: keep ? null : () => null,
                  ),
                );
              },
            ),
            const SizedBox(height: NexoSizes.gap),
            TextField(
              onChanged: (String query) =>
                  filters.set(filter.copyWith(query: query)),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.activitySearchHint,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: NexoSizes.gap),
            Wrap(
              spacing: NexoSizes.gap,
              children: <Widget>[
                InputChip(
                  avatar: Icon(categoryIcon(filter.category), size: 18),
                  label: Text(
                    filter.category == null
                        ? l10n.filterAnyCategory
                        : categoryLabel(l10n, filter.category!),
                  ),
                  onPressed: filter.kind == TransactionKindFilter.all
                      ? null
                      : () => _pickCategory(context, ref, filter: filter),
                  onDeleted: filter.category == null
                      ? null
                      : () =>
                            filters.set(filter.copyWith(category: () => null)),
                ),
              ],
            ),
            if (filter.kind == TransactionKindFilter.all)
              Text(
                l10n.filterCategoryHelp,
                style: NexoTypography.label.copyWith(
                  color: colors.textSecondary,
                ),
              ),
          ],
        ),
        if (days.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: NexoSizes.blockGap),
            child: NexoEmptyState(
              icon: Icons.search_off_rounded,
              title: l10n.activityNoResultsTitle,
              message: l10n.activityNoResultsMessage,
            ),
          ),
        for (final ({DateTime day, List<Transaction> items}) group in days)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                dayLabel(l10n, day: group.day, today: finance.snapshot.today),
                style: NexoTypography.label.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: NexoSizes.gap),
              NexoCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: NexoSizes.cardPadding,
                  vertical: NexoSizes.gap / 2,
                ),
                child: Column(
                  children: <Widget>[
                    for (final Transaction t in group.items)
                      TransactionTile(
                        transaction: t,
                        account: accounts[t.accountId],
                        onTap: () =>
                            TransactionDetailRoute(id: t.id).push(context),
                      ),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }
}
