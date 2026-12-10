import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/loans/domain/entities/loan.dart';
import 'package:nexo/features/loans/presentation/providers/loans/loans_provider.dart';
import 'package:nexo/features/planning/presentation/helpers/planning_helpers.dart';
import 'package:nexo/features/planning/presentation/providers/planning/planning_provider.dart';
import 'package:nexo/features/transactions/application/use_cases/annotate_transaction_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/convert_to_transfer_use_case.dart';
import 'package:nexo/features/transactions/domain/entities/account_share.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/domain/services/confirmed_balance.dart';
import 'package:nexo/features/transactions/presentation/helpers/bank_identity.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_state.dart';
import 'package:nexo/features/transactions/presentation/widgets/account_split_sheet.dart';
import 'package:nexo/features/transactions/presentation/widgets/bank_mark.dart';
import 'package:nexo/features/transactions/presentation/widgets/category_sheet.dart';
import 'package:nexo/features/transactions/presentation/widgets/quick_transaction_sheet.dart';
import 'package:nexo/shared/application/services/unique_key.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_sheet.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';
import 'package:nexo/shared/presentation/widgets/nexo_text_edit_sheet.dart';

/// Detalle de un movimiento: lo que llegó (no se edita), la categoría y la
/// nota del hogar, la fecha y la hora, de qué cuentas salió (puede estar
/// dividido, ADR-026) y eliminarlo.
class TransactionDetailScreen extends ConsumerWidget {
  const TransactionDetailScreen({super.key, required this.transactionId});

  final String transactionId;

  void _showError(
    BuildContext context, {
    required ScaffoldMessengerState messenger,
    required Failure failure,
  }) => messenger.showSnackBar(
    SnackBar(
      content: Text(financeFailureMessage(context.l10n, failure: failure)),
    ),
  );

