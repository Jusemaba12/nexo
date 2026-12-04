import 'package:flutter/material.dart';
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
import 'package:nexo/shared/presentation/widgets/nexo_form.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';

/// Registrar un préstamo, o editar uno ([loanId]: persona, devolución,
/// descripción, notas y cuenta de origen, ADR-024). Con [fromTransactionId]
/// un gasto existente pasa a ser el desembolso: el valor, la cuenta y la
/// fecha salen de él.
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

  /// «Más detalles» desplegado.
  bool _details = false;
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
    _details = loan.description.isNotEmpty || loan.notes.isNotEmpty;
    _dueOn = loan.dueOn;
    _accountId = loan.sourceAccountId;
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
            sourceAccountId: _accountId,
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
      return const Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(NexoSizes.gutter),
            child: NexoLoadingView(),
          ),
        ),
      );
    }
    if (loan != null) _load(loan);
    final DateTime today = finance.snapshot.today;
    final List<FinancialAccount> accounts = finance.snapshot.accounts;
    _lentOn ??= today;
    _accountId ??= accounts.isEmpty ? null : accounts.first.id;
    final bool creating = !_editing && source == null;
    final TextStyle help = NexoTypography.helper.copyWith(
      color: colors.textSecondary,
    );
    return NexoFormScaffold(
      formKey: _form,
      title: _editing ? l10n.loanEditTitle : l10n.loanFormTitle,
      submitLabel: _editing ? l10n.loanSaveChanges : l10n.loanSave,
      loading: _busy,
      error: _error,
      onSubmit: creating && accounts.isEmpty
          ? null
          : () => _save(loan: loan, source: source),
      children: <Widget>[
        if (creating)
          NexoAmountField(
            label: l10n.loanAmountLabel,
            helper: l10n.loanFormSubtitle,
            controller: _amount,
            enabled: !_busy,
            textInputAction: TextInputAction.next,
            validator: (String? v) =>
                (parseMoneyInput(v ?? '')?.isPositive ?? false)
                ? null
                : l10n.financeErrorAmount,
          )
        else if (source != null)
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
            style: help,
          )
        else
          Text(l10n.loanEditSubtitle, style: help),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: NexoSizes.small,
          children: <Widget>[
            NexoGroupedList(
              children: <Widget>[
                NexoFormTextField(
                  label: l10n.loanBorrowerLabel,
                  hint: l10n.loanBorrowerHint,
                  controller: _borrower,
                  enabled: !_busy,
                  inputFormatters: <TextInputFormatter>[
                    LengthLimitingTextInputFormatter(loanBorrowerMaxLength),
                  ],
                  validator: (String? v) =>
                      isValidBorrower(v ?? '') ? null : l10n.loanErrorBorrower,
                ),
                if ((creating || loan != null) && accounts.isNotEmpty)
                  LoanAccountField(
                    label: l10n.loanSourceLabel,
                    accounts: accounts,
                    value: _accountId,
                    enabled: !_busy,
                    onChanged: (String id) => setState(() => _accountId = id),
                  ),
                if (creating)
                  LoanDateTile(
                    label: l10n.loanLentOnLabel,
                    value: _lentOn,
                    today: today,
                    onTap: _busy
                        ? null
                        : () => _pickDate(today: today, due: false),
                  ),
                LoanDateTile(
                  label: l10n.loanDueLabel,
                  value: _dueOn,
                  today: today,
                  emptyText: l10n.loanNoDue,
                  onTap: _busy
                      ? null
                      : () => _pickDate(today: today, due: true),
                  onClear: _busy ? null : () => setState(() => _dueOn = null),
                ),
              ],
            ),
            if (creating && accounts.isEmpty)
              Text(
                l10n.loanErrorNoAccounts,
                style: NexoTypography.helper.copyWith(color: colors.error),
              ),
          ],
        ),
        NexoMoreDetails(
          label: l10n.loanMoreDetails,
          expanded: _details,
          onToggle: () => setState(() => _details = !_details),
          children: <Widget>[
            NexoGroupedList(
              children: <Widget>[
                NexoFormTextField(
                  label: l10n.loanDescriptionLabel,
                  hint: l10n.loanDescriptionHint,
                  controller: _description,
                  enabled: !_busy,
                  inputFormatters: <TextInputFormatter>[
                    LengthLimitingTextInputFormatter(loanDescriptionMaxLength),
                  ],
                ),
                NexoFormTextField(
                  label: l10n.loanNotesLabel,
                  controller: _notes,
                  enabled: !_busy,
                  textInputAction: TextInputAction.done,
                  inputFormatters: <TextInputFormatter>[
                    LengthLimitingTextInputFormatter(loanNotesMaxLength),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
