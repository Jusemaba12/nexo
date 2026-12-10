import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/sources/presentation/widgets/bank_email_widgets.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/domain/services/transaction_filter.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/activity_filter/activity_filter_provider.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_state.dart';
import 'package:nexo/features/transactions/presentation/widgets/quick_transaction_sheet.dart';
import 'package:nexo/features/transactions/presentation/widgets/transaction_row.dart';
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
import 'package:nexo/shared/presentation/widgets/nexo_bottom_sheet.dart';
import 'package:nexo/shared/presentation/widgets/nexo_empty_state.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_month_picker.dart';
import 'package:nexo/shared/presentation/widgets/nexo_pill.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';
import 'package:nexo/shared/presentation/widgets/nexo_section_label.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';

/// Movimientos (NEXO 3): el mes a la derecha del título, la búsqueda, los
/// filtros en píldoras (todos, gastos, ingresos, la categoría con un tipo
/// elegido y la cuenta), lo que entró y salió en el mes, el aviso de los
/// correos del banco por confirmar y los movimientos por día en listas
/// agrupadas con el total de cada día. Se registra con el «+» de la barra.
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<FinanceState> finance = ref.watch(
      financeControllerProvider,
    );
    final Future<void> Function() refresh = ref
        .read(financeControllerProvider.notifier)
        .refresh;
    return switch (finance) {
      AsyncValue<FinanceState>(:final FinanceState value?) => _ActivityContent(
        finance: value,
      ),
      AsyncError<FinanceState>() => NexoScaffold(
        onRefresh: refresh,
        header: NexoTabHeader(title: l10n.tabActivity),
        fill: NexoErrorView(onRetry: refresh),
      ),
      _ => NexoScaffold(
        onRefresh: refresh,
        header: NexoTabHeader(title: l10n.tabActivity),
        fill: const NexoLoadingView(),
      ),
    };
  }
}

class _ActivityContent extends ConsumerWidget {
  const _ActivityContent({required this.finance});

  final FinanceState finance;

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
    final NexoColors colors = context.colors;
    final Future<void> Function() refresh = ref
        .read(financeControllerProvider.notifier)
        .refresh;
    final DateTime today = finance.snapshot.today;
    final DateTime currentMonth = DateTime(today.year, today.month);
    final TransactionFilter stored = ref.watch(
      activityFilterControllerProvider,
    );
    final TransactionFilter filter = stored.month == null
        ? stored.copyWith(month: currentMonth)
        : stored;
    final DateTime month = filter.month!;
    final ActivityFilterController filters = ref.read(
      activityFilterControllerProvider.notifier,
    );
    final List<FinancialAccount> accountList = finance.snapshot.accounts;
    final Map<String, FinancialAccount> accounts = accountsById(accountList);
    final String monthName = DateFormat('MMMM', l10n.localeName).format(month);
    final Widget header = NexoTabHeader(
      title: l10n.tabActivity,
      action: NexoMonthButton(
        month: month,
        onTap: () => _pickMonth(context, filters, filter: filter),
      ),
    );

    if (finance.transactions.isEmpty) {
      return NexoScaffold(
        onRefresh: refresh,
        header: NexoTabHeader(title: l10n.tabActivity),
        // Los correos del banco se revisan aunque aún no haya movimientos.
        children: <Widget>[
          const BankReviewBanner(),
          NexoEmptyState(
            icon: LucideIcons.fileText,
            title: l10n.activityEmptyTitle,
            message: l10n.activityEmptyMessage,
            actionLabel: l10n.transactionAdd,
            actionIcon: LucideIcons.plus,
            onAction: () => showQuickTransactionSheet(context),
          ),
        ],
      );
    }

