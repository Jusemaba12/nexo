import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nexo/features/transactions/application/use_cases/annotate_transaction_use_case.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/manual_transaction_draft.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/widgets/category_sheet.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/application/services/unique_key.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_input.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_empty_state.dart';
import 'package:nexo/shared/presentation/widgets/nexo_input.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';

/// Qué se registra: un gasto, un ingreso o una transferencia entre cuentas.
enum _Kind { expense, income, transfer }

/// Registrar a mano un gasto, un ingreso (p. ej. un pago en efectivo) o una
/// transferencia entre cuentas (p. ej. pagar la tarjeta desde Nu). Sin
/// categoría, NEXO la pone sola por el comercio; las transferencias no
/// llevan categoría porque no son ingreso ni gasto.
class TransactionFormScreen extends ConsumerStatefulWidget {
  const TransactionFormScreen({super.key});

  @override
  ConsumerState<TransactionFormScreen> createState() =>
      _TransactionFormScreenState();
}

class _TransactionFormScreenState extends ConsumerState<TransactionFormScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _description = TextEditingController();
  final TextEditingController _note = TextEditingController();

  /// La misma clave en cada intento: guardar dos veces no duplica.
  late final String _key = ref.read(uniqueKeyProvider)();
  late DateTime _day = _today;
  _Kind _kind = _Kind.expense;
  TransactionCategory? _category;
  String? _accountId;
  String? _toAccountId;

  bool get _income => _kind == _Kind.income;
  bool get _transfer => _kind == _Kind.transfer;
  bool _busy = false;
  String? _error;

  DateTime get _today {
    final DateTime now = ref.read(clockProvider)();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickCategory() async {
    final TransactionCategory? picked = await showCategorySheet(
      context: context,
      income: _income,
      selected: _category,
    );
    if (picked != null) setState(() => _category = picked);
  }

  Future<void> _pickDay() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(_today.year - 5),
      lastDate: _today,
    );
    if (picked != null) setState(() => _day = picked);
  }

  Future<void> _save({
    required String accountId,
    required String toAccountId,
  }) async {
    if (!_form.currentState!.validate()) return;
    final AppLocalizations l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    final FinanceController finance = ref.read(
      financeControllerProvider.notifier,
    );
    final Result<void> result = _transfer
        ? await finance.addTransfer(
            fromAccountId: accountId,
            toAccountId: toAccountId,
            amount: parseMoneyInput(_amount.text)!,
            occurredOn: _day,
            description: _description.text,
            note: _note.text,
            idempotencyKey: _key,
          )
        : await finance.addTransaction(
            draft: ManualTransactionDraft(
              accountId: accountId,
              isIncome: _income,
              amount: parseMoneyInput(_amount.text)!,
              occurredOn: _day,
              description: _description.text,
              category: _category,
              note: _note.text,
            ),
            idempotencyKey: _key,
          );
    if (!mounted) return;
    switch (result) {
      case Ok<void>():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(switch (_kind) {
              _Kind.expense => l10n.transactionExpenseSaved,
              _Kind.income => l10n.transactionIncomeSaved,
              _Kind.transfer => l10n.transferSaved,
            }),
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
    final List<FinancialAccount> accounts =
        ref.watch(financeControllerProvider).value?.snapshot.accounts ??
        const <FinancialAccount>[];
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NexoSizes.gutter),
          child: Column(
            children: <Widget>[
              const SizedBox(height: NexoSizes.gap),
              NexoAppBar(
                leading: NexoHeaderButton(
                  icon: Icons.close_rounded,
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => context.pop(),
                ),
                center: const SizedBox.shrink(),
              ),
              Expanded(
                child: accounts.isEmpty
                    ? Center(
                        child: NexoEmptyState(
                          icon: Icons.account_balance_outlined,
                          title: l10n.transactionNeedsAccountTitle,
                          message: l10n.transactionNeedsAccountMessage,
                          action: NexoPrimaryButton(
                            label: l10n.accountAdd,
                            onPressed: () => const AccountNewRoute()
                                .pushReplacement(context),
                          ),
                        ),
                      )
                    : _buildForm(context, accounts: accounts),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForm(
    BuildContext context, {
    required List<FinancialAccount> accounts,
  }) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    // Por defecto la transferencia sale de una cuenta que no es tarjeta y
    // llega a otra (una tarjeta si hay: pagarla es lo más común).
    final FinancialAccount from = accounts.firstWhere(
      (FinancialAccount a) => a.id == _accountId,
      orElse: () => _transfer
          ? accounts.firstWhere(
              (FinancialAccount a) => !a.isCreditCard,
              orElse: () => accounts.first,
            )
          : accounts.first,
    );
    final String accountId = from.id;
    final List<FinancialAccount> targets = <FinancialAccount>[
      for (final FinancialAccount a in accounts)
        if (a.id != accountId) a,
    ];
    final String toAccountId = targets.isEmpty
        ? accountId
        : targets
              .firstWhere(
                (FinancialAccount a) => a.id == _toAccountId,
                orElse: () => targets.firstWhere(
                  (FinancialAccount a) => a.isCreditCard,
                  orElse: () => targets.first,
                ),
              )
              .id;
    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.only(
          top: NexoSizes.blockGap,
          bottom: NexoSizes.blockGap,
        ),
        children: <Widget>[
          NexoScreenHeader(title: l10n.transactionFormTitle),
          const SizedBox(height: NexoSizes.blockGap),
          SegmentedButton<_Kind>(
            showSelectedIcon: false,
            segments: <ButtonSegment<_Kind>>[
              ButtonSegment<_Kind>(
                value: _Kind.expense,
                icon: const Icon(Icons.north_east_rounded),
                label: Text(l10n.transactionKindExpense),
              ),
              ButtonSegment<_Kind>(
                value: _Kind.income,
                icon: const Icon(Icons.south_west_rounded),
                label: Text(l10n.transactionKindIncome),
              ),
              if (accounts.length > 1)
                ButtonSegment<_Kind>(
                  value: _Kind.transfer,
                  icon: const Icon(Icons.swap_horiz_rounded),
                  label: Text(l10n.transactionKindTransfer),
                ),
            ],
            selected: <_Kind>{_kind},
            onSelectionChanged: _busy
                ? null
                : (Set<_Kind> selected) => setState(() {
                    _kind = selected.single;
                    // Una categoría de gasto no vale para un ingreso, y una
                    // transferencia no lleva categoría.
                    if (_transfer || _category?.isIncome != _income) {
                      _category = null;
                    }
                  }),
          ),
          const SizedBox(height: NexoSizes.blockGap),
          NexoInput(
            label: l10n.transactionAmountLabel,
            hint: l10n.amountHint,
            controller: _amount,
            enabled: !_busy,
            autofocus: true,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            inputFormatters: <TextInputFormatter>[
              MoneyInputFormatter(locale: l10n.localeName),
            ],
            validator: (String? value) {
              final bool positive =
                  parseMoneyInput(value ?? '')?.isPositive ?? false;
              return positive ? null : l10n.financeErrorAmount;
            },
          ),
          const SizedBox(height: NexoSizes.gap * 1.5),
          NexoInput(
            label: l10n.transactionDescriptionLabel,
            hint: switch (_kind) {
              _Kind.expense => l10n.transactionDescriptionExpenseHint,
              _Kind.income => l10n.transactionDescriptionIncomeHint,
              _Kind.transfer => l10n.transferDescriptionHint,
            },
            controller: _description,
            enabled: !_busy,
            textInputAction: TextInputAction.next,
            inputFormatters: <TextInputFormatter>[
              LengthLimitingTextInputFormatter(120),
            ],
          ),
          const SizedBox(height: NexoSizes.gap * 1.5),
          NexoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                if (!_transfer)
                  ListTile(
                    leading: Icon(categoryIcon(_category)),
                    title: Text(l10n.transactionCategoryLabel),
                    subtitle: Text(
                      _category == null
                          ? l10n.categoryAutomatic
                          : categoryLabel(l10n, _category!),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _busy ? null : _pickCategory,
                  ),
                ListTile(
                  leading: const Icon(Icons.event_outlined),
                  title: Text(l10n.transactionDateLabel),
                  subtitle: Text(dayLabel(l10n, day: _day, today: _today)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _busy ? null : _pickDay,
                ),
                if (accounts.length > 1)
                  _AccountPicker(
                    icon: _transfer
                        ? Icons.logout_rounded
                        : Icons.account_balance_outlined,
                    label: _transfer
                        ? l10n.transferFromLabel
                        : l10n.transactionAccountLabel,
                    accounts: accounts,
                    value: accountId,
                    onChanged: _busy
                        ? null
                        : (String id) => setState(() => _accountId = id),
                  ),
                if (_transfer && targets.isNotEmpty)
                  _AccountPicker(
                    icon: Icons.login_rounded,
                    label: l10n.transferToLabel,
                    accounts: targets,
                    value: toAccountId,
                    onChanged: _busy
                        ? null
                        : (String id) => setState(() => _toAccountId = id),
                  ),
              ],
            ),
          ),
          const SizedBox(height: NexoSizes.gap * 1.5),
          NexoInput(
            label: l10n.transactionNoteLabel,
            controller: _note,
            enabled: !_busy,
            textInputAction: TextInputAction.done,
            inputFormatters: <TextInputFormatter>[
              LengthLimitingTextInputFormatter(
                AnnotateTransactionUseCase.maxNoteLength,
              ),
            ],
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
            label: switch (_kind) {
              _Kind.expense => l10n.transactionSaveExpense,
              _Kind.income => l10n.transactionSaveIncome,
              _Kind.transfer => l10n.transferSave,
            },
            loading: _busy,
            onPressed: () =>
                _save(accountId: accountId, toAccountId: toAccountId),
          ),
        ],
      ),
    );
  }
}

/// Fila con el selector de cuenta.
class _AccountPicker extends StatelessWidget {
  const _AccountPicker({
    required this.icon,
    required this.label,
    required this.accounts,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final List<FinancialAccount> accounts;
  final String value;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(label),
    trailing: DropdownButton<String>(
      value: value,
      underline: const SizedBox.shrink(),
      items: <DropdownMenuItem<String>>[
        for (final FinancialAccount a in accounts)
          DropdownMenuItem<String>(value: a.id, child: Text(a.name)),
      ],
      onChanged: onChanged == null
          ? null
          : (String? id) {
              if (id != null) onChanged!(id);
            },
    ),
  );
}
