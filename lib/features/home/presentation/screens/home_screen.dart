import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/account/presentation/providers/account/account_provider.dart';
import 'package:nexo/features/home/presentation/widgets/home_header.dart';
import 'package:nexo/features/home/presentation/widgets/home_spend_hero.dart';
import 'package:nexo/features/home/presentation/widgets/home_today_card.dart';
import 'package:nexo/features/settings/presentation/providers/amount_privacy/amount_privacy_provider.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_state.dart';
import 'package:nexo/features/transactions/presentation/widgets/home_accounts.dart';
import 'package:nexo/features/transactions/presentation/widgets/home_finance.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/hidden_amounts.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';

/// Inicio (NEXO 3): arriba, los avatares del hogar y el ojo para ocultar
/// cifras; luego cuánto pueden gastar con el ritmo del mes, «Para hoy» con
/// lo que pide una acción, las cuentas con su total y los últimos
/// movimientos. Presupuestos, pagos fijos, metas y préstamos están en Plan;
/// cómo va el mes, en Análisis. Se registra con el «+» de la barra.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final String name =
        ref.watch(accountControllerProvider).value?.displayName ?? '';
    final AsyncValue<FinanceState> finance = ref.watch(
      financeControllerProvider,
    );
    final FinanceState? data = finance.value;
    return HiddenAmounts(
      hidden: ref.watch(amountPrivacyControllerProvider),
      child: NexoScaffold(
        onRefresh: () => ref.read(financeControllerProvider.notifier).refresh(),
        header: HomeHeader(
          greeting: name.isEmpty
              ? l10n.homeGreeting
              : l10n.homeGreetingName(name),
        ),
        fill: data == null
            ? (finance.hasError
                  ? NexoErrorView(
                      onRetry: () => ref
                          .read(financeControllerProvider.notifier)
                          .refresh(),
                    )
                  : const NexoLoadingView())
            : null,
        children: <Widget>[
          if (data != null && !data.snapshot.hasAccounts) const HomeNoAccount(),
          if (data != null && data.snapshot.hasAccounts) ...<Widget>[
            const HomeSpendHero(),
            const HomeTodayCard(),
            HomeAccounts(snapshot: data.snapshot),
            HomeRecentTransactions(
              transactions: data.transactions,
              accounts: data.snapshot.accounts,
            ),
          ],
        ],
      ),
    );
  }
}