  Future<void> _changeCategory(
    BuildContext context,
    WidgetRef ref, {
    required Transaction transaction,
  }) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final AppLocalizations l10n = context.l10n;
    final TransactionCategory? picked = await showCategorySheet(
      context: context,
      income: transaction.direction == TransactionDirection.incoming,
      selected: transaction.category,
    );
    if (picked == null || picked == transaction.category) return;
    final Result<void> result = await ref
        .read(financeControllerProvider.notifier)
        .annotate(
          transaction: transaction,
          category: picked,
          note: transaction.note,
        );
    if (!context.mounted) return;
    switch (result) {
      case Ok<void>():
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.transactionCategoryLearned)),
        );
      case Err<void>(:final Failure failure):
        _showError(context, messenger: messenger, failure: failure);
    }
  }

  Future<void> _editNote(
    BuildContext context,
    WidgetRef ref, {
    required Transaction transaction,
  }) async {
    final AppLocalizations l10n = context.l10n;
    await showTextEditSheet(
      context: context,
      title: l10n.transactionNoteLabel,
      label: l10n.transactionNoteLabel,
      initialValue: transaction.note,
      maxLength: AnnotateTransactionUseCase.maxNoteLength,
      onSave: (String note) async {
        final Result<void> result = await ref
            .read(financeControllerProvider.notifier)
            .annotate(
              transaction: transaction,
              category: transaction.classification == Classification.user
                  ? transaction.category
                  : null,
              note: note,
            );
        return switch (result) {
          Ok<void>() => null,
          Err<void>(:final Failure failure) => financeFailureMessage(
            l10n,
            failure: failure,
          ),
        };
      },
    );
  }

  /// Pide confirmación mostrando qué se elimina y su valor, y lo elimina
  /// con todo su grupo (ADR-026).
  Future<void> _delete(
    BuildContext context,
    WidgetRef ref, {
    required Transaction transaction,
    required Money total,
    required int parts,
  }) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final List<String> notes = <String>[
      l10n.transactionDeleteConfirmMessage(
        transaction.description.isEmpty
            ? l10n.transactionNoDescription
            : transaction.description,
        formatMoney(money: total, locale: l10n.localeName, showDecimals: false),
      ),
      if (transaction.isTransfer) l10n.transactionDeleteTransfer,
      if (transaction.isSplit) l10n.transactionDeleteSplit(parts),
      if (transaction.source != TransactionSource.manual)
        l10n.transactionDeleteBank,
    ];
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.transactionDeleteConfirmTitle),
        content: Text(notes.join('\n\n')),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.transactionDeleteAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final Result<void> result = await ref
        .read(financeControllerProvider.notifier)
        .delete(transaction);
    if (!context.mounted) return;
    switch (result) {
      case Ok<void>():
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.transactionDeleteDone)),
        );
        context.pop();
      case Err<void>(:final Failure failure):
        _showError(context, messenger: messenger, failure: failure);
    }
  }

  /// Divide el movimiento entre cuentas o cambia su división.
  Future<void> _split(
    BuildContext context,
    WidgetRef ref, {
    required Transaction transaction,
    required List<Transaction> parts,
    required Money total,
    required List<FinancialAccount> accounts,
  }) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final List<AccountShare>? shares = await showAccountSplitSheet(
      context: context,
      title: transaction.isSplit ? l10n.splitChange : l10n.splitAction,
      total: total,
      accounts: accounts,
      initial: <AccountShare>[
        for (final Transaction p in parts)
          AccountShare(accountId: p.accountId, amount: p.amount),
      ],
    );
    if (shares == null || !context.mounted) return;
    final Result<void> result = await ref
        .read(financeControllerProvider.notifier)
        .split(
          transaction: transaction,
          total: total,
          shares: shares,
          idempotencyKey: ref.read(uniqueKeyProvider)(),
        );
    if (!context.mounted) return;
    switch (result) {
      case Ok<void>():
        messenger.showSnackBar(SnackBar(content: Text(l10n.splitSaved)));
        // Lo que se veía (el original o una parte) se reemplazó: se vuelve
        // a la lista, donde está entero.
        context.pop();
      case Err<void>(:final Failure failure):
        _showError(context, messenger: messenger, failure: failure);
    }
  }

  Future<void> _distribute(
    BuildContext context,
    WidgetRef ref, {
    required Transaction transaction,
  }) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final AppLocalizations l10n = context.l10n;
    final Result<String> result = await ref
        .read(planningControllerProvider.notifier)
        .prepareDistribution(transaction.id);
    if (!context.mounted) return;
    switch (result) {
      case Ok<String>(:final String value):
        await ref.read(planningControllerProvider.future);
        if (context.mounted) {
          await DistributionRoute(id: value).push<void>(context);
        }
      case Err<String>(:final Failure failure):
        messenger.showSnackBar(
          SnackBar(
            content: Text(planningFailureMessage(l10n, failure: failure)),
          ),
        );
    }
  }

  Future<void> _convert(
    BuildContext context,
    WidgetRef ref, {
    required Transaction transaction,
    required List<FinancialAccount> others,
  }) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool incoming =
        transaction.direction == TransactionDirection.incoming;
    final FinancialAccount? other = await showNexoBottomSheet<FinancialAccount>(
      context: context,
      title: l10n.convertTransferTitle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            incoming
                ? l10n.convertTransferMessageIn
                : l10n.convertTransferMessageOut,
            style: NexoTypography.listRow.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          const SizedBox(height: NexoSizes.gap),
          for (final FinancialAccount account in others)
            Builder(
              builder: (BuildContext context) => ListTile(
                leading: Icon(accountIcon(account.kind)),
                title: Text(account.name),
                onTap: () => Navigator.of(context).pop(account),
              ),
            ),
        ],
      ),
    );
    if (other == null || !context.mounted) return;
    final Result<void> result = await ref
        .read(financeControllerProvider.notifier)
        .convertToTransfer(transaction: transaction, otherAccountId: other.id);
    if (!context.mounted) return;
    switch (result) {
      case Ok<void>():
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.convertTransferDone)),
        );
      case Err<void>(:final Failure failure):
        _showError(context, messenger: messenger, failure: failure);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final FinanceState? finance = ref.watch(financeControllerProvider).value;
    final Transaction? t = finance?.byId(transactionId);
    final Widget body;
    if (finance == null) {
      body = const NexoLoadingView();
    } else if (t == null) {
      body = Center(
        child: NexoErrorView(message: l10n.financeErrorTransaction),
      );
    } else {
      body = _details(context, ref, finance: finance, t: t);
    }
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NexoSizes.gutter),
          child: Column(
            children: <Widget>[
              const SizedBox(height: NexoSizes.gap),
              NexoAppBar(
                leading: NexoHeaderButton(
                  icon: LucideIcons.arrowLeft,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => context.pop(),
                ),
                center: const SizedBox.shrink(),
                trailing: t != null && t.canEdit
                    ? NexoHeaderButton(
                        icon: LucideIcons.pencil,
                        tooltip: l10n.transactionEdit,
                        onPressed: () =>
                            showQuickTransactionSheet(context, editing: t),
                      )
                    : null,
              ),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }

  /// El cuerpo: el movimiento arriba (icono, nombre, valor y categoría), sus
  /// datos en una lista, lo que se puede hacer con él y, al final, anular.
  Widget _details(
    BuildContext context,
    WidgetRef ref, {
    required FinanceState finance,
    required Transaction t,
  }) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    FinancialAccount? accountOf(String? id) => finance.snapshot.accounts
        .where((FinancialAccount a) => a.id == id)
        .firstOrNull;
    final FinancialAccount? account = accountOf(t.accountId);
    // Las demás puntas de la transferencia dicen de dónde salió (de una o
    // varias cuentas) y a dónde llegó la plata.
    final List<Transaction> legs = finance.legsOf(t);
    final List<Transaction> sources = <Transaction>[
      for (final Transaction o in legs)
        if (o.direction == TransactionDirection.outgoing) o,
    ];
    final Transaction? target = legs
        .where((Transaction o) => o.direction == TransactionDirection.incoming)
        .firstOrNull;
    // Un movimiento dividido se ve entero: el total y lo que puso cada
    // cuenta.
    final List<Transaction> parts = finance.partsOf(t);
    final Money total = parts.fold(
      Money.zero(currency: t.amount.currency),
      (Money sum, Transaction p) => sum + p.amount,
    );
    final bool posted = t.status == TransactionStatus.posted;
    final bool linkable = posted && !t.isSplit;
    String money(Money m) =>
        formatMoney(money: m, locale: l10n.localeName, showDecimals: false);
    final DateTime? time = t.time;
    final DateTime? arrived =
        t.occurredAt != null && t.source != TransactionSource.manual
        ? bogotaClock(t.createdAt)
        : null;
    final Loan? loan = t.isLoan
        ? ref.watch(loansControllerProvider).value?.byTransaction(t.id)
        : null;
    final FinancialAccount? to = accountOf(target?.accountId);
    final bool categorized = !t.isTransfer && !t.isLoan;
    final bool income =
        categorized && t.direction == TransactionDirection.incoming;
    final List<Widget> actions = <Widget>[
      if (t.canSplit && finance.snapshot.accounts.length > 1)
        NexoListRow(
          title: t.isSplit ? l10n.splitChange : l10n.splitAction,
          subtitle: l10n.splitHelp,
          icon: LucideIcons.split,
          onTap: () => _split(
            context,
            ref,
            transaction: t,
            parts: parts,
            total: total,
            accounts: finance.snapshot.accounts,
          ),
        ),
      if (t.type == TransactionType.income && linkable)
        NexoListRow(
          title: l10n.distributionPrepare,
          subtitle: l10n.detailDistributeHelp,
          icon: LucideIcons.zap,
          onTap: () => _distribute(context, ref, transaction: t),
        ),
      if (ConvertToTransferUseCase.canConvert(t) &&
          finance.snapshot.accounts.length > 1)
        NexoListRow(
          title: l10n.convertTransfer,
          subtitle: l10n.detailTransferHelp,
          icon: LucideIcons.repeat,
          onTap: () => _convert(
            context,
            ref,
            transaction: t,
            others: <FinancialAccount>[
              for (final FinancialAccount a in finance.snapshot.accounts)
                if (a.id != t.accountId) a,
            ],
          ),
        ),
      if (linkable && t.type == TransactionType.expense)
        NexoListRow(
          title: l10n.transactionToLoan,
          subtitle: l10n.detailLoanHelp,
          icon: LucideIcons.users,
          onTap: () => LoanNewRoute(transactionId: t.id).push<void>(context),
        ),
      if (linkable && t.type == TransactionType.income)
        NexoListRow(
          title: l10n.transactionToRepayment,
          subtitle: l10n.detailRepaymentHelp,
          icon: LucideIcons.users,
          onTap: () => LoanIncomeRoute(transactionId: t.id).push<void>(context),
        ),
    ];
    return ListView(
      padding: const EdgeInsets.only(
        top: NexoSizes.gap,
        bottom: NexoSizes.blockGap,
      ),
      children: <Widget>[
        _Hero(
          icon: t.isLoan
              ? LucideIcons.users
              : t.isTransfer
              ? LucideIcons.repeat
              : categoryIcon(t.category),
          iconColor: income ? colors.success : null,
          title: t.description.isNotEmpty
              ? t.description
              : t.isLoan
              ? l10n.transactionKindLoanOut
              : t.isTransfer
              ? l10n.transactionKindTransfer
              : l10n.transactionNoDescription,
          reversed: t.isReversed,
          amount: NexoAmount(
            money: t.direction == TransactionDirection.incoming
                ? total
                : -total,
            signed: true,
            colorBySign: !t.isReversed && categorized,
            showDecimals: false,
            size: NexoAmountSize.hero,
          ),
          category: categorized
              ? _CategoryChip(
                  label: t.category == null
                      ? l10n.categoryNone
                      : categoryLabel(l10n, t.category!),
                  onTap: t.isReversed
                      ? null
                      : () => _changeCategory(context, ref, transaction: t),
                )
              : null,
          caption: categorized && t.category != null
              ? toBeginningOfSentenceCase(
                  _classificationLabel(l10n, t.classification),
                )
              : null,
        ),
        if (t.isSplit) ...<Widget>[
          const SizedBox(height: NexoSizes.gap),
          Text(
            l10n.splitPartsTitle(parts.length),
            textAlign: TextAlign.center,
            style: NexoTypography.helper.copyWith(color: colors.textSecondary),
          ),
        ],
        if (t.isTransfer || t.isReversed) ...<Widget>[
          const SizedBox(height: NexoSizes.gap),
          Text(
            t.isReversed ? l10n.transactionReversedHelp : l10n.transferHelp,
            textAlign: TextAlign.center,
            style: NexoTypography.helper.copyWith(
              color: t.isReversed ? colors.warning : colors.textSecondary,
            ),
          ),
        ],
        const SizedBox(height: NexoSizes.blockGap),
        NexoGroupedList(
          children: <Widget>[
            if (loan != null)
              NexoListRow(
                title: l10n.transactionLoanLink(loan.borrower),
                icon: LucideIcons.users,
                onTap: () => LoanDetailRoute(id: loan.id).push<void>(context),
              ),
            if (t.isTransfer) ...<Widget>[
              for (final Transaction source in sources)
                if (accountOf(source.accountId) case final FinancialAccount a?)
                  sources.length > 1
                      ? _DetailRow(
                          label: l10n.transferFromManyLabel(a.name),
                          value: money(source.amount),
                          leading: _AccountMark(account: a),
                        )
                      : _DetailRow(
                          label: l10n.transferFromLabel,
                          value: a.name,
                          leading: _AccountMark(account: a),
                        ),
              if (to != null)
                _DetailRow(
                  label: l10n.transferToLabel,
                  value: to.name,
                  leading: _AccountMark(account: to),
                ),
            ] else if (t.isSplit)
              for (final Transaction part in parts)
                if (accountOf(part.accountId) case final FinancialAccount a?)
                  _DetailRow(
                    label: a.name,
                    value: money(part.amount),
                    leading: _AccountMark(account: a),
                  )
                else
                  const SizedBox.shrink()
            else if (account != null)
              _DetailRow(
                label: income
                    ? l10n.transactionIncomeAccountLabel
                    : l10n.transactionSourceAccountLabel,
                value: account.name,
                leading: _AccountMark(account: account),
                onTap: t.canEdit
                    ? () => showQuickTransactionSheet(context, editing: t)
                    : null,
              ),
            _DetailRow(
              label: time == null
                  ? l10n.transactionDateLabel
                  : l10n.transactionDateTimeLabel,
              value: time == null
                  ? dayLabel(
                      l10n,
                      day: t.occurredOn,
                      today: finance.snapshot.today,
                    )
                  : l10n.transactionDateTimeValue(
                      dayLabel(
                        l10n,
                        day: t.occurredOn,
                        today: finance.snapshot.today,
                      ),
                      DateFormat.jm(l10n.localeName).format(time),
                    ),
            ),
            // Lo del banco: cuándo llegó a NEXO, si no es la misma hora.
            if (arrived != null && time != null && arrived != time)
              _DetailRow(
                label: l10n.transactionArrivedLabel,
                value: l10n.transactionDateTimeValue(
                  dayLabel(l10n, day: arrived, today: finance.snapshot.today),
                  DateFormat.jm(l10n.localeName).format(arrived),
                ),
              ),
            _DetailRow(
              label: l10n.transactionSourceLabel,
              value: sourceLabel(l10n, t.source),
            ),
            _DetailRow(
              label: l10n.quickNoteTitle,
              value: t.note.isEmpty ? l10n.detailAddNote : t.note,
              accent: t.note.isEmpty,
              onTap: () => _editNote(context, ref, transaction: t),
            ),
          ],
        ),
        if (posted &&
            account != null &&
            inConfirmedBalance(t, account: account))
          Padding(
            padding: const EdgeInsets.fromLTRB(
              NexoSizes.cardPadding,
              NexoSizes.small,
              NexoSizes.cardPadding,
              0,
            ),
            child: Text(
              l10n.transactionInConfirmedBalance(
                account.name,
                DateFormat(
                  'd MMM',
                  l10n.localeName,
                ).format(confirmedDay(account)!),
              ),
              style: NexoTypography.helper.copyWith(color: colors.warning),
            ),
          ),
        if (actions.isNotEmpty) ...<Widget>[
          const SizedBox(height: NexoSizes.blockGap),
          NexoGroupedList(children: actions),
        ],
        if (t.canDelete) ...<Widget>[
          const SizedBox(height: NexoSizes.gap),
          Center(
            child: NexoDestructiveButton(
              label: l10n.transactionDelete,
              onPressed: () => _delete(
                context,
                ref,
                transaction: t,
                total: total,
                parts: parts.length,
              ),
            ),
          ),
        ] else ...<Widget>[
          const SizedBox(height: NexoSizes.gap),
          Text(
            l10n.transactionLoanDeleteHelp,
            textAlign: TextAlign.center,
            style: NexoTypography.helper.copyWith(color: colors.textSecondary),
          ),
        ],
      ],
    );
  }

  String _classificationLabel(AppLocalizations l10n, Classification how) =>
      switch (how) {
        Classification.user => l10n.classificationUser,
        Classification.history => l10n.classificationHistory,
        Classification.rule => l10n.classificationRule,
        Classification.ai => l10n.classificationAi,
        Classification.unclassified => l10n.categoryNone,
      };
}

