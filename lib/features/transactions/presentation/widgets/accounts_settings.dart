import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/widgets/home_finance.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';

/// Ajustes → Cuentas: el saldo de cada cuenta, actualizarlo con el del banco
/// y añadir otra.
class AccountsSettings extends ConsumerWidget {
  const AccountsSettings({super.key});

  static const EdgeInsets _tilePadding = EdgeInsets.symmetric(
    horizontal: NexoSizes.cardPadding,
    vertical: 4,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final List<FinancialAccount> accounts =
        ref.watch(financeControllerProvider).value?.snapshot.accounts ??
        const <FinancialAccount>[];
    return NexoCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          for (final FinancialAccount account in accounts)
            ListTile(
              contentPadding: _tilePadding,
              leading: const Icon(Icons.account_balance_outlined),
              title: Text(account.name),
              subtitle: Text(
                <String>[
                  accountKindLabel(l10n, account.kind),
                  if (account.institution.isNotEmpty) account.institution,
                ].join(' · '),
              ),
              trailing: NexoAmount(
                money: account.balance,
                size: NexoAmountSize.list,
                showDecimals: false,
              ),
              onTap: () =>
                  confirmAccountBalance(context, ref, account: account),
            ),
          ListTile(
            contentPadding: _tilePadding,
            leading: const Icon(Icons.add_rounded),
            title: Text(l10n.accountAdd),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => const AccountNewRoute().push(context),
          ),
        ],
      ),
    );
  }
}
