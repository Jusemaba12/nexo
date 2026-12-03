import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/widgets/account_actions.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/hidden_amounts.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';

/// Ajustes → Dinero (NEXO 3): cada cuenta con su saldo, en el orden de su
/// categoría, y «Añadir cuenta» al final. Las tarjetas muestran lo que se
/// debe y, con cupo, lo disponible. Al tocar una cuenta se abren sus acciones
/// (`showAccountActions`).
class AccountsSettings extends ConsumerWidget {
  const AccountsSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final List<FinancialAccount> accounts =
        ref.watch(financeControllerProvider).value?.snapshot.accounts ??
        const <FinancialAccount>[];
    String money(Money value) => shownMoney(
      context,
      formatted: formatMoney(
        money: value,
        locale: l10n.localeName,
        showDecimals: false,
      ),
    );
    return NexoGroupedList(
      children: <Widget>[
        for (final FinancialAccount account in accounts)
          NexoListRow(
            icon: accountIcon(account.kind),
            title: account.name,
            subtitle: <String>[
              if (account.isCreditCard) l10n.accountDebtShort,
              accountCategoryLabel(l10n, account: account),
              accountKindLabel(l10n, account.kind),
              if (account.institution.isNotEmpty) account.institution,
              if (account.gmfExempt) l10n.gmfExemptShort,
              if (account.matchDigits.isNotEmpty)
                l10n.digitsShort(account.matchDigits.join(' · ')),
              if (account.availableCredit case final Money available?)
                l10n.accountAvailableCredit(money(available)),
            ].join(' · '),
            // En una tarjeta se ve lo que se debe.
            value: money(account.isCreditCard ? account.debt : account.balance),
            valueColor: colors.textPrimary,
            showChevron: false,
            onTap: () => showAccountActions(context, ref, account: account),
          ),
        NexoAddRow(
          label: l10n.accountAdd,
          onTap: () => const AccountNewRoute().push<void>(context),
        ),
      ],
    );
  }
}