/// Marca del banco de una cuenta, pequeña, junto a su nombre.
class _AccountMark extends StatelessWidget {
  const _AccountMark({required this.account});

  final FinancialAccount account;

  @override
  Widget build(BuildContext context) => BankMark(
    identity: accountIdentity(account: account, colors: context.colors),
    size: 20,
  );
}

/// Arriba del detalle: el icono en caja, el nombre, el valor grande y la
/// categoría, todo centrado.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.icon,
    required this.title,
    required this.amount,
    required this.reversed,
    this.iconColor,
    this.category,
    this.caption,
  });

  final IconData icon;
  final Color? iconColor;
  final String title;
  final Widget amount;
  final bool reversed;
  final Widget? category;

  /// Cómo se eligió la categoría (por ustedes, por el historial…).
  final String? caption;

  static const double _box = 56;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final String? how = caption;
    return Column(
      children: <Widget>[
        Container(
          width: _box,
          height: _box,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Icon(icon, size: 24, color: iconColor ?? colors.textPrimary),
        ),
        const SizedBox(height: NexoSizes.small + 2),
        Text(
          title,
          textAlign: TextAlign.center,
          style: NexoTypography.cardTitle.copyWith(
            color: colors.textPrimary,
            decoration: reversed ? TextDecoration.lineThrough : null,
          ),
        ),
        const SizedBox(height: NexoSizes.small + 2),
        FittedBox(fit: BoxFit.scaleDown, child: amount),
        if (category case final Widget chip?) ...<Widget>[
          const SizedBox(height: NexoSizes.small + 2),
          chip,
        ],
        if (how != null) ...<Widget>[
          const SizedBox(height: NexoSizes.tight),
          Text(
            how,
            style: NexoTypography.label.copyWith(
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

/// La categoría del movimiento en una píldora que abre el selector.
class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return Material(
      color: colors.surfaceElevated,
      shape: const StadiumBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 36),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: NexoSizes.gap),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  label,
                  style: NexoTypography.label.copyWith(
                    fontSize: 13,
                    color: colors.textPrimary,
                  ),
                ),
                if (onTap != null) ...<Widget>[
                  const SizedBox(width: 6),
                  Icon(
                    LucideIcons.chevronDown,
                    size: 14,
                    color: colors.textPrimary,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Un dato del movimiento: la etiqueta a la izquierda y el valor a la
/// derecha (en el acento si es una acción, como «Añadir»).
class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.leading,
    this.accent = false,
    this.onTap,
  });

  final String label;
  final String value;
  final Widget? leading;
  final bool accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 50),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: NexoSizes.cardPadding,
            vertical: NexoSizes.gap,
          ),
          child: Row(
            children: <Widget>[
              Text(
                label,
                style: NexoTypography.listRow.copyWith(
                  fontSize: 14,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(width: NexoSizes.gap),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    if (leading case final Widget leading?) ...<Widget>[
                      leading,
                      const SizedBox(width: NexoSizes.small),
                    ],
                    Flexible(
                      child: Text(
                        value,
                        textAlign: TextAlign.end,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: NexoTypography.listRow.copyWith(
                          fontWeight: FontWeight.w600,
                          color: accent ? colors.secondary : colors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
