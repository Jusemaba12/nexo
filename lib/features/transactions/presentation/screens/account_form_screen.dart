import 'package:flutter/material.dart';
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
import 'package:nexo/shared/presentation/widgets/nexo_form.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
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

  /// «Más detalles» desplegado.
  bool _details = false;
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
    if (!_form.currentState!.validate()) {
      // Si el error está en lo plegado, se despliega para verlo.
      if (_limit.text.trim().isNotEmpty) setState(() => _details = true);
      return;
    }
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
        return const Scaffold(
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(NexoSizes.gutter),
              child: NexoLoadingView(),
            ),
          ),
        );
      }
      _load(account);
    }
    return NexoFormScaffold(
      formKey: _form,
      title: _editing ? l10n.accountEditTitle : l10n.accountFormTitle,
      submitLabel: _editing ? l10n.accountSave : l10n.accountCreate,
      loading: _busy,
      error: _error,
      onSubmit: _save,
      children: <Widget>[
        if (_editing)
          Text(
            l10n.accountEditSubtitle,
            style: NexoTypography.helper.copyWith(color: colors.textSecondary),
          )
        else
          NexoAmountField(
            label: _card ? l10n.accountDebtLabel : l10n.accountBalanceLabel,
            helper: _card ? l10n.accountDebtHelp : l10n.accountBalanceHelp,
            controller: _balance,
            enabled: !_busy,
            validator: (String? value) => parseMoneyInput(value ?? '') == null
                ? l10n.financeErrorAmountEmpty
                : null,
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: NexoSizes.gap,
          children: <Widget>[
            NexoGroupedList(
              children: <Widget>[
                NexoFormTextField(
                  label: l10n.accountNameLabel,
                  hint: l10n.accountNameHint,
                  controller: _name,
                  enabled: !_busy,
                  inputFormatters: <TextInputFormatter>[
                    LengthLimitingTextInputFormatter(accountNameMaxLength),
                  ],
                  validator: (String? value) => isValidAccountName(value ?? '')
                      ? null
                      : l10n.financeErrorAccountName,
                ),
                NexoFormTextField(
                  label: l10n.accountInstitutionLabel,
                  hint: l10n.accountInstitutionHint,
                  controller: _institution,
                  enabled: !_busy,
                  inputFormatters: <TextInputFormatter>[
                    LengthLimitingTextInputFormatter(accountNameMaxLength),
                  ],
                ),
                if (!_editing)
                  NexoFormValueRow(
                    label: l10n.accountKindLabel,
                    value: accountKindLabel(l10n, _kind),
                    onTap: _busy ? null : _pickKind,
                  ),
              ],
            ),
            BankPicker(
              institution: _institution.text,
              enabled: !_busy,
              onPicked: (String name) => _institution.text = name,
            ),
          ],
        ),
        AccountCategoryPicker(
          category: _category,
          labelController: _categoryLabel,
          enabled: !_busy,
          onChanged: (AccountCategory category) =>
              setState(() => _category = category),
        ),
        if (_editing)
          Text(
            l10n.accountEditHelp,
            style: NexoTypography.helper.copyWith(color: colors.textSecondary),
          ),
        if (_card && !_editing)
          NexoMoreDetails(
            label: l10n.accountMoreDetails,
            expanded: _details,
            onToggle: () => setState(() => _details = !_details),
            children: <Widget>[
              NexoGroupedList(
                children: <Widget>[
                  NexoFormTextField(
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
              ),
            ],
          ),
      ],
    );
  }

  Future<void> _pickKind() async {
    final AppLocalizations l10n = context.l10n;
    final ({AccountKind value})? picked = await showNexoPicker<AccountKind>(
      context,
      title: l10n.accountKindLabel,
      selected: _kind,
      options: <NexoPickerOption<AccountKind>>[
        for (final AccountKind kind in AccountKind.values)
          (
            value: kind,
            label: accountKindLabel(l10n, kind),
            subtitle: null,
            icon: accountIcon(kind),
          ),
      ],
    );
    if (picked != null) setState(() => _kind = picked.value);
  }
}
