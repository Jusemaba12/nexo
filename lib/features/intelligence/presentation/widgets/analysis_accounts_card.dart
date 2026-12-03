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
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';

/// Análisis → «De dónde salió» (ADR-022): lo gastado desde cada cuenta en
/// el mes elegido, con la marca de su banco, su categoría (Presupuesto
/// mensual, Ahorros…) y su parte del gasto. La suma es el «Salió» del mes:
/// cada gasto cuenta una sola vez, en su cuenta.
class AnalysisAccountsCard extends StatelessWidget {
  const AnalysisAccountsCard({
    super.key,
    required this.spend,
    required this.accounts,
  });

  /// De `monthAccountSpend`, de mayor a menor.
  final List<({String accountId, Money amount})> spend;
  final Map<String, FinancialAccount> accounts;

  static const double _mark = 32;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final int total = spend.fold(
      0,
      (int sum, ({String accountId, Money amount}) s) => sum + s.amount.minor,
    );
    return NexoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: <Widget>[
          Text(
            l10n.analysisByAccountTitle,
            style: NexoTypography.helper.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          if (spend.isEmpty)
            Text(
              l10n.analysisNoSpending,
              style: NexoTypography.helper.copyWith(
                color: colors.textSecondary,
              ),
            )
          else
            for (final ({String accountId, Money amount}) s in spend)
              if (accounts[s.accountId] case final FinancialAccount account)
                Row(
                  children: <Widget>[
                    BankMark(
                      identity: accountIdentity(
                        account: account,
                        colors: colors,
                      ),
                      size: _mark,
                    ),
                    const SizedBox(width: NexoSizes.gap),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            account.name,
                            style: NexoTypography.listRow.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                          Text(
                            l10n.analysisAccountShare(
                              accountCategoryLabel(l10n, account: account),
                              total == 0
                                  ? 0
                                  : (s.amount.minor * 100 / total).round(),
                            ),
                            style: NexoTypography.helper.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: NexoSizes.gap),
                    NexoAmount(
                      money: s.amount,
                      size: NexoAmountSize.list,
                      showDecimals: false,
                    ),
                  ],
                ),
        ],
      ),
    );
  }
}
