import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/transactions/domain/entities/account_share.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/services/account_shares.dart';
import 'package:nexo/features/transactions/presentation/widgets/money_sheet.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_sheet.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';

/// Reparte [total] entre cuentas (ADR-026): cada cuenta elegida toma lo que
/// falta y luego se puede cambiar su valor (0 la quita). Muestra cuánto
/// falta o sobra y solo deja terminar cuando suma exactamente [total] con al
/// menos [minimum] cuentas. Devuelve el reparto, o nulo si se cierra.
///
/// [excluded] son cuentas que no pueden poner (el destino de una
/// transferencia).
Future<List<AccountShare>?> showAccountSplitSheet({
  required BuildContext context,
  required String title,
  required Money total,
  required List<FinancialAccount> accounts,
  required List<AccountShare> initial,
  int minimum = 2,
  Set<String> excluded = const <String>{},
}) => showNexoBottomSheet<List<AccountShare>>(
  context: context,
  title: title,
  child: _SplitForm(
    total: total,
    accounts: <FinancialAccount>[
      for (final FinancialAccount a in accounts)
        if (!excluded.contains(a.id)) a,
    ],
    initial: <AccountShare>[
      for (final AccountShare s in initial)
        if (!excluded.contains(s.accountId)) s,
    ],
    minimum: minimum,
  ),
);

class _SplitForm extends StatefulWidget {
  const _SplitForm({
    required this.total,
    required this.accounts,
    required this.initial,
    required this.minimum,
  });

  final Money total;
  final List<FinancialAccount> accounts;
  final List<AccountShare> initial;
  final int minimum;

  @override
  State<_SplitForm> createState() => _SplitFormState();
}

class _SplitFormState extends State<_SplitForm> {
  /// Cuenta → valor, en el orden en que se eligieron.
  late final Map<String, Money> _shares = <String, Money>{
    for (final AccountShare s in widget.initial) s.accountId: s.amount,
  };

  List<AccountShare> get _list => <AccountShare>[
    for (final MapEntry<String, Money> s in _shares.entries)
      AccountShare(accountId: s.key, amount: s.value),
  ];

  Money get _left =>
      widget.total - sharesTotal(_list, currency: widget.total.currency);

  String _money(AppLocalizations l10n, Money m) =>
      formatMoney(money: m, locale: l10n.localeName, showDecimals: false);

  Future<void> _tap(FinancialAccount account) async {
    final AppLocalizations l10n = context.l10n;
    final Money? current = _shares[account.id];
    final Money left = _left;
    if (current == null && left.isPositive) {
      setState(() => _shares[account.id] = left);
      return;
    }
    await showMoneySheet(
      context: context,
      title: l10n.splitShareTitle(account.name),
      message: l10n.splitMessage(_money(l10n, widget.total)),
      label: l10n.splitShareLabel,
      initial: current,
      onSave: (Money amount) async {
        setState(() {
          if (amount.isPositive) {
            _shares[account.id] = amount;
          } else {
            _shares.remove(account.id);
          }
        });
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final Money left = _left;
    final bool enough = _shares.length >= widget.minimum;
    final bool done = left.isZero && enough;
    final TextStyle help = NexoTypography.helper.copyWith(
      color: colors.textSecondary,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(l10n.splitMessage(_money(l10n, widget.total)), style: help),
        const SizedBox(height: NexoSizes.gap),
        NexoGroupedList(
          children: <Widget>[
            for (final FinancialAccount a in widget.accounts)
              NexoListRow(
                title: a.name,
                icon: _shares.containsKey(a.id)
                    ? LucideIcons.circleCheck
                    : LucideIcons.circle,
                iconColor: _shares.containsKey(a.id) ? colors.success : null,
                value: switch (_shares[a.id]) {
                  final Money m? => _money(l10n, m),
                  null => null,
                },
                showChevron: false,
                onTap: () => _tap(a),
              ),
          ],
        ),
        const SizedBox(height: NexoSizes.small),
        Semantics(
          liveRegion: true,
          child: Text(
            left.isNegative
                ? l10n.splitOver(_money(l10n, -left))
                : left.isPositive
                ? l10n.splitLeft(_money(l10n, left))
                : enough
                ? l10n.splitComplete
                : l10n.splitMinimum(widget.minimum),
            style: help.copyWith(
              color: done
                  ? colors.success
                  : left.isNegative
                  ? colors.error
                  : colors.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: NexoSizes.gap),
        NexoPrimaryButton(
          label: l10n.splitDone,
          onPressed: done ? () => Navigator.of(context).pop(_list) : null,
        ),
      ],
    );
  }
}
