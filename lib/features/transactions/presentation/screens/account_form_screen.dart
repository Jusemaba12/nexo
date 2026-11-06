import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/services/account_name.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_input.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_input.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';

/// Añadir una cuenta del hogar con lo que tiene hoy. Ese saldo es el punto
/// de partida: desde ahí NEXO suma y resta los movimientos. En una tarjeta
/// de crédito se escribe lo que se debe (se guarda como saldo negativo) y,
/// si quieren, el cupo.
class AccountFormScreen extends ConsumerStatefulWidget {
  const AccountFormScreen({super.key});

  @override
  ConsumerState<AccountFormScreen> createState() => _AccountFormScreenState();
}

class _AccountFormScreenState extends ConsumerState<AccountFormScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _institution = TextEditingController();
  final TextEditingController _balance = TextEditingController();
  final TextEditingController _limit = TextEditingController();
  AccountKind _kind = AccountKind.savings;
  bool _busy = false;
  String? _error;

  bool get _card => _kind == AccountKind.creditCard;

  @override
  void dispose() {
    _name.dispose();
    _institution.dispose();
    _balance.dispose();
    _limit.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final AppLocalizations l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    final Result<void> result = await ref
        .read(financeControllerProvider.notifier)
        .createAccount(
          name: _name.text,
          institution: _institution.text,
          kind: _kind,
          balance: _card
              ? -parseMoneyInput(_balance.text)!
              : parseMoneyInput(_balance.text)!,
          creditLimit: _card ? parseMoneyInput(_limit.text) : null,
        );
    if (!mounted) return;
    switch (result) {
      case Ok<void>():
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.accountCreated)));
        context.pop();
      case Err<void>(:final Failure failure):
        setState(() {
          _busy = false;
          _error = financeFailureMessage(l10n, failure: failure);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(NexoSizes.gutter),
            children: <Widget>[
              NexoAppBar(
                leading: NexoHeaderButton(
                  icon: Icons.close_rounded,
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => context.pop(),
                ),
                center: const SizedBox.shrink(),
              ),
              const SizedBox(height: NexoSizes.blockGap),
              NexoScreenHeader(
                title: l10n.accountFormTitle,
                subtitle: l10n.accountFormSubtitle,
              ),
              const SizedBox(height: NexoSizes.blockGap),
              NexoInput(
                label: l10n.accountNameLabel,
                hint: l10n.accountNameHint,
                controller: _name,
                enabled: !_busy,
                textInputAction: TextInputAction.next,
                inputFormatters: <TextInputFormatter>[
                  LengthLimitingTextInputFormatter(accountNameMaxLength),
                ],
                validator: (String? value) => isValidAccountName(value ?? '')
                    ? null
                    : l10n.financeErrorAccountName,
              ),
              const SizedBox(height: NexoSizes.gap * 1.5),
              NexoInput(
                label: l10n.accountInstitutionLabel,
                hint: l10n.accountInstitutionHint,
                controller: _institution,
                enabled: !_busy,
                textInputAction: TextInputAction.next,
                inputFormatters: <TextInputFormatter>[
                  LengthLimitingTextInputFormatter(accountNameMaxLength),
                ],
              ),
              const SizedBox(height: NexoSizes.gap * 1.5),
              DropdownButtonFormField<AccountKind>(
                initialValue: _kind,
                decoration: InputDecoration(labelText: l10n.accountKindLabel),
                items: <DropdownMenuItem<AccountKind>>[
                  for (final AccountKind kind in AccountKind.values)
                    DropdownMenuItem<AccountKind>(
                      value: kind,
                      child: Text(accountKindLabel(l10n, kind)),
                    ),
                ],
                onChanged: _busy
                    ? null
                    : (AccountKind? kind) =>
                          setState(() => _kind = kind ?? _kind),
              ),
              const SizedBox(height: NexoSizes.gap * 1.5),
              NexoInput(
                label: _card ? l10n.accountDebtLabel : l10n.accountBalanceLabel,
                hint: l10n.amountHint,
                controller: _balance,
                enabled: !_busy,
                keyboardType: TextInputType.number,
                textInputAction: _card
                    ? TextInputAction.next
                    : TextInputAction.done,
                inputFormatters: <TextInputFormatter>[
                  MoneyInputFormatter(locale: l10n.localeName),
                ],
                onSubmitted: _card ? null : (_) => _save(),
                validator: (String? value) =>
                    parseMoneyInput(value ?? '') == null
                    ? l10n.financeErrorAmountEmpty
                    : null,
              ),
              if (_card) ...<Widget>[
                const SizedBox(height: NexoSizes.gap * 1.5),
                NexoInput(
                  label: l10n.accountLimitLabel,
                  hint: l10n.accountLimitHint,
                  controller: _limit,
                  enabled: !_busy,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  inputFormatters: <TextInputFormatter>[
                    MoneyInputFormatter(locale: l10n.localeName),
                  ],
                  onSubmitted: (_) => _save(),
                  validator: (String? value) {
                    if ((value ?? '').trim().isEmpty) return null;
                    final bool positive =
                        parseMoneyInput(value!)?.isPositive ?? false;
                    return positive ? null : l10n.financeErrorAmount;
                  },
                ),
              ],
              const SizedBox(height: NexoSizes.gap),
              Text(
                _card ? l10n.accountDebtHelp : l10n.accountBalanceHelp,
                style: NexoTypography.label.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              if (_error case final String error?) ...<Widget>[
                const SizedBox(height: NexoSizes.gap * 1.5),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    error,
                    style: NexoTypography.listRow.copyWith(color: colors.error),
                  ),
                ),
              ],
              const SizedBox(height: NexoSizes.blockGap),
              NexoPrimaryButton(
                label: l10n.accountCreate,
                loading: _busy,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
