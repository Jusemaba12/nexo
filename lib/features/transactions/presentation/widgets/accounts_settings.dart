import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/widgets/home_finance.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_sheet.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';

/// Ajustes → Cuentas: el saldo de cada cuenta, actualizarlo con el del banco
/// y añadir otra. Las tarjetas muestran lo que se debe y, con cupo, lo
/// disponible; al tocarlas se elige entre actualizar la deuda o el cupo.
class AccountsSettings extends ConsumerWidget {
  const AccountsSettings({super.key});

  static const EdgeInsets _tilePadding = EdgeInsets.symmetric(
    horizontal: NexoSizes.cardPadding,
    vertical: 4,
  );

  Future<void> _cardOptions(
    BuildContext context,
    WidgetRef ref, {
    required FinancialAccount account,
  }) async {
    final AppLocalizations l10n = context.l10n;
    final bool? limit = await showNexoBottomSheet<bool>(
      context: context,
      title: account.name,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Builder(
            builder: (BuildContext context) => ListTile(
              leading: const Icon(Icons.sync_rounded),
              title: Text(l10n.debtUpdate),
              onTap: () => Navigator.of(context).pop(false),
            ),
          ),
          Builder(
            builder: (BuildContext context) => ListTile(
              leading: const Icon(Icons.tune_rounded),
              title: Text(l10n.creditLimitEdit),
              onTap: () => Navigator.of(context).pop(true),
            ),
          ),
        ],
      ),
    );
    if (limit == null || !context.mounted) return;
    if (limit) {
      await editCreditLimit(context, ref, account: account);
    } else {
      await confirmAccountBalance(context, ref, account: account);
    }
  }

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
              contentPadding: _tilePadding,
              leading: Icon(accountIcon(account.kind)),
              title: Text(account.name),
              subtitle: Text(
                <String>[
                  accountKindLabel(l10n, account.kind),
                  if (account.institution.isNotEmpty) account.institution,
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
              onTap: () => account.isCreditCard
                  ? _cardOptions(context, ref, account: account)
                  : confirmAccountBalance(context, ref, account: account),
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
