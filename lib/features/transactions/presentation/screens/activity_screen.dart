import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:nexo/features/sources/presentation/widgets/bank_email_widgets.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/domain/services/transaction_filter.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/activity_filter/activity_filter_provider.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_state.dart';
import 'package:nexo/features/transactions/presentation/widgets/category_sheet.dart';
import 'package:nexo/features/transactions/presentation/widgets/quick_transaction_sheet.dart';
import 'package:nexo/features/transactions/presentation/widgets/transaction_tile.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/navigation/nexo_tab_header.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_choice_pill.dart';
import 'package:nexo/shared/presentation/widgets/nexo_empty_state.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';

/// Movimientos (NEXO 2.0): búsqueda siempre a mano, filtros en píldoras
/// (todos, gastos, ingresos y, con un tipo elegido, la categoría), lo que
/// entró y salió en el mes, y los movimientos por día con el total de cada
/// día. Se registra con el «+» de la barra.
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

  /// La categoría elegida sigue valiendo con el tipo [kind].
  static bool _keepsCategory(
    TransactionFilter filter, {
    required TransactionKindFilter kind,
  }) =>
      filter.category == null ||
      (kind != TransactionKindFilter.all &&
          filter.category!.isIncome == (kind == TransactionKindFilter.income));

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
        NexoTabHeader(title: l10n.tabActivity),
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
          icon: FeatherIcons.fileText,
          title: l10n.activityEmptyTitle,
          message: l10n.activityEmptyMessage,
          action: NexoPrimaryButton(
            label: l10n.transactionAdd,
            icon: FeatherIcons.plus,
            onPressed: () => showQuickTransactionSheet(context),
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
            TextField(
              onChanged: (String query) =>
                  filters.set(filter.copyWith(query: query)),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.activitySearchHint,
                prefixIcon: const Icon(FeatherIcons.search),
              ),
            ),
            const SizedBox(height: NexoSizes.gap),
            NexoChoiceRow(
              children: <Widget>[
                for (final (TransactionKindFilter kind, String label)
                    in <(TransactionKindFilter, String)>[
                      (TransactionKindFilter.all, l10n.filterAll),
                      (TransactionKindFilter.expense, l10n.filterExpense),
                      (TransactionKindFilter.income, l10n.filterIncome),
                    ])
                  NexoChoicePill(
                    label: label,
                    selected: filter.kind == kind,
                    // La categoría elegida puede no ser de este tipo.
                    onTap: () => filters.set(
                      filter.copyWith(
                        kind: kind,
                        category: _keepsCategory(filter, kind: kind)
                            ? null
                            : () => null,
                      ),
                    ),
                  ),
                if (filter.kind != TransactionKindFilter.all)
                  NexoChoicePill(
                    label: filter.category == null
                        ? l10n.filterCategory
                        : categoryLabel(l10n, filter.category!),
                    icon: categoryIcon(filter.category),
                    trailingIcon: filter.category == null
                        ? FeatherIcons.chevronDown
                        : null,
                    selected: filter.category != null,
                    onTap: () => _pickCategory(context, ref, filter: filter),
                    clearTooltip: MaterialLocalizations.of(context)
                        .deleteButtonTooltip,
                    onClear: filter.category == null
                        ? null
                        : () => filters.set(
                            filter.copyWith(category: () => null),
                          ),
                  ),
              ],
            ),
          ],
        ),
        _MonthSummary(snapshot: finance.snapshot),
        if (days.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: NexoSizes.blockGap),
            child: NexoEmptyState(
              icon: FeatherIcons.search,
              title: l10n.activityNoResultsTitle,
              message: l10n.activityNoResultsMessage,
            ),
          ),
        for (final ({DateTime day, List<Transaction> items}) group in days)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _DayHeader(
                label: dayLabel(
                  l10n,
                  day: group.day,
                  today: finance.snapshot.today,
                ),
                net: dayNet(group.items),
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

/// Lo que entró y salió en el mes, en dos tarjetas.
class _MonthSummary extends StatelessWidget {
  const _MonthSummary({required this.snapshot});

  final FinancialSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final String month = DateFormat(
      'MMMM',
      l10n.localeName,
    ).format(snapshot.monthStart);
    Widget box(String label, Money amount, {Color? color}) => Expanded(
      child: NexoCard(
        padding: const EdgeInsets.symmetric(
          horizontal: NexoSizes.cardPadding * 0.8,
          vertical: NexoSizes.gap * 1.2,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: NexoTypography.label.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: NexoSizes.tight),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: NexoAmount(
                money: amount,
                size: NexoAmountSize.list,
                showDecimals: false,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
    return Row(
      children: <Widget>[
        box(
          l10n.activityMonthIn(month),
          snapshot.income,
          color: colors.success,
        ),
        const SizedBox(width: NexoSizes.gap),
        box(l10n.activityMonthOut(month), snapshot.expense),
      ],
    );
  }
}

/// El día y su total (lo que entró menos lo que salió).
class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.label, required this.net});

  final String label;
  final Money net;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final TextStyle style = NexoTypography.label.copyWith(
      color: colors.textSecondary,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NexoSizes.tight),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label, style: style)),
          if (!net.isZero)
            Text(
              formatMoney(
                money: net,
                locale: l10n.localeName,
                signed: true,
                showDecimals: false,
              ),
              style: style.copyWith(
                color: net.isPositive ? colors.success : colors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}
