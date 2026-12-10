import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/services/transaction_filter.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/widgets/money_sheet.dart';
import 'package:nexo/features/transactions/presentation/widgets/transaction_row.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_empty_state.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_section_header.dart';

/// Pide el saldo que muestra el banco y lo confirma para [account]. En una
/// tarjeta se pide lo que se debe y se guarda en negativo.
Future<void> confirmAccountBalance(
  BuildContext context,
  WidgetRef ref, {
  required FinancialAccount account,
}) async {
  final AppLocalizations l10n = context.l10n;
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final bool card = account.isCreditCard;
  final DateTime now = ref.read(clockProvider)();
  final DateTime today = DateTime(now.year, now.month, now.day);
  Future<String?> save(Money amount, DateTime? asOf) async {
    final Result<void> result = await ref
        .read(financeControllerProvider.notifier)
        .recordBalance(
          accountId: account.id,
          balance: card ? -amount : amount,
          asOf: asOf,
        );
    return switch (result) {
      Ok<void>() => null,
      Err<void>(:final Failure failure) => financeFailureMessage(
        l10n,
        failure: failure,
      ),
    };
  }

  final bool saved = await showMoneySheet(
    context: context,
    title: card
        ? l10n.debtUpdateTitle(account.name)
        : l10n.balanceUpdateTitle(account.name),
    message: card ? l10n.debtUpdateMessage : l10n.balanceUpdateMessage,
    label: card ? l10n.accountDebtLabel : l10n.accountBalanceLabel,
    initial: card
        ? account.debt
        : (account.balance.isNegative ? null : account.balance),
    onSave: (Money amount) => save(amount, null),
    // Hoy si es el saldo del banco ahora; antes si es el saldo inicial.
    dated: (
      label: l10n.balanceAsOfLabel,
      today: today,
      onSave: (Money amount, DateTime day) =>
          save(amount, day == today ? null : day),
    ),
  );
  if (saved) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.balanceUpdated)));
  }
}

/// Pide el cupo de una tarjeta y lo guarda.
Future<void> editCreditLimit(
  BuildContext context,
  WidgetRef ref, {
  required FinancialAccount account,
}) async {
  final AppLocalizations l10n = context.l10n;
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final bool saved = await showMoneySheet(
    context: context,
    title: l10n.creditLimitTitle(account.name),
    message: l10n.creditLimitMessage,
    label: l10n.accountLimitLabel,
    initial: account.creditLimit,
    onSave: (Money limit) async {
      final Result<void> result = await ref
          .read(financeControllerProvider.notifier)
          .setCreditLimit(accountId: account.id, limit: limit);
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
    messenger.showSnackBar(SnackBar(content: Text(l10n.creditLimitSaved)));
  }
}

/// Sin cuentas: cómo empezar.
class HomeNoAccount extends StatelessWidget {
  const HomeNoAccount({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return NexoEmptyState(
      icon: LucideIcons.wallet,
      title: l10n.homeSummaryEmptyTitle,
      message: l10n.homeSummaryEmptyMessage,
      actionLabel: l10n.accountAdd,
      actionIcon: LucideIcons.plus,
      onAction: () => const AccountNewRoute().push<void>(context),
    );
  }
}

/// Inicio → «Últimos movimientos» (NEXO 3): los cinco más recientes en
/// una lista agrupada, con «Ver todos» para ir a Movimientos.
class HomeRecentTransactions extends StatelessWidget {
  const HomeRecentTransactions({
    super.key,
    required this.transactions,
    this.accounts = const <FinancialAccount>[],
  });

  final List<Transaction> transactions;

  /// Para mostrar la cuenta de cada movimiento.
  final List<FinancialAccount> accounts;

  static const int _shown = 5;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final Map<String, FinancialAccount> byId = accountsById(accounts);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        NexoSectionHeader(
          title: l10n.homeRecentTitle,
          trailing: transactions.isEmpty
              ? null
              : NexoLinkButton(
                  label: l10n.homeRecentAll,
                  onPressed: () => const ActivityRoute().go(context),
                ),
        ),
        const SizedBox(height: NexoSizes.small),
        NexoGroupedList(
          children: <Widget>[
            if (transactions.isEmpty)
              NexoListRow(title: l10n.homeRecentEmpty)
            else
              for (final TransactionEntry e in collapseSplits(
                transactions,
              ).take(_shown))
                TransactionRow(
                  transaction: e.transaction,
                  account: byId[e.transaction.accountId],
                  total: e.total,
                  accounts: e.accounts,
                  onTap: () =>
                      TransactionDetailRoute(id: e.transaction.id)
                          .push(context),
                ),
          ],
        ),
      ],
    );
  }
}
