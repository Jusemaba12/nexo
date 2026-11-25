import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/presentation/widgets/account_actions.dart';
import 'package:nexo/features/transactions/presentation/widgets/account_card.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';

/// Inicio → cada cuenta en su tarjeta, en el orden de su categoría
/// (presupuesto mensual, ahorros, lo demás). Tocar una abre sus acciones.
class HomeAccounts extends ConsumerWidget {
  const HomeAccounts({super.key, required this.accounts});

  /// Ya ordenadas (`sortAccounts`).
  final List<FinancialAccount> accounts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                l10n.homeAccountsTitle,
                style: NexoTypography.cardTitle.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () => const AccountNewRoute().push<void>(context),
              icon: const Icon(FeatherIcons.plus, size: 18),
              label: Text(l10n.accountAdd),
            ),
          ],
        ),
        for (final FinancialAccount account in accounts) ...<Widget>[
          const SizedBox(height: NexoSizes.gap),
          AccountCard(
            account: account,
            onTap: () => showAccountActions(context, ref, account: account),
          ),
        ],
      ],
    );
  }
}
