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

/// Registrar a mano un gasto o un ingreso (p. ej. un pago en efectivo). Sin
/// categoría, NEXO la pone sola por el comercio.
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
  bool _income = false;
  TransactionCategory? _category;
  String? _accountId;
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

  Future<void> _save({required String accountId}) async {
    if (!_form.currentState!.validate()) return;
    final AppLocalizations l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    final Result<void> result = await ref
        .read(financeControllerProvider.notifier)
        .addTransaction(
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
            content: Text(
              _income
                  ? l10n.transactionIncomeSaved
                  : l10n.transactionExpenseSaved,
            ),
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
    final String accountId = accounts
        .firstWhere(
          (FinancialAccount a) => a.id == _accountId,
          orElse: () => accounts.first,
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
          SegmentedButton<bool>(
            segments: <ButtonSegment<bool>>[
              ButtonSegment<bool>(
                value: false,
                icon: const Icon(Icons.north_east_rounded),
                label: Text(l10n.transactionKindExpense),
              ),
              ButtonSegment<bool>(
                value: true,
                icon: const Icon(Icons.south_west_rounded),
                label: Text(l10n.transactionKindIncome),
              ),
            ],
            selected: <bool>{_income},
            onSelectionChanged: _busy
                ? null
                : (Set<bool> selected) => setState(() {
                    _income = selected.single;
                    // Una categoría de gasto no vale para un ingreso.
                    if (_category?.isIncome != _income) _category = null;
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
            hint: _income
                ? l10n.transactionDescriptionIncomeHint
                : l10n.transactionDescriptionExpenseHint,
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
                  ListTile(
                    leading: const Icon(Icons.account_balance_outlined),
                    title: Text(l10n.transactionAccountLabel),
                    trailing: DropdownButton<String>(
                      value: accountId,
                      underline: const SizedBox.shrink(),
                      items: <DropdownMenuItem<String>>[
                        for (final FinancialAccount a in accounts)
                          DropdownMenuItem<String>(
                            value: a.id,
                            child: Text(a.name),
                          ),
                      ],
                      onChanged: _busy
                          ? null
                          : (String? id) => setState(() => _accountId = id),
                    ),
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
            label: _income
                ? l10n.transactionSaveIncome
                : l10n.transactionSaveExpense,
            loading: _busy,
            onPressed: () => _save(accountId: accountId),
          ),
        ],
      ),
    );
  }
}
