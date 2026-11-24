import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/account/presentation/providers/account/account_provider.dart';
import 'package:nexo/features/budgets/presentation/widgets/home_budgets_card.dart';
import 'package:nexo/features/goals/presentation/widgets/home_goals_card.dart';
import 'package:nexo/features/obligations/presentation/widgets/home_obligations_card.dart';
import 'package:nexo/features/planning/presentation/widgets/home_available_card.dart';
import 'package:nexo/features/planning/presentation/widgets/home_distribution_card.dart';
import 'package:nexo/features/sources/presentation/widgets/bank_email_widgets.dart';
import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_state.dart';
import 'package:nexo/features/transactions/presentation/widgets/home_finance.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_avatar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';

/// Inicio: saldo del hogar, cómo va el mes, registrar un movimiento y los
/// últimos. El subtítulo sale de las cifras del servidor, nunca de un texto
/// inventado.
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
      header: NexoAppBar(
        leading: NexoHeaderButton(
          icon: Icons.menu_rounded,
          tooltip: l10n.openSettings,
          onPressed: () => const SettingsRoute().go(context),
        ),
        center: NexoAvatar(label: l10n.profileAvatar),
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
        NexoScreenHeader(
          title: name.isEmpty ? l10n.homeGreeting : l10n.homeGreetingName(name),
          subtitle: data == null ? null : _subtitle(l10n, s: data.snapshot),
        ),
        if (data != null && !data.snapshot.hasAccounts) const HomeNoAccount(),
        if (data != null && data.snapshot.hasAccounts) ...<Widget>[
          const BankFreshnessNotice(),
          const HomeDistributionCard(),
          const HomeAddTransaction(),
          HomeBalanceCard(snapshot: data.snapshot),
          const HomeAvailableCard(),
          const HomeObligationsCard(),
          HomeMonthCard(snapshot: data.snapshot),
          const HomeBudgetsCard(),
          const HomeGoalsCard(),
          HomeRecentTransactions(transactions: data.transactions),
        ],
      ],
    );
  }
}
