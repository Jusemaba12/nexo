import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nexo/features/loans/domain/entities/loan.dart';
import 'package:nexo/features/loans/domain/entities/loan_draft.dart';
import 'package:nexo/features/loans/domain/services/loan_rules.dart';
import 'package:nexo/features/loans/presentation/helpers/loan_helpers.dart';
import 'package:nexo/features/loans/presentation/providers/loans/loans_provider.dart';
import 'package:nexo/features/loans/presentation/widgets/loan_form_fields.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_state.dart';
import 'package:nexo/shared/application/services/unique_key.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/helpers/money_input.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_input.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';

/// Registrar un préstamo, o editar uno ([loanId]: persona, devolución,
/// descripción y notas). Con [fromTransactionId] un gasto existente pasa a
/// ser el desembolso: el valor, la cuenta y la fecha salen de él.
class LoanFormScreen extends ConsumerStatefulWidget {
  const LoanFormScreen({super.key, this.loanId, this.fromTransactionId});

  final String? loanId;
  final String? fromTransactionId;

  @override
  ConsumerState<LoanFormScreen> createState() => _LoanFormScreenState();
}

class _LoanFormScreenState extends ConsumerState<LoanFormScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _borrower = TextEditingController();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _description = TextEditingController();
  final TextEditingController _notes = TextEditingController();
  late final String _key = ref.read(uniqueKeyProvider)();
  String? _accountId;
  DateTime? _lentOn;
  DateTime? _dueOn;
  bool _loaded = false;
  bool _busy = false;
  String? _error;

  bool get _editing => widget.loanId != null;

  @override
  void dispose() {
    _borrower.dispose();
    _amount.dispose();
    _description.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _load(Loan loan) {
    if (_loaded) return;
    _loaded = true;
    _borrower.text = loan.borrower;
    _description.text = loan.description;
    _notes.text = loan.notes;
    _dueOn = loan.dueOn;
  }

  Future<void> _pickDate({required DateTime today, required bool due}) async {
    final DateTime lent = _lentOn ?? today;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: due ? (_dueOn ?? lent.add(const Duration(days: 30))) : lent,
      firstDate: due ? lent : DateTime(today.year - 5),
      lastDate: due ? DateTime(today.year + 10) : today,
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (due) {
        _dueOn = picked;
      } else {
        _lentOn = picked;
        if (_dueOn != null && _dueOn!.isBefore(picked)) _dueOn = null;
      }
    });
  }

  Future<void> _save({
    required Loan? loan,
    required Transaction? source,
  }) async {
    if (!_form.currentState!.validate()) return;
    final AppLocalizations l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    final LoansController loans = ref.read(loansControllerProvider.notifier);
    final Result<Object?> result = loan != null
        ? await loans.edit(
            loan: loan,
            borrower: _borrower.text,
            dueOn: _dueOn,
            description: _description.text,
            notes: _notes.text,
          )
        : await loans.create(
            draft: LoanDraft(
              borrower: _borrower.text,
              amount: source?.amount ?? parseMoneyInput(_amount.text)!,
              sourceAccountId: source?.accountId ?? _accountId!,
              lentOn: source?.occurredOn ?? _lentOn!,
              dueOn: _dueOn,
              description: _description.text,
              notes: _notes.text,
              fromTransactionId: source?.id,
            ),
            idempotencyKey: _key,
          );
    if (!mounted) return;
    switch (result) {
      case Ok<Object?>():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(loan != null ? l10n.loanUpdated : l10n.loanCreated),
          ),
        );
        context.pop();
      case Err<Object?>(:final Failure failure):
        setState(() {
          _busy = false;
          _error = loanFailureMessage(l10n, failure: failure);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final FinanceState? finance = ref.watch(financeControllerProvider).value;
    final LoansOverview? overview = ref.watch(loansControllerProvider).value;
    final Loan? loan = widget.loanId == null
        ? null
        : overview?.byId(widget.loanId!);
    final Transaction? source = widget.fromTransactionId == null
        ? null
        : finance?.transactions
              .where((Transaction t) => t.id == widget.fromTransactionId)
              .firstOrNull;
    if (finance == null ||
        (_editing && loan == null) ||
        (widget.fromTransactionId != null && source == null)) {
      return const Scaffold(body: SafeArea(child: NexoLoadingView()));
    }
    if (loan != null) _load(loan);
    final DateTime today = finance.snapshot.today;
    final List<FinancialAccount> accounts = finance.snapshot.accounts;
    _lentOn ??= today;
    _accountId ??= accounts.isEmpty ? null : accounts.first.id;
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
                title: _editing ? l10n.loanEditTitle : l10n.loanFormTitle,
                subtitle: _editing
                    ? l10n.loanEditSubtitle
                    : l10n.loanFormSubtitle,
              ),
              const SizedBox(height: NexoSizes.blockGap),
              if (source != null) ...<Widget>[
                Text(
                  l10n.loanFromTransaction(
                    source.description,
                    formatMoney(
                      money: source.amount,
                      locale: l10n.localeName,
                      showDecimals: false,
                    ),
                    dayLabel(l10n, day: source.occurredOn, today: today),
                  ),
                  style: NexoTypography.listRow.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: NexoSizes.gap * 1.5),
              ],
              NexoInput(
                label: l10n.loanBorrowerLabel,
                hint: l10n.loanBorrowerHint,
                controller: _borrower,
                enabled: !_busy,
                textInputAction: TextInputAction.next,
                inputFormatters: <TextInputFormatter>[
                  LengthLimitingTextInputFormatter(loanBorrowerMaxLength),
                ],
                validator: (String? v) =>
                    isValidBorrower(v ?? '') ? null : l10n.loanErrorBorrower,
              ),
              if (!_editing && source == null) ...<Widget>[
                const SizedBox(height: NexoSizes.gap * 1.5),
                NexoInput(
                  label: l10n.loanAmountLabel,
                  hint: l10n.amountHint,
                  controller: _amount,
                  enabled: !_busy,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  inputFormatters: <TextInputFormatter>[
                    MoneyInputFormatter(locale: l10n.localeName),
                  ],
                  validator: (String? v) =>
                      (parseMoneyInput(v ?? '')?.isPositive ?? false)
                      ? null
                      : l10n.financeErrorAmount,
                ),
                const SizedBox(height: NexoSizes.gap * 1.5),
                if (accounts.isEmpty)
                  Text(
                    l10n.loanErrorNoAccounts,
                    style: NexoTypography.listRow.copyWith(color: colors.error),
                  )
                else
                  LoanAccountField(
                    label: l10n.loanSourceLabel,
                    accounts: accounts,
                    value: _accountId,
                    enabled: !_busy,
                    onChanged: (String id) => setState(() => _accountId = id),
                  ),
                const SizedBox(height: NexoSizes.gap * 1.5),
                LoanDateTile(
                  label: l10n.loanLentOnLabel,
                  value: _lentOn,
                  today: today,
                  onTap: _busy
                      ? null
                      : () => _pickDate(today: today, due: false),
                ),
              ],
              const SizedBox(height: NexoSizes.gap * 1.5),
              LoanDateTile(
                label: l10n.loanDueLabel,
                value: _dueOn,
                today: today,
                emptyText: l10n.loanNoDue,
                onTap: _busy ? null : () => _pickDate(today: today, due: true),
                onClear: _busy ? null : () => setState(() => _dueOn = null),
              ),
              const SizedBox(height: NexoSizes.gap * 1.5),
              NexoInput(
                label: l10n.loanDescriptionLabel,
                hint: l10n.loanDescriptionHint,
                controller: _description,
                enabled: !_busy,
                textInputAction: TextInputAction.next,
                inputFormatters: <TextInputFormatter>[
                  LengthLimitingTextInputFormatter(loanDescriptionMaxLength),
                ],
              ),
              const SizedBox(height: NexoSizes.gap * 1.5),
              NexoInput(
                label: l10n.loanNotesLabel,
                controller: _notes,
                enabled: !_busy,
                textInputAction: TextInputAction.done,
                inputFormatters: <TextInputFormatter>[
                  LengthLimitingTextInputFormatter(loanNotesMaxLength),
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
                label: _editing ? l10n.loanSaveChanges : l10n.loanSave,
                loading: _busy,
                onPressed: !_editing && source == null && accounts.isEmpty
                    ? null
                    : () => _save(loan: loan, source: source),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