    final List<({DateTime day, List<Transaction> items})> days = groupByDay(
      filterTransactions(finance.transactions, filter: filter),
    );
    final ({Money income, Money expense}) flows = monthFlows(
      finance.transactions,
      month: month,
    );
    final FinancialAccount? account = accounts[filter.accountId];
    return NexoScaffold(
      onRefresh: refresh,
      header: header,
      children: <Widget>[
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _SearchField(
              initial: filter.query,
              hint: l10n.activitySearchHint,
              onChanged: (String query) =>
                  filters.set(filter.copyWith(query: query)),
            ),
            const SizedBox(height: NexoSizes.small),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(
                spacing: NexoSizes.small,
                children: <Widget>[
                  for (final (TransactionKindFilter kind, String label)
                      in <(TransactionKindFilter, String)>[
                        (TransactionKindFilter.all, l10n.filterAll),
                        (TransactionKindFilter.expense, l10n.filterExpense),
                        (TransactionKindFilter.income, l10n.filterIncome),
                      ])
                    NexoPill(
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
                    NexoPill(
                      label: filter.category == null
                          ? l10n.filterCategory
                          : categoryLabel(l10n, filter.category!),
                      trailingIcon: LucideIcons.chevronDown,
                      selected: filter.category != null,
                      onTap: () =>
                          _pickCategory(context, filters, filter: filter),
                    ),
                  if (accountList.length > 1)
                    NexoPill(
                      label: account?.name ?? l10n.filterAccount,
                      trailingIcon: LucideIcons.chevronDown,
                      selected: account != null,
                      onTap: () => _pickAccount(
                        context,
                        filters,
                        filter: filter,
                        accounts: accountList,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: NexoSizes.gap,
          children: <Widget>[
            _MonthFlows(
              inLabel: l10n.activityMonthIn(monthName),
              outLabel: l10n.activityMonthOut(monthName),
              income: flows.income,
              expense: flows.expense,
            ),
            const BankReviewBanner(),
          ],
        ),
        if (days.isEmpty)
          NexoEmptyState(
            icon: LucideIcons.search,
            title: l10n.activityNoResultsTitle,
            message: l10n.activityNoResultsMessage,
          ),
        for (final ({DateTime day, List<Transaction> items}) group in days)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _DayLabel(
                label: dayLabel(l10n, day: group.day, today: today),
                net: dayNet(group.items),
                positive: colors.success,
              ),
              const SizedBox(height: NexoSizes.small),
              NexoGroupedList(
                children: <Widget>[
                  for (final TransactionEntry e
                      in filter.accountId == null
                          ? collapseSplits(group.items)
                          : singleEntries(group.items))
                    TransactionRow(
                      transaction: e.transaction,
                      account: accounts[e.transaction.accountId],
                      total: e.total,
                      accounts: e.accounts,
                      onTap: () =>
                          TransactionDetailRoute(id: e.transaction.id)
                              .push(context),
                    ),
                ],
              ),
            ],
          ),
      ],
    );
  }

  Future<void> _pickMonth(
    BuildContext context,
    ActivityFilterController filters, {
    required TransactionFilter filter,
  }) async {
    final DateTime? picked = await showNexoMonthPicker(
      context,
      months: activeMonths(finance.transactions, today: finance.snapshot.today),
      selected: filter.month!,
    );
    if (picked != null) filters.set(filter.copyWith(month: picked));
  }

  Future<void> _pickCategory(
    BuildContext context,
    ActivityFilterController filters, {
    required TransactionFilter filter,
  }) async {
    final AppLocalizations l10n = context.l10n;
    final ({TransactionCategory? value})? picked =
        await showNexoBottomSheet<({TransactionCategory? value})>(
          context: context,
          title: l10n.categoryChoose,
          child: Builder(
            builder: (BuildContext context) => NexoGroupedList(
              children: <Widget>[
                for (final TransactionCategory? c in <TransactionCategory?>[
                  null,
                  ...TransactionCategory.forIncome(
                    income: filter.kind == TransactionKindFilter.income,
                  ),
                ])
                  NexoListRow(
                    title: c == null
                        ? l10n.filterAllCategories
                        : categoryLabel(l10n, c),
                    icon: c == null ? LucideIcons.layoutGrid : categoryIcon(c),
                    showChevron: false,
                    trailing: c == filter.category
                        ? const NexoCheckMark()
                        : null,
                    onTap: () => Navigator.of(context).pop((value: c)),
                  ),
              ],
            ),
          ),
        );
    if (picked != null) {
      filters.set(filter.copyWith(category: () => picked.value));
    }
  }

  Future<void> _pickAccount(
    BuildContext context,
    ActivityFilterController filters, {
    required TransactionFilter filter,
    required List<FinancialAccount> accounts,
  }) async {
    final AppLocalizations l10n = context.l10n;
    final ({String? value})? picked =
        await showNexoBottomSheet<({String? value})>(
          context: context,
          title: l10n.quickChooseAccount,
          child: Builder(
            builder: (BuildContext context) => NexoGroupedList(
              children: <Widget>[
                for (final FinancialAccount? a in <FinancialAccount?>[
                  null,
                  ...accounts,
                ])
                  NexoListRow(
                    title: a?.name ?? l10n.filterAllAccounts,
                    subtitle: a == null ? null : accountKindLabel(l10n, a.kind),
                    icon: a == null
                        ? LucideIcons.layoutGrid
                        : accountIcon(a.kind),
                    showChevron: false,
                    trailing: a?.id == filter.accountId
                        ? const NexoCheckMark()
                        : null,
                    onTap: () => Navigator.of(context).pop((value: a?.id)),
                  ),
              ],
            ),
          ),
        );
    if (picked != null) {
      filters.set(filter.copyWith(accountId: () => picked.value));
    }
  }
}

/// Búsqueda sobre la superficie, con la lupa a la izquierda.
class _SearchField extends StatefulWidget {
  const _SearchField({
    required this.initial,
    required this.hint,
    required this.onChanged,
  });

