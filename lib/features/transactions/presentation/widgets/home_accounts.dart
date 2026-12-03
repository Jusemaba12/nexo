import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/presentation/helpers/bank_identity.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/widgets/account_actions.dart';
import 'package:nexo/features/transactions/presentation/widgets/bank_mark.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/hidden_amounts.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_section_header.dart';

/// Inicio → «Cuentas» (NEXO 3): el total junto al título y cada cuenta en
/// una tarjeta compacta, en un carrusel que se desliza de lado y termina
/// con «Añadir cuenta». Van en el orden de su categoría (presupuesto
/// mensual, ahorros, lo demás). Con tarjetas de crédito, el total es el
/// neto y debajo se ve lo disponible y lo que se debe. Tocar una cuenta
/// abre sus acciones.
class HomeAccounts extends ConsumerWidget {
  const HomeAccounts({super.key, required this.snapshot});

  /// Sus cuentas ya vienen ordenadas (`sortAccounts`).
  final FinancialSnapshot snapshot;

  /// Con una sola cuenta y sin tarjetas el total repetiría la cifra de la
  /// tarjeta: solo se muestra cuando suma algo.
  static bool showsTotal(List<FinancialAccount> accounts) =>
      accounts.length > 1 ||
      accounts.any((FinancialAccount a) => a.isCreditCard);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final List<FinancialAccount> accounts = snapshot.accounts;
    final bool hasCards = accounts.any((FinancialAccount a) => a.isCreditCard);
    String money(Money value) => shownMoney(
      context,
      formatted: formatMoney(
        money: value,
        locale: l10n.localeName,
        showDecimals: false,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        NexoSectionHeader(
          title: l10n.homeAccountsTitle,
          trailing: showsTotal(accounts)
              ? Semantics(
                  label: HiddenAmounts.of(context)
                      ? hiddenAmountLabel(context)
                      : null,
                  child: Text(
                    money(snapshot.total),
                    style: NexoTypography.listRow.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                )
              : null,
        ),
        if (hasCards)
          Text(
            l10n.homeCardsLine(
              money(snapshot.available),
              money(snapshot.creditDebt),
            ),
            style: NexoTypography.helper.copyWith(color: colors.textSecondary),
          ),
        const SizedBox(height: NexoSizes.small + 2),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final FinancialAccount account in accounts) ...<Widget>[
                  AccountTile(
                    account: account,
                    onTap: () =>
                        showAccountActions(context, ref, account: account),
                  ),
                  const SizedBox(width: _gap),
                ],
                _AddAccountTile(
                  label: l10n.accountAdd,
                  onTap: () => const AccountNewRoute().push<void>(context),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static const double _gap = 10;
}

/// Tarjeta compacta de una cuenta: la marca del banco con los últimos
/// dígitos si los tiene (y el icono de tarjeta si es de crédito), el
/// nombre y el saldo. En una tarjeta de crédito se ve lo que se debe, en
/// rojo si hay deuda.
class AccountTile extends StatelessWidget {
  const AccountTile({super.key, required this.account, required this.onTap});

  final FinancialAccount account;
  final VoidCallback onTap;

  static const double width = 158;
  static const double _mark = 28;
  static const double _padding = 14;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final bool card = account.isCreditCard;
    final String? digits = account.matchDigits.firstOrNull;
    final TextStyle small = NexoTypography.helper.copyWith(
      color: colors.textSecondary,
    );
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(NexoSizes.radiusCard),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(NexoSizes.radiusCard),
        child: Container(
          width: width,
          padding: const EdgeInsets.all(_padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  BankMark(
                    identity: accountIdentity(account: account, colors: colors),
                    size: _mark,
                  ),
                  const SizedBox(width: NexoSizes.small),
                  Expanded(
                    child: digits == null
                        ? const SizedBox.shrink()
                        : Text(
                            l10n.accountDigitsShort(digits),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: small,
                          ),
                  ),
                  if (card)
                    Semantics(
                      label: accountKindLabel(l10n, account.kind),
                      child: Icon(
                        LucideIcons.creditCard,
                        size: NexoSizes.iconSmall,
                        color: colors.textSecondary,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: _padding),
              const Spacer(),
              Text(
                account.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: small,
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: NexoAmount(
                  money: card ? account.debt : account.balance,
                  size: NexoAmountSize.tile,
                  showDecimals: false,
                  // En una tarjeta se ve lo que se debe: en rojo si hay deuda.
                  color: (card ? account.debt : -account.balance).isPositive
                      ? colors.error
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Última tarjeta del carrusel: añadir otra cuenta.
class _AddAccountTile extends StatelessWidget {
  const _AddAccountTile({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(NexoSizes.radiusCard),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(NexoSizes.radiusCard),
        child: Container(
          width: 120,
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colors.surfaceElevated,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  LucideIcons.plus,
                  size: 18,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: NexoSizes.small),
              Text(
                label,
                textAlign: TextAlign.center,
                style: NexoTypography.helper.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
