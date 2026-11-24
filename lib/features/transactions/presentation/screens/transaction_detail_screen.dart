import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nexo/features/planning/presentation/helpers/planning_helpers.dart';
import 'package:nexo/features/planning/presentation/providers/planning/planning_provider.dart';
import 'package:nexo/features/transactions/application/use_cases/annotate_transaction_use_case.dart';
import 'package:nexo/features/transactions/application/use_cases/convert_to_transfer_use_case.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_state.dart';
import 'package:nexo/features/transactions/presentation/widgets/category_sheet.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_sheet.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';
import 'package:nexo/shared/presentation/widgets/nexo_text_edit_sheet.dart';

/// Detalle de un movimiento: lo que llegó (no se edita), la categoría y la
/// nota del hogar, y anularlo si se registró a mano.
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

  Future<void> _reverse(
    BuildContext context,
    WidgetRef ref, {
    required Transaction transaction,
  }) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.transactionReverseConfirmTitle),
        content: Text(l10n.transactionReverseConfirmMessage),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.transactionReverseAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final Result<void> result = await ref
        .read(financeControllerProvider.notifier)
        .reverse(transaction);
    if (!context.mounted) return;
    switch (result) {
      case Ok<void>():
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.transactionReverseDone)),
        );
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
    final NexoColors colors = context.colors;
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
      FinancialAccount? accountOf(String? id) => finance.snapshot.accounts
          .where((FinancialAccount a) => a.id == id)
          .firstOrNull;
      final FinancialAccount? account = accountOf(t.accountId);
      // La otra parte de la transferencia dice de dónde salió o a dónde
      // llegó la plata.
      final Transaction? other = t.transferId == null
          ? null
          : finance.transactions
                .where(
                  (Transaction o) =>
                      o.transferId == t.transferId && o.id != t.id,
                )
                .firstOrNull;
      final FinancialAccount? otherAccount = accountOf(other?.accountId);
      final bool outgoing = t.direction == TransactionDirection.outgoing;
      final FinancialAccount? from = outgoing ? account : otherAccount;
      final FinancialAccount? to = outgoing ? otherAccount : account;
      body = ListView(
        padding: const EdgeInsets.symmetric(vertical: NexoSizes.blockGap),
        children: <Widget>[
          Text(
            t.description.isNotEmpty
                ? t.description
                : t.isTransfer
                ? l10n.transactionKindTransfer
                : l10n.transactionNoDescription,
            style: NexoTypography.cardTitle.copyWith(
              color: colors.textPrimary,
              decoration: t.isReversed ? TextDecoration.lineThrough : null,
            ),
          ),
          const SizedBox(height: NexoSizes.gap),
          NexoAmount(
            money: t.signedAmount,
            signed: true,
            colorBySign: !t.isReversed && !t.isTransfer,
            showDecimals: false,
          ),
          if (t.isTransfer) ...<Widget>[
            const SizedBox(height: NexoSizes.gap),
            Text(
              l10n.transferHelp,
              style: NexoTypography.listRow.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
          if (t.isReversed) ...<Widget>[
            const SizedBox(height: NexoSizes.gap),
            Text(
              l10n.transactionReversedHelp,
              style: NexoTypography.listRow.copyWith(color: colors.warning),
            ),
          ],
          const SizedBox(height: NexoSizes.blockGap),
          NexoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                if (!t.isTransfer)
                  ListTile(
                    leading: Icon(categoryIcon(t.category)),
                    title: Text(l10n.transactionCategoryLabel),
                    subtitle: Text(
                      t.category == null
                          ? l10n.categoryNone
                          : <String>[
                              categoryLabel(l10n, t.category!),
                              _classificationLabel(l10n, t.classification),
                            ].join(' · '),
                    ),
                    trailing: t.isReversed
                        ? null
                        : const Icon(Icons.chevron_right_rounded),
                    onTap: t.isReversed
                        ? null
                        : () => _changeCategory(context, ref, transaction: t),
                  ),
                ListTile(
                  leading: const Icon(Icons.notes_rounded),
                  title: Text(l10n.transactionNoteLabel),
                  subtitle: Text(
                    t.note.isEmpty ? l10n.transactionNoNote : t.note,
                  ),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => _editNote(context, ref, transaction: t),
                ),
                ListTile(
                  leading: const Icon(Icons.event_outlined),
                  title: Text(l10n.transactionDateLabel),
                  subtitle: Text(
                    dayLabel(
                      l10n,
                      day: t.occurredOn,
                      today: finance.snapshot.today,
                    ),
                  ),
                ),
                if (t.isTransfer) ...<Widget>[
                  if (from != null)
                    ListTile(
                      leading: const Icon(Icons.logout_rounded),
                      title: Text(l10n.transferFromLabel),
                      subtitle: Text(from.name),
                    ),
                  if (to != null)
                    ListTile(
                      leading: const Icon(Icons.login_rounded),
                      title: Text(l10n.transferToLabel),
                      subtitle: Text(to.name),
                    ),
                ] else if (account != null)
                  ListTile(
                    leading: Icon(accountIcon(account.kind)),
                    title: Text(l10n.transactionAccountLabel),
                    subtitle: Text(account.name),
                  ),
                ListTile(
                  leading: const Icon(Icons.input_rounded),
                  title: Text(l10n.transactionSourceLabel),
                  subtitle: Text(sourceLabel(l10n, t.source)),
                ),
              ],
            ),
          ),
          if (t.type == TransactionType.income &&
              t.status == TransactionStatus.posted) ...<Widget>[
            const SizedBox(height: NexoSizes.blockGap),
            NexoPrimaryButton(
              label: l10n.distributionPrepare,
              icon: Icons.auto_awesome_rounded,
              onPressed: () => _distribute(context, ref, transaction: t),
            ),
          ],
          if (ConvertToTransferUseCase.canConvert(t) &&
              finance.snapshot.accounts.length > 1) ...<Widget>[
            const SizedBox(height: NexoSizes.blockGap),
            NexoSecondaryButton(
              label: l10n.convertTransfer,
              icon: Icons.swap_horiz_rounded,
              onPressed: () => _convert(
                context,
                ref,
                transaction: t,
                others: <FinancialAccount>[
                  for (final FinancialAccount a in finance.snapshot.accounts)
                    if (a.id != t.accountId) a,
                ],
              ),
            ),
          ],
          if (t.canReverse) ...<Widget>[
            const SizedBox(height: NexoSizes.blockGap),
            NexoSecondaryButton(
              label: l10n.transactionReverse,
              icon: Icons.undo_rounded,
              onPressed: () => _reverse(context, ref, transaction: t),
            ),
          ],
        ],
      );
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
                  icon: Icons.arrow_back_rounded,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => context.pop(),
                ),
                center: const SizedBox.shrink(),
              ),
              Expanded(child: body),
            ],
          ),
        ),
      ),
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
