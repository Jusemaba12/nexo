import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/features/obligations/presentation/helpers/obligation_helpers.dart';
import 'package:nexo/features/planning/application/use_cases/planning_use_case.dart';
import 'package:nexo/features/planning/domain/entities/expected_income.dart';
import 'package:nexo/features/planning/domain/services/income_templates.dart';
import 'package:nexo/features/planning/presentation/helpers/planning_helpers.dart';
import 'package:nexo/features/planning/presentation/providers/planning/planning_provider.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/shared/application/services/clock.dart';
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
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_input.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';

/// Crear (con plantillas: sueldo, quincena, primas, cesantías) o editar un
/// ingreso esperado.
class IncomeFormScreen extends ConsumerStatefulWidget {
  const IncomeFormScreen({super.key, this.incomeId});

  /// Nulo al crear.
  final String? incomeId;

  @override
  ConsumerState<IncomeFormScreen> createState() => _IncomeFormScreenState();
}

class _IncomeFormScreenState extends ConsumerState<IncomeFormScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _amount = TextEditingController();
  ObligationFrequency _frequency = ObligationFrequency.monthly;
  late DateTime _date = _today;
  String? _accountId;
  bool _loaded = false;
  bool _busy = false;
  String? _error;

  DateTime get _today {
    final DateTime now = ref.read(clockProvider)();
    return DateTime(now.year, now.month, now.day);
  }

  ExpectedIncome? get _editing {
    final String? id = widget.incomeId;
    return id == null
        ? null
        : ref.read(planningControllerProvider).value?.incomeById(id);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ExpectedIncome? i = _editing;
    if (_loaded || i == null) return;
    _loaded = true;
    _name.text = i.name;
    _amount.text = moneyInputText(i.amount, locale: context.l10n.localeName);
    _frequency = i.frequency;
    _date = i.nextDate;
    _accountId = i.accountId;
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _useTemplate(IncomeTemplate template) {
    setState(() {
      _name.text = incomeTemplateLabel(context.l10n, template);
      _frequency = template.frequency;
      _date = template.suggestedDate(today: _today);
    });
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(_today.year - 1),
      lastDate: DateTime(_today.year + 3),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final AppLocalizations l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    final Result<String> result = await ref
        .read(planningControllerProvider.notifier)
        .saveIncome(
          ExpectedIncomeDraft(
            id: widget.incomeId,
            name: _name.text,
            amount: parseMoneyInput(_amount.text)!,
            frequency: _frequency,
            firstDate: _date,
            accountId: _accountId,
          ),
        );
    if (!mounted) return;
    switch (result) {
      case Ok<String>():
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.incomeSaved)));
        context.pop();
      case Err<String>(:final Failure failure):
        setState(() {
          _busy = false;
          _error = planningFailureMessage(l10n, failure: failure);
        });
    }
  }

  Future<void> _archive(ExpectedIncome income) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final Result<void> result = await ref
        .read(planningControllerProvider.notifier)
        .archiveIncome(income);
    if (!mounted) return;
    switch (result) {
      case Ok<void>():
        messenger.showSnackBar(SnackBar(content: Text(l10n.incomeArchived)));
        context.pop();
      case Err<void>(:final Failure failure):
        setState(() => _error = planningFailureMessage(l10n, failure: failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final ExpectedIncome? editing = _editing;
    final List<FinancialAccount> accounts = <FinancialAccount>[
      for (final FinancialAccount a
          in ref.watch(financeControllerProvider).value?.snapshot.accounts ??
              const <FinancialAccount>[])
        if (!a.isCreditCard) a,
    ];
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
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
                title: editing == null
                    ? l10n.incomeNewTitle
                    : l10n.incomeEditTitle,
              ),
              if (editing == null) ...<Widget>[
                const SizedBox(height: NexoSizes.blockGap),
                Wrap(
                  spacing: NexoSizes.gap,
                  runSpacing: NexoSizes.gap / 2,
                  children: <Widget>[
                    for (final IncomeTemplate t in IncomeTemplate.values)
                      ActionChip(
                        label: Text(incomeTemplateLabel(l10n, t)),
                        onPressed: _busy ? null : () => _useTemplate(t),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: NexoSizes.blockGap),
              NexoInput(
                label: l10n.obligationNameLabel,
                controller: _name,
                enabled: !_busy,
                textInputAction: TextInputAction.next,
                inputFormatters: <TextInputFormatter>[
                  LengthLimitingTextInputFormatter(
                    PlanningUseCase.maxNameLength,
                  ),
                ],
                validator: (String? value) => (value ?? '').trim().isEmpty
                    ? l10n.obligationErrorName
                    : null,
              ),
              const SizedBox(height: NexoSizes.gap * 1.5),
              NexoInput(
                label: l10n.obligationAmountLabel,
                hint: l10n.amountHint,
                controller: _amount,
                enabled: !_busy,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                inputFormatters: <TextInputFormatter>[
                  MoneyInputFormatter(locale: l10n.localeName),
                ],
                validator: (String? value) =>
                    (parseMoneyInput(value ?? '')?.isPositive ?? false)
                    ? null
                    : l10n.financeErrorAmount,
              ),
              const SizedBox(height: NexoSizes.gap * 1.5),
              NexoCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: <Widget>[
                    ListTile(
                      leading: const Icon(FeatherIcons.refreshCw),
                      title: Text(l10n.obligationFrequencyLabel),
                      trailing: DropdownButton<ObligationFrequency>(
                        value: _frequency,
                        underline: const SizedBox.shrink(),
                        items: <DropdownMenuItem<ObligationFrequency>>[
                          for (final ObligationFrequency f
                              in ObligationFrequency.values)
                            DropdownMenuItem<ObligationFrequency>(
                              value: f,
                              child: Text(frequencyLabel(l10n, f)),
                            ),
                        ],
                        onChanged: _busy
                            ? null
                            : (ObligationFrequency? f) =>
                                  setState(() => _frequency = f ?? _frequency),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(FeatherIcons.calendar),
                      title: Text(l10n.incomeDateLabel),
                      subtitle: Text(dayLabel(l10n, day: _date, today: _today)),
                      trailing: const Icon(FeatherIcons.chevronRight),
                      onTap: _busy ? null : _pickDate,
                    ),
                    if (accounts.isNotEmpty)
                      ListTile(
                        leading: const Icon(FeatherIcons.pocket),
                        title: Text(l10n.incomeAccountLabel),
                        trailing: DropdownButton<String?>(
                          value:
                              accounts.any(
                                (FinancialAccount a) => a.id == _accountId,
                              )
                              ? _accountId
                              : null,
                          underline: const SizedBox.shrink(),
                          items: <DropdownMenuItem<String?>>[
                            DropdownMenuItem<String?>(
                              child: Text(l10n.obligationAnyAccount),
                            ),
                            for (final FinancialAccount a in accounts)
                              DropdownMenuItem<String?>(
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
              const SizedBox(height: NexoSizes.gap),
              Text(
                l10n.incomeHelp,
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
                label: l10n.obligationSave,
                loading: _busy,
                onPressed: _save,
              ),
              if (editing != null) ...<Widget>[
                const SizedBox(height: NexoSizes.gap * 1.5),
                NexoSecondaryButton(
                  label: l10n.obligationArchive,
                  icon: FeatherIcons.archive,
                  onPressed: _busy ? null : () => _archive(editing),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