  final String initial;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  late final TextEditingController _text = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(NexoSizes.radiusList),
      borderSide: BorderSide.none,
    );
    return TextField(
      controller: _text,
      onChanged: widget.onChanged,
      textInputAction: TextInputAction.search,
      style: NexoTypography.text.copyWith(color: colors.textPrimary),
      decoration: InputDecoration(
        hintText: widget.hint,
        isDense: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        prefixIcon: Icon(
          LucideIcons.search,
          size: 18,
          color: colors.textSecondary,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border,
      ),
    );
  }
}

/// Lo que entró y salió en el mes, en una franja partida.
class _MonthFlows extends StatelessWidget {
  const _MonthFlows({
    required this.inLabel,
    required this.outLabel,
    required this.income,
    required this.expense,
  });

  final String inLabel;
  final String outLabel;
  final Money income;
  final Money expense;

  static const double _radius = 18;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    Widget half(String label, Money amount, {Color? color}) => Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: NexoSizes.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: NexoTypography.label.copyWith(
                fontWeight: FontWeight.w400,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: NexoAmount(
                money: amount,
                size: NexoAmountSize.tile,
                showDecimals: false,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: NexoSizes.gap),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(_radius),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            half(inLabel, income, color: colors.success),
            VerticalDivider(width: 1, thickness: 1, color: colors.divider),
            half(outLabel, expense),
          ],
        ),
      ),
    );
  }
}

/// El día y su total (lo que entró menos lo que salió), sobre su lista.
class _DayLabel extends StatelessWidget {
  const _DayLabel({
    required this.label,
    required this.net,
    required this.positive,
  });

  final String label;
  final Money net;
  final Color positive;

  @override
  Widget build(BuildContext context) => NexoSectionLabel(
    text: label,
    trailing: net.isZero
        ? null
        : formatMoney(
            money: net,
            locale: context.l10n.localeName,
            signed: true,
            showDecimals: false,
          ),
    trailingColor: net.isPositive ? positive : null,
  );
}
