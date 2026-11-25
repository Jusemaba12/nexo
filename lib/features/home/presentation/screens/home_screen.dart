import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/account/presentation/providers/account/account_provider.dart';
import 'package:nexo/features/budgets/presentation/widgets/home_budgets_card.dart';
import 'package:nexo/features/goals/presentation/widgets/home_goals_card.dart';
import 'package:nexo/features/home/presentation/widgets/home_header.dart';
import 'package:nexo/features/home/presentation/widgets/home_spend_hero.dart';
import 'package:nexo/features/home/presentation/widgets/home_today_card.dart';
import 'package:nexo/features/loans/presentation/widgets/home_loans_card.dart';
import 'package:nexo/features/obligations/presentation/widgets/home_obligations_card.dart';
import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_state.dart';
import 'package:nexo/features/transactions/presentation/widgets/home_accounts.dart';
import 'package:nexo/features/transactions/presentation/widgets/home_finance.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';

/// Inicio (NEXO 2.0): arriba, cuánto pueden gastar; luego «Para hoy» con lo
/// que pide una acción, registrar, las cuentas y el resto del resumen. El
/// subtítulo sale de las cifras del servidor, nunca de un texto inventado.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _subtitle(AppLocalizations l10n, {required FinancialSnapshot s}) {
    if (!s.hasAccounts) return l10n.homeNoDataSubtitle;
    String money(Money m) =>
        formatMoney(money: m, locale: l10n.localeName, showDecimals: false);
    if (s.income.isZero && s.expense.isZero) return l10n.homeQuietMonth;
    return l10n.homeMonthSubtitle(money(s.income), money(s.expense));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final String name =
        ref.watch(accountControllerProvider).value?.displayName ?? '';
    final AsyncValue<FinanceState> finance = ref.watch(
      financeControllerProvider,
    );
    final FinanceState? data = finance.value;
    return NexoScaffold(
      onRefresh: () => ref.read(financeControllerProvider.notifier).refresh(),
      header: HomeHeader(
        title: name.isEmpty ? l10n.homeGreeting : l10n.homeGreetingName(name),
        subtitle: data == null ? null : _subtitle(l10n, s: data.snapshot),
      ),
      fill: data == null
          ? (finance.hasError
                ? NexoErrorView(
                    onRetry: () =>
                        ref.read(financeControllerProvider.notifier).refresh(),
                  )
                : const NexoLoadingView())
          : null,
      children: <Widget>[
        if (data != null && !data.snapshot.hasAccounts) const HomeNoAccount(),
        if (data != null && data.snapshot.hasAccounts) ...<Widget>[
          const HomeSpendHero(),
          const HomeTodayCard(),
          const HomeAddTransaction(),
          HomeAccounts(accounts: data.snapshot.accounts),
          HomeBalanceGroup(
            snapshot: data.snapshot,
            transactions: data.transactions,
          ),
          const HomeObligationsCard(),
          HomeMonthCard(snapshot: data.snapshot),
          const HomeBudgetsCard(),
          const HomeGoalsCard(),
          const HomeLoansCard(),
        ],
      ],
    );
  }
}
