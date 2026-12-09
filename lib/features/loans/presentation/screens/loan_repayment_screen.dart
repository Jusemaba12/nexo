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
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_state.dart';
import 'package:nexo/shared/application/services/unique_key.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/helpers/money_input.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_form.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';

/// Registrar un abono o el pago total de un préstamo. El dinero vuelve a
/// la cuenta de origen (ADR-025). Un ingreso que ya llegó del banco se pasa
/// desde su detalle (`LoanIncomeScreen`).
class LoanRepaymentScreen extends ConsumerStatefulWidget {
  const LoanRepaymentScreen({super.key, required this.loanId});

  final String loanId;

  @override
  ConsumerState<LoanRepaymentScreen> createState() =>
      _LoanRepaymentScreenState();
}

class _LoanRepaymentScreenState extends ConsumerState<LoanRepaymentScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _description = TextEditingController();
  late final String _key = ref.read(uniqueKeyProvider)();
  DateTime? _receivedOn;
  bool _busy = false;

  /// «Más detalles» desplegado.
  bool _details = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required Loan loan, required DateTime today}) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _receivedOn ?? today,
      firstDate: loan.lentOn,
      lastDate: today,
    );
    if (picked != null && mounted) setState(() => _receivedOn = picked);
  }

  Future<void> _save(Loan loan) async {
    if (!_form.currentState!.validate()) return;
    final AppLocalizations l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    final Result<void> result = await ref
        .read(loansControllerProvider.notifier)
        .recordRepayment(
          loan: loan,
          draft: RepaymentDraft(
            loanId: loan.id,
            amount: parseMoneyInput(_amount.text)!,
            accountId: loan.sourceAccountId,
            receivedOn: _receivedOn!,
            description: _description.text,
          ),
          idempotencyKey: _key,
        );
    if (!mounted) return;
    switch (result) {
      case Ok<void>():
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.loanRepaid)));
        context.pop();
      case Err<void>(:final Failure failure):
        setState(() {
          _busy = false;
          _error = loanFailureMessage(l10n, failure: failure);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final FinanceState? finance = ref.watch(financeControllerProvider).value;
    final Loan? loan = ref
        .watch(loansControllerProvider)
        .value
        ?.byId(widget.loanId);
    if (finance == null || loan == null) {
      return const Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(NexoSizes.gutter),
            child: NexoLoadingView(),
          ),
        ),
      );
    }
    final DateTime today = finance.snapshot.today;
    final List<FinancialAccount> accounts = finance.snapshot.accounts;
    _receivedOn ??= today;
    String money(Money m) =>
        formatMoney(money: m, locale: l10n.localeName, showDecimals: false);
    return NexoFormScaffold(
      formKey: _form,
      title: l10n.loanRepayTitle(loan.borrower),
      submitLabel: l10n.loanRepaySave,
      loading: _busy,
      error: _error,
      onSubmit: () => _save(loan),
      children: <Widget>[
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            NexoAmountField(
              label: l10n.loanRepayAmountLabel,
              helper: l10n.loanRepaySubtitle(money(loan.pending)),
              controller: _amount,
              enabled: !_busy,
              textInputAction: TextInputAction.next,
              validator: (String? v) {
                final Money? amount = parseMoneyInput(v ?? '');
                if (amount == null || !amount.isPositive) {
                  return l10n.financeErrorAmount;
                }
                return amount > loan.pending ? l10n.loanErrorOverPending : null;
              },
            ),
            Center(
              child: NexoLinkButton(
                label: l10n.loanRepayAll,
                onPressed: _busy
                    ? null
                    : () => setState(
                        () => _amount.text = moneyInputText(
                          loan.pending,
                          locale: l10n.localeName,
                        ),
                      ),
              ),
            ),
          ],
        ),
        NexoGroupedList(
          children: <Widget>[
            // Vuelve a la cuenta de la que salió: se muestra, no se elige.
            LoanAccountField(
              label: l10n.loanRepayAccountLabel,
              accounts: accounts,
              value: loan.sourceAccountId,
              enabled: false,
              onChanged: (String id) {},
            ),
            LoanDateTile(
              label: l10n.loanRepayDateLabel,
              value: _receivedOn,
              today: today,
              onTap: _busy ? null : () => _pickDate(loan: loan, today: today),
            ),
          ],
        ),
        NexoMoreDetails(
          label: l10n.formMoreDetails,
          expanded: _details,
          onToggle: () => setState(() => _details = !_details),
          children: <Widget>[
            NexoGroupedList(
              children: <Widget>[
                NexoFormTextField(
                  label: l10n.loanDescriptionLabel,
                  controller: _description,
                  enabled: !_busy,
                  textInputAction: TextInputAction.done,
                  inputFormatters: <TextInputFormatter>[
                    LengthLimitingTextInputFormatter(loanDescriptionMaxLength),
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
