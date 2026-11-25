import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/widgets/account_actions.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';

/// Ajustes → Cuentas: el saldo de cada cuenta, en el orden de su categoría,
/// y añadir otra. Las tarjetas muestran lo que se debe y, con cupo, lo
/// disponible. Al tocar una cuenta se abren sus acciones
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
    return NexoCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          for (final FinancialAccount account in accounts)
            ListTile(
              contentPadding: NexoSizes.tilePadding,
              leading: Icon(accountIcon(account.kind)),
              title: Text(account.name),
              subtitle: Text(
                <String>[
                  accountCategoryLabel(l10n, account: account),
                  accountKindLabel(l10n, account.kind),
                  if (account.institution.isNotEmpty) account.institution,
                  if (account.gmfExempt) l10n.gmfExemptShort,
                  if (account.matchDigits.isNotEmpty)
                    l10n.digitsShort(account.matchDigits.join(' · ')),
                  if (account.availableCredit case final Money available?)
                    l10n.accountAvailableCredit(
                      formatMoney(
                        money: available,
                        locale: l10n.localeName,
                        showDecimals: false,
                      ),
                    ),
                ].join(' · '),
              ),
              trailing: account.isCreditCard
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        NexoAmount(
                          money: account.debt,
                          size: NexoAmountSize.list,
                          showDecimals: false,
                        ),
                        Text(
                          l10n.accountDebtShort,
                          style: NexoTypography.label.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    )
                  : NexoAmount(
                      money: account.balance,
                      size: NexoAmountSize.list,
                      showDecimals: false,
                    ),
              onTap: () => showAccountActions(context, ref, account: account),
            ),
          ListTile(
            contentPadding: NexoSizes.tilePadding,
            leading: const Icon(FeatherIcons.plus),
            title: Text(l10n.accountAdd),
            trailing: const Icon(FeatherIcons.chevronRight),
            onTap: () => const AccountNewRoute().push(context),
          ),
        ],
      ),
    );
  }
}
