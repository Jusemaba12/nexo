import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/loans/domain/entities/loan.dart';
import 'package:nexo/features/loans/presentation/helpers/loan_helpers.dart';
import 'package:nexo/features/loans/presentation/providers/loans/loans_provider.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_state.dart';
import 'package:nexo/features/transactions/presentation/widgets/money_sheet.dart';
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
import 'package:nexo/shared/presentation/widgets/nexo_form.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';

/// Un ingreso que ya existe (el que llegó del banco) es la devolución de
/// uno o varios préstamos (ADR-025): se elige cuánto va a cada uno; la suma
/// tiene que ser el ingreso. El ingreso deja de contar y cada parte vuelve a
/// la cuenta de origen de su préstamo.
class LoanIncomeScreen extends ConsumerStatefulWidget {
  const LoanIncomeScreen({super.key, required this.transactionId});

  final String transactionId;

  @override
  ConsumerState<LoanIncomeScreen> createState() => _LoanIncomeScreenState();
}

class _LoanIncomeScreenState extends ConsumerState<LoanIncomeScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  late final String _key = ref.read(uniqueKeyProvider)();

  /// Préstamo → valor, en el orden en que se eligieron.
  final Map<String, Money> _shares = <String, Money>{};
  bool _busy = false;
  String? _error;

  static const Money _zero = Money.zero(currency: Currency.cop);

  Money get _assigned =>
      _shares.values.fold(_zero, (Money sum, Money m) => sum + m);

  /// Elegir un préstamo le asigna lo que falta del ingreso, sin pasar de lo
  /// que falta del préstamo; tocarlo otra vez deja cambiar el valor o
  /// quitarlo (con 0).
  Future<void> _tap(Loan loan, {required Money income}) async {
    final AppLocalizations l10n = context.l10n;
    final Money? current = _shares[loan.id];
    if (current == null) {
      final Money left = income - _assigned;
      setState(() {
        _error = null;
        _shares[loan.id] = !left.isPositive
            ? loan.pending
            : (left > loan.pending ? loan.pending : left);
      });
      return;
    }
    await showMoneySheet(
      context: context,
      title: l10n.loanRepayTitle(loan.borrower),
      message: l10n.loanIncomeShareMessage(_money(l10n, loan.pending)),
      label: l10n.loanRepayAmountLabel,
      initial: current,
      onSave: (Money amount) async {
        if (amount > loan.pending) return l10n.loanErrorOverPending;
        setState(() {
          _error = null;
          if (amount.isPositive) {
            _shares[loan.id] = amount;
          } else {
            _shares.remove(loan.id);
          }
        });
        return null;
      },
    );
  }

  Future<void> _save({
    required Transaction income,
    required List<Loan> loans,
  }) async {
    final AppLocalizations l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    final Result<void> result = await ref
        .read(loansControllerProvider.notifier)
        .recordRepaymentsFromIncome(
          income: income,
          shares: <({Loan loan, Money amount})>[
            for (final MapEntry<String, Money> s in _shares.entries)
              (
                loan: loans.firstWhere((Loan l) => l.id == s.key),
                amount: s.value,
              ),
          ],
          idempotencyKey: _key,
        );
    if (!mounted) return;
    switch (result) {
      case Ok<void>():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.loanIncomeDone(_shares.length))),
        );
        context.pop();
      case Err<void>(:final Failure failure):
        setState(() {
          _busy = false;
          _error = loanFailureMessage(l10n, failure: failure);
        });
    }
  }

  static String _money(AppLocalizations l10n, Money m) =>
      formatMoney(money: m, locale: l10n.localeName, showDecimals: false);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final FinanceState? finance = ref.watch(financeControllerProvider).value;
    final LoansOverview? overview = ref.watch(loansControllerProvider).value;
    final Transaction? income = finance?.byId(widget.transactionId);
    if (finance == null || overview == null || income == null) {
      return const Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(NexoSizes.gutter),
            child: NexoLoadingView(),
          ),
        ),
      );
    }
    final List<Loan> open = <Loan>[
      for (final Loan l in overview.loans)
        if (l.status.isOpen && !income.occurredOn.isBefore(l.lentOn)) l,
    ];
    final Money left = income.amount - _assigned;
    final TextStyle help = NexoTypography.helper.copyWith(
      color: colors.textSecondary,
    );
    return NexoFormScaffold(
      formKey: _form,
      title: l10n.loanIncomeTitle,
      submitLabel: l10n.loanIncomeSave,
      loading: _busy,
      error: _error,
      onSubmit: _shares.isEmpty || !left.isZero
          ? null
          : () => _save(income: income, loans: open),
      children: <Widget>[
        Text(
          l10n.loanIncomeSubtitle(
            income.description,
            _money(l10n, income.amount),
            dayLabel(
              l10n,
              day: income.occurredOn,
              today: finance.snapshot.today,
            ),
          ),
          style: help,
        ),
        if (open.isEmpty)
          Text(l10n.loansNoneOpen, style: help)
        else ...<Widget>[
          NexoGroupedList(
            children: <Widget>[
              for (final Loan loan in open)
                NexoListRow(
                  title: loan.borrower,
                  subtitle: l10n.loanIncomeLoanInfo(
                    _money(l10n, loan.pending),
                    loan.sourceAccountName,
                  ),
                  icon: _shares.containsKey(loan.id)
                      ? LucideIcons.circleCheck
                      : LucideIcons.circle,
                  iconColor: _shares.containsKey(loan.id)
                      ? colors.success
                      : null,
                  value: switch (_shares[loan.id]) {
                    final Money m? => _money(l10n, m),
                    null => null,
                  },
                  showChevron: false,
                  onTap: _busy ? null : () => _tap(loan, income: income.amount),
                ),
            ],
          ),
          Text(
            left.isZero
                ? l10n.loanIncomeComplete
                : left.isPositive
                ? l10n.loanIncomeLeft(_money(l10n, left))
                : l10n.loanIncomeOver(_money(l10n, -left)),
            style: help.copyWith(
              color: left.isZero
                  ? colors.success
                  : left.isPositive
                  ? colors.textSecondary
                  : colors.error,
            ),
          ),
        ],
      ],
    );
  }
}
