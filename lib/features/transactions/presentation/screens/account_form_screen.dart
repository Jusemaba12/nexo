import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/services/account_name.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/widgets/account_pickers.dart';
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
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';

/// Añadir una cuenta del hogar con lo que tiene hoy, o editar una
/// ([accountId]). El saldo inicial es el punto de partida: desde ahí NEXO
/// suma y resta los movimientos. En una tarjeta de crédito se escribe lo que
/// se debe (se guarda como saldo negativo) y, si quieren, el cupo. Al editar
/// solo cambian el nombre, el banco y la categoría: el tipo queda fijo y el
/// saldo se corrige con «Actualizar saldo».
class AccountFormScreen extends ConsumerStatefulWidget {
  const AccountFormScreen({super.key, this.accountId});

  /// La cuenta que se edita; nula al crear.
  final String? accountId;

  @override
  ConsumerState<AccountFormScreen> createState() => _AccountFormScreenState();
}

class _AccountFormScreenState extends ConsumerState<AccountFormScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _institution = TextEditingController();
  final TextEditingController _balance = TextEditingController();
  final TextEditingController _limit = TextEditingController();
  final TextEditingController _categoryLabel = TextEditingController();
  AccountKind _kind = AccountKind.savings;
  AccountCategory _category = AccountCategory.monthlyBudget;
  bool _busy = false;
  bool _loaded = false;
  String? _error;

  bool get _card => _kind == AccountKind.creditCard;
  bool get _editing => widget.accountId != null;

  /// Rellena el formulario con la cuenta que se edita, una sola vez.
  void _load(FinancialAccount account) {
    if (_loaded) return;
    _loaded = true;
    _name.text = account.name;
    _institution.text = account.institution;
    _kind = account.kind;
    _category = account.category;
    _categoryLabel.text = account.categoryLabel;
  }

  @override
  void initState() {
    super.initState();
    // El banco elegido se marca según lo escrito.
    _institution.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _institution.removeListener(_refresh);
    _categoryLabel.dispose();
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
    final FinanceController finance = ref.read(
      financeControllerProvider.notifier,
    );
    final Result<void> result = _editing
        ? await finance.updateAccount(
            accountId: widget.accountId!,
            name: _name.text,
            institution: _institution.text,
            category: _category,
            categoryLabel: _categoryLabel.text,
          )
        : await finance.createAccount(
            name: _name.text,
            institution: _institution.text,
            kind: _kind,
            balance: _card
                ? -parseMoneyInput(_balance.text)!
                : parseMoneyInput(_balance.text)!,
            category: _category,
            categoryLabel: _categoryLabel.text,
            creditLimit: _card ? parseMoneyInput(_limit.text) : null,
          );
    if (!mounted) return;
    switch (result) {
      case Ok<void>():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_editing ? l10n.accountSaved : l10n.accountCreated),
          ),
        );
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
    if (widget.accountId case final String id?) {
      final FinancialAccount? account = ref
          .watch(financeControllerProvider)
          .value
          ?.snapshot
          .accounts
          .where((FinancialAccount a) => a.id == id)
          .firstOrNull;
      if (account == null) {
        return const Scaffold(body: SafeArea(child: NexoLoadingView()));
      }
      _load(account);
    }
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            // Construye todos los campos: Form.validate() solo revisa los
            // que están montados.
            scrollCacheExtent: const ScrollCacheExtent.pixels(100000),
            padding: const EdgeInsets.all(NexoSizes.gutter),
            children: <Widget>[
              NexoAppBar(
                leading: NexoHeaderButton(
                  icon: FeatherIcons.x,
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => context.pop(),
                ),
                center: const SizedBox.shrink(),
              ),
              const SizedBox(height: NexoSizes.blockGap),
              NexoScreenHeader(
                title: _editing ? l10n.accountEditTitle : l10n.accountFormTitle,
                subtitle: _editing
                    ? l10n.accountEditSubtitle
                    : l10n.accountFormSubtitle,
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
              const SizedBox(height: NexoSizes.gap),
              BankPicker(
                institution: _institution.text,
                enabled: !_busy,
                onPicked: (String name) => _institution.text = name,
              ),
              const SizedBox(height: NexoSizes.gap * 1.5),
              AccountCategoryPicker(
                category: _category,
                labelController: _categoryLabel,
                enabled: !_busy,
                onChanged: (AccountCategory category) =>
                    setState(() => _category = category),
              ),
              if (!_editing) ...<Widget>[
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
                  label: _card
                      ? l10n.accountDebtLabel
                      : l10n.accountBalanceLabel,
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
              ],
              const SizedBox(height: NexoSizes.gap),
              Text(
                _editing
                    ? l10n.accountEditHelp
                    : (_card ? l10n.accountDebtHelp : l10n.accountBalanceHelp),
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
                label: _editing ? l10n.accountSave : l10n.accountCreate,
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
