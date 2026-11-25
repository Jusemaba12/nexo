import 'package:flutter/material.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/presentation/helpers/bank_identity.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/widgets/bank_mark.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';

/// Tarjeta de una cuenta: el color y la marca de su banco, el nombre, la
/// entidad, la categoría y el saldo (en las tarjetas de crédito, lo que se
/// debe y el cupo disponible). El saldo es lo más grande de la tarjeta.
class AccountCard extends StatelessWidget {
  const AccountCard({super.key, required this.account, this.onTap});

  final FinancialAccount account;
  final VoidCallback? onTap;

  static const double _accentWidth = 4;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final BankIdentity identity = accountIdentity(
      account: account,
      colors: colors,
    );
    final String subtitle = <String>[
      if (account.institution.isNotEmpty) account.institution,
      accountKindLabel(l10n, account.kind),
    ].join(' · ');
    return NexoCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ColoredBox(
              color: identity.color,
              child: const SizedBox(width: _accentWidth),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  NexoSizes.cardPadding - _accentWidth,
                  NexoSizes.cardPadding * 0.8,
                  NexoSizes.cardPadding,
                  NexoSizes.cardPadding * 0.8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        BankMark(identity: identity),
                        const SizedBox(width: NexoSizes.gap * 1.2),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                account.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: NexoTypography.listAmount.copyWith(
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: NexoSizes.hairline),
                              Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: NexoTypography.label.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: NexoSizes.gap),
                    if (account.isCreditCard)
                      Text(
                        l10n.accountDebtShort,
                        style: NexoTypography.label.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: NexoAmount(
                              money: account.isCreditCard
                                  ? account.debt
                                  : account.balance,
                              showDecimals: false,
                            ),
                          ),
                        ),
                        const SizedBox(width: NexoSizes.gap),
                        _CategoryPill(
                          label: accountCategoryLabel(l10n, account: account),
                        ),
                      ],
                    ),
                    if (account.availableCredit case final Money available?)
                      Text(
                        l10n.accountAvailableCredit(
                          formatMoney(
                            money: available,
                            locale: l10n.localeName,
                            showDecimals: false,
                          ),
                        ),
                        style: NexoTypography.label.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Etiqueta de la categoría, a la derecha del nombre.
class _CategoryPill extends StatelessWidget {
  const _CategoryPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 160),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(NexoSizes.radiusList),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: NexoTypography.label.copyWith(color: colors.textPrimary),
          ),
        ),
      ),
    );
  }
}
