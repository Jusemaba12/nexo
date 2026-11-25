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
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/helpers/money_input.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_input.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';

/// Registrar un abono o el pago total de un préstamo, en la cuenta que
/// elijan (por defecto la de origen). Con [fromTransactionId] un ingreso
/// existente pasa a ser el abono.
class LoanRepaymentScreen extends ConsumerStatefulWidget {
  const LoanRepaymentScreen({
    super.key,
    required this.loanId,
    this.fromTransactionId,
  });

  final String loanId;
  final String? fromTransactionId;

  @override
  ConsumerState<LoanRepaymentScreen> createState() =>
      _LoanRepaymentScreenState();
}

class _LoanRepaymentScreenState extends ConsumerState<LoanRepaymentScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _description = TextEditingController();
  late final String _key = ref.read(uniqueKeyProvider)();
  String? _accountId;
  DateTime? _receivedOn;
  bool _busy = false;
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

  Future<void> _save({required Loan loan, required Transaction? source}) async {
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
            amount: source?.amount ?? parseMoneyInput(_amount.text)!,
            accountId: source?.accountId ?? _accountId!,
            receivedOn: source?.occurredOn ?? _receivedOn!,
            description: _description.text,
            fromTransactionId: source?.id,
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
    final NexoColors colors = context.colors;
    final FinanceState? finance = ref.watch(financeControllerProvider).value;
    final Loan? loan = ref
        .watch(loansControllerProvider)
        .value
        ?.byId(widget.loanId);
    final Transaction? source = widget.fromTransactionId == null
        ? null
        : finance?.transactions
              .where((Transaction t) => t.id == widget.fromTransactionId)
              .firstOrNull;
    if (finance == null ||
        loan == null ||
        (widget.fromTransactionId != null && source == null)) {
      return const Scaffold(body: SafeArea(child: NexoLoadingView()));
    }
    final DateTime today = finance.snapshot.today;
    final List<FinancialAccount> accounts = finance.snapshot.accounts;
    _receivedOn ??= today;
    _accountId ??=
        accounts.any((FinancialAccount a) => a.id == loan.sourceAccountId)
        ? loan.sourceAccountId
        : (accounts.isEmpty ? null : accounts.first.id);
    String money(Money m) =>
        formatMoney(money: m, locale: l10n.localeName, showDecimals: false);
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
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
                title: l10n.loanRepayTitle(loan.borrower),
                subtitle: l10n.loanRepaySubtitle(money(loan.pending)),
              ),
              const SizedBox(height: NexoSizes.blockGap),
              if (source != null)
                Text(
                  l10n.loanRepayFromTransaction(
                    source.description,
                    money(source.amount),
                    dayLabel(l10n, day: source.occurredOn, today: today),
                  ),
                  style: NexoTypography.listRow.copyWith(
                    color: colors.textSecondary,
                  ),
                )
              else ...<Widget>[
                NexoInput(
                  label: l10n.loanRepayAmountLabel,
                  hint: l10n.amountHint,
                  controller: _amount,
                  enabled: !_busy,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  inputFormatters: <TextInputFormatter>[
                    MoneyInputFormatter(locale: l10n.localeName),
                  ],
                  validator: (String? v) {
                    final Money? amount = parseMoneyInput(v ?? '');
                    if (amount == null || !amount.isPositive) {
                      return l10n.financeErrorAmount;
                    }
                    return amount > loan.pending
                        ? l10n.loanErrorOverPending
                        : null;
                  },
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: _busy
                        ? null
                        : () => setState(
                            () => _amount.text = moneyInputText(
                              loan.pending,
                              locale: l10n.localeName,
                            ),
                          ),
                    icon: const Icon(
                      FeatherIcons.checkSquare,
                      size: NexoSizes.iconSmall + NexoSizes.hairline,
                    ),
                    label: Text(l10n.loanRepayAll),
                  ),
                ),
                const SizedBox(height: NexoSizes.small),
                LoanAccountField(
                  label: l10n.loanRepayAccountLabel,
                  accounts: accounts,
                  value: _accountId,
                  enabled: !_busy,
                  onChanged: (String id) => setState(() => _accountId = id),
                ),
                const SizedBox(height: NexoSizes.gap * 1.5),
                LoanDateTile(
                  label: l10n.loanRepayDateLabel,
                  value: _receivedOn,
                  today: today,
                  onTap: _busy
                      ? null
                      : () => _pickDate(loan: loan, today: today),
                ),
              ],
              const SizedBox(height: NexoSizes.gap * 1.5),
              NexoInput(
                label: l10n.loanDescriptionLabel,
                controller: _description,
                enabled: !_busy,
                textInputAction: TextInputAction.done,
                inputFormatters: <TextInputFormatter>[
                  LengthLimitingTextInputFormatter(loanDescriptionMaxLength),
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
                label: l10n.loanRepaySave,
                loading: _busy,
                onPressed: () => _save(loan: loan, source: source),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
