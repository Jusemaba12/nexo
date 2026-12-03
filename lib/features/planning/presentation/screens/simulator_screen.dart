import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/planning/application/use_cases/forecast_use_case.dart';
import 'package:nexo/features/planning/domain/entities/forecast.dart';
import 'package:nexo/features/planning/presentation/helpers/planning_helpers.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/shared/application/services/clock.dart';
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
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_input.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';

/// Simulador de compras (§7): ¿podemos comprar esto? Tres escenarios con el
/// impacto en la liquidez y en lo reservado.
class SimulatorScreen extends ConsumerStatefulWidget {
  const SimulatorScreen({super.key});

  @override
  ConsumerState<SimulatorScreen> createState() => _SimulatorScreenState();
}

class _SimulatorScreenState extends ConsumerState<SimulatorScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _installments = TextEditingController(text: '1');
  final TextEditingController _rate = TextEditingController(text: '0');
  final TextEditingController _extra = TextEditingController();
  PaymentMethod _method = PaymentMethod.account;
  late DateTime _date = _today;
  bool _busy = false;
  String? _error;
  SimulationResult? _result;

  DateTime get _today {
    final DateTime now = ref.read(clockProvider)();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _installments.dispose();
    _rate.dispose();
    _extra.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: _today,
      lastDate: DateTime(_today.year + 1, _today.month, _today.day),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _simulate() async {
    if (!_form.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final AppLocalizations l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    final Result<SimulationResult> result = await ref
        .read(forecastUseCaseProvider)
        .simulate(
          PurchaseDraft(
            name: _name.text.trim().isEmpty
                ? l10n.simulatorDefaultName
                : _name.text.trim(),
            amount: parseMoneyInput(_amount.text)!,
            date: _date,
            method: _method,
            installments: int.tryParse(_installments.text) ?? 1,
            monthlyRatePercent:
                double.tryParse(_rate.text.replaceAll(',', '.')) ?? 0,
            extra:
                parseMoneyInput(_extra.text) ??
                const Money.zero(currency: Currency.cop),
          ),
        );
    if (!mounted) return;
    setState(() {
      _busy = false;
      switch (result) {
        case Ok<SimulationResult>(:final SimulationResult value):
          _result = value;
        case Err<SimulationResult>(:final Failure failure):
          _result = null;
          _error = planningFailureMessage(l10n, failure: failure);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final SimulationResult? result = _result;
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(NexoSizes.gutter),
            children: <Widget>[
              NexoAppBar(
                leading: NexoHeaderButton(
                  icon: LucideIcons.arrowLeft,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => context.pop(),
                ),
                center: const SizedBox.shrink(),
              ),
              const SizedBox(height: NexoSizes.blockGap),
              NexoScreenHeader(
                title: l10n.simulatorTitle,
                subtitle: l10n.simulatorSubtitle,
              ),
              const SizedBox(height: NexoSizes.blockGap),
              NexoInput(
                label: l10n.simulatorNameLabel,
                controller: _name,
                enabled: !_busy,
                textInputAction: TextInputAction.next,
                inputFormatters: <TextInputFormatter>[
                  LengthLimitingTextInputFormatter(60),
                ],
              ),
              const SizedBox(height: NexoSizes.gap * 1.5),
              NexoInput(
                label: l10n.simulatorAmountLabel,
                hint: l10n.amountHint,
                controller: _amount,
                enabled: !_busy,
                keyboardType: TextInputType.number,
                inputFormatters: <TextInputFormatter>[
                  MoneyInputFormatter(locale: l10n.localeName),
                ],
                validator: (String? v) =>
                    (parseMoneyInput(v ?? '')?.isPositive ?? false)
                    ? null
                    : l10n.financeErrorAmount,
              ),
              const SizedBox(height: NexoSizes.gap * 1.5),
              SegmentedButton<PaymentMethod>(
                showSelectedIcon: false,
                segments: <ButtonSegment<PaymentMethod>>[
                  ButtonSegment<PaymentMethod>(
                    value: PaymentMethod.account,
                    label: Text(l10n.simulatorFromAccount),
                  ),
                  ButtonSegment<PaymentMethod>(
                    value: PaymentMethod.card,
                    label: Text(l10n.simulatorWithCard),
                  ),
                ],
                selected: <PaymentMethod>{_method},
                onSelectionChanged: _busy
                    ? null
                    : (Set<PaymentMethod> s) =>
                          setState(() => _method = s.single),
              ),
              if (_method == PaymentMethod.card) ...<Widget>[
                const SizedBox(height: NexoSizes.gap * 1.5),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: NexoInput(
                        label: l10n.simulatorInstallments,
                        controller: _installments,
                        enabled: !_busy,
                        keyboardType: TextInputType.number,
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (String? v) {
                          final int n = int.tryParse(v ?? '') ?? 0;
                          return n >= 1 && n <= PurchaseDraft.maxInstallments
                              ? null
                              : l10n.simulatorErrorInstallments;
                        },
                      ),
                    ),
                    const SizedBox(width: NexoSizes.gap),
                    Expanded(
                      child: NexoInput(
                        label: l10n.simulatorRate,
                        controller: _rate,
                        enabled: !_busy,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (String? v) {
                          final double? r = double.tryParse(
                            (v ?? '').replaceAll(',', '.'),
                          );
                          return r != null &&
                                  r >= 0 &&
                                  r <= PurchaseDraft.maxMonthlyRatePercent
                              ? null
                              : l10n.simulatorErrorRate;
                        },
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: NexoSizes.gap * 1.5),
              NexoInput(
                label: l10n.simulatorExtraLabel,
                hint: l10n.accountLimitHint,
                controller: _extra,
                enabled: !_busy,
                keyboardType: TextInputType.number,
                inputFormatters: <TextInputFormatter>[
                  MoneyInputFormatter(locale: l10n.localeName),
                ],
              ),
              const SizedBox(height: NexoSizes.gap * 1.5),
              NexoCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: const Icon(LucideIcons.calendar),
                  title: Text(l10n.simulatorDateLabel),
                  subtitle: Text(dayLabel(l10n, day: _date, today: _today)),
                  trailing: const Icon(LucideIcons.chevronRight),
                  onTap: _busy ? null : _pickDate,
                ),
              ),
              if (_error case final String error?) ...<Widget>[
                const SizedBox(height: NexoSizes.gap * 1.5),
                Text(
                  error,
                  style: NexoTypography.listRow.copyWith(color: colors.error),
                ),
              ],
              const SizedBox(height: NexoSizes.blockGap),
              NexoPrimaryButton(
                label: l10n.simulatorRun,
                icon: LucideIcons.slidersVertical,
                loading: _busy,
                onPressed: _simulate,
              ),
              if (result != null) ..._results(context, result),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _results(BuildContext context, SimulationResult r) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    String money(Money m) =>
        formatMoney(money: m, locale: l10n.localeName, showDecimals: false);
    final DateFormat day = DateFormat('d MMM y', l10n.localeName);
    Widget scenario({
      required IconData icon,
      required String title,
      required List<String> lines,
      Color? color,
    }) => NexoCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: color ?? colors.textSecondary),
          const SizedBox(width: NexoSizes.gap * 1.5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: NexoTypography.listRow.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                for (final String line in lines)
                  Padding(
                    padding: const EdgeInsets.only(top: NexoSizes.hairline),
                    child: Text(
                      line,
                      style: NexoTypography.label.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    final DateTime? later = r.laterDate;
    return <Widget>[
      const SizedBox(height: NexoSizes.blockGap),
      Text(
        <String>[
          l10n.simulatorTotal(money(r.totalCost)),
          if (r.monthlyPayment.isPositive)
            l10n.simulatorMonthly(money(r.monthlyPayment)),
          if (r.interest.isPositive) l10n.simulatorInterest(money(r.interest)),
        ].join(' · '),
        style: NexoTypography.listRow.copyWith(color: colors.textPrimary),
      ),
      const SizedBox(height: NexoSizes.gap),
      scenario(
        icon: r.fitsNow ? LucideIcons.circleCheck : LucideIcons.triangleAlert,
        color: riskColor(colors, risk: r.riskNow),
        title: l10n.simulatorNowTitle,
        lines: <String>[
          riskMessage(l10n, r.riskNow),
          l10n.projectionLowest(
            money(r.lowestNow),
            day.format(r.lowestDateNow),
          ),
          if (!r.touchesReserved.isZero)
            l10n.simulatorTouchesReserved(money(r.touchesReserved)),
        ],
      ),
      const SizedBox(height: NexoSizes.gap),
      scenario(
        icon: LucideIcons.calendar,
        title: l10n.simulatorLaterTitle,
        lines: <String>[
          if (later == null)
            l10n.simulatorLaterNone
          else if (r.fitsNow)
            l10n.simulatorLaterNotNeeded
          else
            l10n.simulatorLaterDate(day.format(later)),
        ],
      ),
      const SizedBox(height: NexoSizes.gap),
      scenario(
        icon: LucideIcons.scissors,
        title: l10n.simulatorAdjustTitle,
        lines: <String>[
          if (r.monthlyCut.isZero)
            l10n.simulatorAdjustNotNeeded
          else ...<String>[
            l10n.simulatorAdjustCut(money(r.monthlyCut), r.cutMonths),
            for (final CategoryCut c in r.cuts)
              l10n.simulatorAdjustCategory(
                categoryLabel(
                  l10n,
                  TransactionCategory.fromKey(c.category) ??
                      TransactionCategory.otherExpense,
                ),
                money(c.monthly),
              ),
            if (!r.cutFeasible) l10n.simulatorAdjustNotEnough,
          ],
        ],
      ),
      const SizedBox(height: NexoSizes.gap),
      Text(
        l10n.simulatorHelp,
        style: NexoTypography.label.copyWith(color: colors.textSecondary),
      ),
    ];
  }
}
