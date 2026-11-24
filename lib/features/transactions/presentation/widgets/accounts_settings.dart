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
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_sheet.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_text_edit_sheet.dart';

/// Ajustes → Cuentas: el saldo de cada cuenta y añadir otra. Las tarjetas
/// muestran lo que se debe y, con cupo, lo disponible. Al tocar una cuenta se
/// elige entre actualizar el saldo (o la deuda), el cupo o los últimos 4
/// dígitos con los que la encuentran los correos del banco.
class AccountsSettings extends ConsumerWidget {
  const AccountsSettings({super.key});

  static const EdgeInsets _tilePadding = EdgeInsets.symmetric(
    horizontal: NexoSizes.cardPadding,
    vertical: 4,
  );

  Future<void> _accountOptions(
    BuildContext context,
    WidgetRef ref, {
    required FinancialAccount account,
  }) async {
    final AppLocalizations l10n = context.l10n;
    Widget option(_AccountOption value, IconData icon, String label) => Builder(
      builder: (BuildContext context) => ListTile(
        leading: Icon(icon),
        title: Text(label),
        onTap: () => Navigator.of(context).pop(value),
      ),
    );
    final _AccountOption? picked = await showNexoBottomSheet<_AccountOption>(
      context: context,
      title: account.name,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          option(
            _AccountOption.balance,
            Icons.sync_rounded,
            account.isCreditCard ? l10n.debtUpdate : l10n.balanceUpdate,
          ),
          if (account.isCreditCard)
            option(
              _AccountOption.limit,
              Icons.tune_rounded,
              l10n.creditLimitEdit,
            ),
          option(_AccountOption.digits, Icons.pin_outlined, l10n.digitsEdit),
          if (!account.isCreditCard)
            option(
              _AccountOption.gmf,
              Icons.percent_rounded,
              account.gmfExempt ? l10n.gmfUnmarkExempt : l10n.gmfMarkExempt,
            ),
          option(
            _AccountOption.statement,
            Icons.upload_file_rounded,
            l10n.statementTitle,
          ),
        ],
      ),
    );
    if (picked == null || !context.mounted) return;
    switch (picked) {
      case _AccountOption.balance:
        await confirmAccountBalance(context, ref, account: account);
      case _AccountOption.limit:
        await editCreditLimit(context, ref, account: account);
      case _AccountOption.digits:
        await _editDigits(context, ref, account: account);
      case _AccountOption.statement:
        await StatementImportRoute(id: account.id).push<void>(context);
      case _AccountOption.gmf:
        final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
        final Result<void> result = await ref
            .read(financeControllerProvider.notifier)
            .setGmfExempt(accountId: account.id, exempt: !account.gmfExempt);
        messenger.showSnackBar(
          SnackBar(
            content: Text(switch (result) {
              Ok<void>() =>
                account.gmfExempt ? l10n.gmfUnmarked : l10n.gmfMarked,
              Err<void>(:final Failure failure) => financeFailureMessage(
                l10n,
                failure: failure,
              ),
            }),
          ),
        );
    }
  }

  Future<void> _editDigits(
    BuildContext context,
    WidgetRef ref, {
    required FinancialAccount account,
  }) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool saved = await showTextEditSheet(
      context: context,
      title: l10n.digitsTitle(account.name),
      label: l10n.digitsLabel,
      initialValue: account.matchDigits.join(', '),
      maxLength: 60,
      onSave: (String text) async {
        final Result<void> result = await ref
            .read(financeControllerProvider.notifier)
            .setAccountDigits(accountId: account.id, text: text);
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
      messenger.showSnackBar(SnackBar(content: Text(l10n.digitsSaved)));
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
              onTap: () => _accountOptions(context, ref, account: account),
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

enum _AccountOption { balance, limit, digits, statement, gmf }
