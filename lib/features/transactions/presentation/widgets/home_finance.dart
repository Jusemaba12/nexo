import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/widgets/money_sheet.dart';
import 'package:nexo/features/transactions/presentation/widgets/transaction_tile.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_empty_state.dart';
import 'package:nexo/shared/presentation/widgets/nexo_figma_icon.dart';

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
    onSave: (Money amount) async {
      final Result<void> result = await ref
          .read(financeControllerProvider.notifier)
          .recordBalance(
            accountId: account.id,
            balance: card ? -amount : amount,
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
    return NexoCard(
      elevated: true,
      child: NexoEmptyState(
        icon: FeatherIcons.pocket,
        title: l10n.homeSummaryEmptyTitle,
        message: l10n.homeSummaryEmptyMessage,
        action: NexoPrimaryButton(
          label: l10n.accountAdd,
          icon: FeatherIcons.plus,
          onPressed: () => const AccountNewRoute().push(context),
        ),
      ),
    );
  }
}

/// Saldo del hogar, como la tarjeta «Balance» del Figma: la cartera 3D
/// sobresale arriba a la izquierda y el saldo va a la derecha, con su
/// etiqueta encima. Con tarjetas de crédito el total es el neto y debajo se
/// ve lo disponible y lo que se debe. Los últimos movimientos van justo
/// debajo, en el mismo bloque ([HomeBalanceGroup]).
class HomeBalanceCard extends StatelessWidget {
  const HomeBalanceCard({super.key, required this.snapshot});

  final FinancialSnapshot snapshot;

  /// Lo que la cartera sube por encima de la tarjeta; quien la pone deja
  /// ese espacio arriba.
  static const double walletRise = _walletRise;

  /// La cartera del Figma: 100 × 100, 15 por encima de la tarjeta.
  static const double _wallet = 100;
  static const double _walletRise = 15;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final List<FinancialAccount> accounts = snapshot.accounts;
    final bool hasCards = accounts.any((FinancialAccount a) => a.isCreditCard);
    final DateTime? confirmed = accounts
        .map((FinancialAccount a) => a.confirmedAt)
        .whereType<DateTime>()
        .fold<DateTime?>(
          null,
          (DateTime? latest, DateTime at) =>
              latest == null || at.isAfter(latest) ? at : latest,
        );
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        NexoCard(
          elevated: true,
          padding: const EdgeInsets.fromLTRB(
            _wallet + NexoSizes.gap,
            NexoSizes.cardPadding,
            NexoSizes.cardPadding,
            NexoSizes.cardPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  hasCards ? l10n.homeNetLabel : l10n.homeBalanceLabel,
                  style: NexoTypography.label.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: NexoSizes.small),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: NexoAmount(money: snapshot.total, showDecimals: false),
              ),
              if (hasCards) ...<Widget>[
                const SizedBox(height: NexoSizes.gap),
                Row(
                  children: <Widget>[
                    _Figure(
                      label: l10n.homeAvailableLabel,
                      amount: snapshot.available,
                      color: colors.textPrimary,
                    ),
                    _Figure(
                      label: l10n.homeCardDebtLabel,
                      amount: snapshot.creditDebt,
                      color: snapshot.creditDebt.isPositive
                          ? colors.error
                          : colors.textPrimary,
                    ),
                  ],
                ),
              ],
              const SizedBox(height: NexoSizes.small),
              Text(
                confirmed == null
                    ? l10n.homeBalanceAccounts(accounts.length)
                    : l10n.homeBalanceConfirmed(
                        dayLabel(
                          l10n,
                          day: confirmed.toLocal(),
                          today: snapshot.today,
                        ),
                        accounts.length,
                      ),
                textAlign: TextAlign.end,
                style: NexoTypography.label.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const PositionedDirectional(
          start: NexoSizes.gap,
          top: -_walletRise,
          child: ExcludeSemantics(
            child: Image(
              image: AssetImage('assets/figma/illustrations/wallet.png'),
              width: _wallet,
              height: _wallet,
            ),
          ),
        ),
      ],
    );
  }
}

/// El bloque del Figma: la tarjeta de saldo encima de la lista de los
/// últimos movimientos, sobre la superficie de lista.
class HomeBalanceGroup extends StatelessWidget {
  const HomeBalanceGroup({
    super.key,
    required this.snapshot,
    required this.transactions,
  });

  final FinancialSnapshot snapshot;
  final List<Transaction> transactions;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: HomeBalanceCard.walletRise),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(NexoSizes.radiusList),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          HomeBalanceCard(snapshot: snapshot),
          HomeRecentTransactions(
            transactions: transactions,
            accounts: snapshot.accounts,
          ),
        ],
      ),
    ),
  );
}

/// Una cifra con su nombre encima, a la mitad del ancho.
class _Figure extends StatelessWidget {
  const _Figure({
    required this.label,
    required this.amount,
    required this.color,
  });

  final String label;
  final Money amount;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: NexoTypography.label.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        const SizedBox(height: NexoSizes.tight),
        NexoAmount(
          money: amount,
          size: NexoAmountSize.list,
          showDecimals: false,
          color: color,
        ),
      ],
    ),
  );
}

/// Acción principal, como «Schedule a new payment» del Figma: el «+» en un
/// círculo oscuro, el texto en dos líneas y el recibo 3D que sobresale
/// arriba a la derecha.
class HomeAddTransaction extends StatelessWidget {
  const HomeAddTransaction({super.key});

