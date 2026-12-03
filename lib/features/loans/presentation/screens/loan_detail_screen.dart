import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/loans/domain/entities/loan.dart';
import 'package:nexo/features/loans/presentation/helpers/loan_helpers.dart';
import 'package:nexo/features/loans/presentation/providers/loans/loans_provider.dart';
import 'package:nexo/features/loans/presentation/widgets/loan_card.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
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
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';

/// Detalle de un préstamo: cifras, datos, acciones (abonar, editar,
/// cancelar) y el historial, donde un abono se puede anular.
class LoanDetailScreen extends ConsumerWidget {
  const LoanDetailScreen({super.key, required this.loanId});

  final String loanId;

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String action,
  }) async {
    final AppLocalizations l10n = context.l10n;
    return await showDialog<bool>(
          context: context,
          builder: (BuildContext context) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(action),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _show(
    AppLocalizations l10n, {
    required ScaffoldMessengerState messenger,
    required Result<void> result,
    required String done,
  }) => messenger.showSnackBar(
    SnackBar(
      content: Text(switch (result) {
        Ok<void>() => done,
        Err<void>(:final Failure failure) => loanFailureMessage(
          l10n,
          failure: failure,
        ),
      }),
    ),
  );

  Future<void> _cancel(
    BuildContext context,
    WidgetRef ref, {
    required Loan loan,
  }) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    if (!await _confirm(
      context,
      title: l10n.loanCancelConfirmTitle,
      message: l10n.loanCancelConfirmMessage(loan.sourceAccountName),
      action: l10n.loanCancel,
    )) {
      return;
    }
    _show(
      l10n,
      messenger: messenger,
      result: await ref.read(loansControllerProvider.notifier).cancel(loan),
      done: l10n.loanCancelled,
    );
  }

  Future<void> _reverse(
    BuildContext context,
    WidgetRef ref, {
    required LoanEvent event,
  }) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    if (!await _confirm(
      context,
      title: l10n.loanReverseConfirmTitle,
      message: l10n.loanReverseConfirmMessage,
      action: l10n.loanReverseAction,
    )) {
      return;
    }
    _show(
      l10n,
      messenger: messenger,
      result: await ref
          .read(loansControllerProvider.notifier)
          .reverseRepayment(event),
      done: l10n.loanReversed,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final AsyncValue<LoansOverview?> state = ref.watch(loansControllerProvider);
    final LoansOverview? data = state.value;
    final Loan? loan = data?.byId(loanId);
    final Map<String, FinancialAccount> accounts = accountsById(
      ref.watch(financeControllerProvider).value?.snapshot.accounts ??
          const <FinancialAccount>[],
    );
    final Widget header = NexoAppBar(
      leading: NexoHeaderButton(
        icon: LucideIcons.arrowLeft,
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        onPressed: () => context.pop(),
      ),
      center: const SizedBox.shrink(),
    );
    if (data == null || loan == null) {
      return NexoScaffold(
        header: header,
        fill: state.hasError || (data != null && loan == null)
            ? NexoErrorView(
                message: l10n.loanErrorNotFound,
                onRetry: () =>
                    ref.read(loansControllerProvider.notifier).refresh(),
              )
            : const NexoLoadingView(),
      );
    }
    String money(Money m) =>
        formatMoney(money: m, locale: l10n.localeName, showDecimals: false);
    String day(DateTime d) => dayLabel(l10n, day: d, today: data.today);
    return NexoScaffold(
      onRefresh: () => ref.read(loansControllerProvider.notifier).refresh(),
      header: header,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: NexoScreenHeader(
                title: loan.borrower,
                subtitle: loan.description.isEmpty ? null : loan.description,
              ),
            ),
            LoanStatusPill(
              status: loan.status,
              color: loanStatusColor(colors, status: loan.status),
            ),
          ],
        ),
        NexoCard(
          elevated: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.loansPending,
                style: NexoTypography.label.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: NexoSizes.small),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: NexoAmount(money: loan.pending, showDecimals: false),
              ),
              const SizedBox(height: NexoSizes.gap),
              Text(
                '${l10n.loanInitial}: ${money(loan.principal)} · '
                '${l10n.loansRecovered}: ${money(loan.recovered)}',
                style: NexoTypography.label.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (loan.status.isOpen)
          NexoPrimaryButton(
            label: l10n.loanRepay,
            icon: LucideIcons.arrowDownLeft,
            onPressed: () =>
                LoanRepaymentRoute(id: loan.id).push<void>(context),
          ),
        NexoCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              ListTile(
                contentPadding: NexoSizes.tilePadding,
                leading: const Icon(LucideIcons.wallet),
                title: Text(l10n.loanSourceAccount),
                subtitle: Text(loan.sourceAccountName),
              ),
              ListTile(
                contentPadding: NexoSizes.tilePadding,
                leading: const Icon(LucideIcons.calendar),
                title: Text(l10n.loanLentOn(day(loan.lentOn))),
                subtitle: Text(
                  loan.dueOn == null
                      ? l10n.loanNoDue
                      : l10n.loanDueOn(day(loan.dueOn!)),
                ),
              ),
              if (loan.notes.isNotEmpty)
                ListTile(
                  contentPadding: NexoSizes.tilePadding,
                  leading: const Icon(LucideIcons.textAlignStart),
                  title: Text(l10n.loanNotes),
                  subtitle: Text(loan.notes),
                ),
              if (loan.status != LoanStatus.cancelled)
                ListTile(
                  contentPadding: NexoSizes.tilePadding,
                  leading: const Icon(LucideIcons.pencil),
                  title: Text(l10n.loanEdit),
                  trailing: const Icon(LucideIcons.chevronRight),
                  onTap: () => LoanEditRoute(id: loan.id).push<void>(context),
                ),
              if (loan.canCancel)
                ListTile(
                  contentPadding: NexoSizes.tilePadding,
                  leading: Icon(LucideIcons.ban, color: colors.error),
                  title: Text(l10n.loanCancel),
                  onTap: () => _cancel(context, ref, loan: loan),
                ),
            ],
          ),
        ),
        Semantics(
          header: true,
          child: Text(
            l10n.loanHistory,
            style: NexoTypography.cardTitle.copyWith(color: colors.textPrimary),
          ),
        ),
        NexoCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              for (final LoanEvent event in loan.events.reversed)
                ListTile(
                  contentPadding: NexoSizes.tilePadding,
                  leading: Icon(loanEventIcon(event.kind)),
                  title: Text(
                    loanEventLabel(l10n, event.kind),
                    style: NexoTypography.listRow.copyWith(
                      color: colors.textPrimary,
                      decoration: event.reversed
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  subtitle: Text(
                    <String>[
                      day(event.occurredOn),
                      if (event.accountId case final String id?)
                        if (accounts[id] case final FinancialAccount a?) a.name,
                      if (event.reversed) l10n.loanEventReversed,
                    ].join(' · '),
                  ),
                  trailing: event.amount == null
                      ? null
                      : NexoAmount(
                          money: event.amount!,
                          size: NexoAmountSize.list,
                          showDecimals: false,
                        ),
                  onTap: event.isReversibleRepayment
                      ? () => _reverse(context, ref, event: event)
                      : null,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