  /// Medidas del Figma: tarjeta de 105, recibo de 130 que sube 30 y sale 20
  /// por la derecha. Arriba solo se reserva [_space]: el recibo puede
  /// invadir el hueco entre bloques, como en el Figma.
  static const double _height = 105;
  static const double _receipt = 130;
  static const double _receiptRise = 30;
  static const double _receiptOut = 20;
  static const double _space = 17;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: _space),
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          NexoCard(
            elevated: true,
            onTap: () => const TransactionNewRoute().push(context),
            padding: const EdgeInsets.fromLTRB(
              NexoSizes.gutter,
              0,
              _receipt - _receiptOut,
              0,
            ),
            child: SizedBox(
              height: _height,
              child: Row(
                children: <Widget>[
                  const NexoFigmaIconView(
                    icon: NexoFigmaIcon.plusCircle,
                    size: NexoSizes.avatar,
                  ),
                  const SizedBox(
                    width: NexoSizes.blockGap - NexoSizes.hairline,
                  ),
                  Expanded(
                    child: Text(
                      l10n.homeAddTransaction,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: NexoTypography.cardTitle.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const PositionedDirectional(
            end: -_receiptOut,
            top: -_receiptRise,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: Image(
                  image: AssetImage('assets/figma/illustrations/receipt.png'),
                  width: _receipt,
                  height: _receipt,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lo que entró y salió este mes, frente al mes pasado, y en qué se gastó más.
class HomeMonthCard extends StatelessWidget {
  const HomeMonthCard({super.key, required this.snapshot});

  final FinancialSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final String month = DateFormat(
      'MMMM',
      l10n.localeName,
    ).format(snapshot.monthStart);
    final Money previous = snapshot.previousExpense;
    final String? comparison = previous.isPositive
        ? _comparison(l10n, current: snapshot.expense, previous: previous)
        : null;
    Widget figure({
      required String label,
      required Money amount,
      required Color color,
    }) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: NexoTypography.label.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: NexoSizes.tight),
          NexoAmount(
            money: amount,
            size: NexoAmountSize.list,
            showDecimals: false,
            color: color,
          ),
        ],
      ),
    );
    return NexoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.homeMonthTitle(month),
            style: NexoTypography.cardTitle.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: NexoSizes.gap * 1.5),
          Row(
            children: <Widget>[
              figure(
                label: l10n.homeMonthIncome,
                amount: snapshot.income,
                color: colors.success,
              ),
              figure(
                label: l10n.homeMonthExpense,
                amount: snapshot.expense,
                color: colors.textPrimary,
              ),
            ],
          ),
          if (comparison != null) ...<Widget>[
            const SizedBox(height: NexoSizes.gap),
            Text(
              comparison,
              style: NexoTypography.label.copyWith(color: colors.textSecondary),
            ),
          ],
          if (snapshot.expenseByCategory.isNotEmpty) ...<Widget>[
            const SizedBox(height: NexoSizes.gap * 1.5),
            for (final CategorySpend spend in snapshot.expenseByCategory.take(
              3,
            ))
              Padding(
                padding: const EdgeInsets.only(top: NexoSizes.gap / 2),
                child: Row(
                  children: <Widget>[
                    Icon(
                      categoryIcon(spend.category),
                      size: 18,
                      color: colors.textSecondary,
                    ),
                    const SizedBox(width: NexoSizes.gap),
                    Expanded(
                      child: Text(
                        categoryLabel(l10n, spend.category),
                        style: NexoTypography.listRow.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    NexoAmount(
                      money: spend.amount,
                      size: NexoAmountSize.list,
                      showDecimals: false,
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  String _comparison(
    AppLocalizations l10n, {
    required Money current,
    required Money previous,
  }) {
    final int percent =
        ((current.minor - previous.minor) * 100 / previous.minor).round();
    if (percent == 0) return l10n.homeMonthSameAsLast;
    return percent > 0
        ? l10n.homeMonthMoreThanLast(percent)
        : l10n.homeMonthLessThanLast(-percent);
  }
}

/// Los últimos movimientos, con acceso a Actividad.
class HomeRecentTransactions extends StatelessWidget {
  const HomeRecentTransactions({
    super.key,
    required this.transactions,
    this.accounts = const <FinancialAccount>[],
  });

  final List<Transaction> transactions;

  /// Para mostrar el banco de cada movimiento.
  final List<FinancialAccount> accounts;

  static const int _shown = 5;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final Map<String, FinancialAccount> byId = accountsById(accounts);
    return NexoCard(
      padding: const EdgeInsets.fromLTRB(
        NexoSizes.cardPadding,
        NexoSizes.cardPadding,
        NexoSizes.cardPadding,
        NexoSizes.gap,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.homeRecentTitle,
                  style: NexoTypography.label.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
              if (transactions.isNotEmpty)
                TextButton(
                  onPressed: () => const ActivityRoute().go(context),
                  child: Text(l10n.homeRecentAll),
                ),
            ],
          ),
          if (transactions.isEmpty)
            Padding(
              padding: const EdgeInsets.only(
                top: NexoSizes.gap,
                bottom: NexoSizes.gap,
              ),
              child: Text(
                l10n.homeRecentEmpty,
                style: NexoTypography.listRow.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          for (final Transaction t in transactions.take(_shown))
            TransactionTile(
              transaction: t,
              account: byId[t.accountId],
              onTap: () => TransactionDetailRoute(id: t.id).push(context),
            ),
        ],
      ),
    );
  }
}
