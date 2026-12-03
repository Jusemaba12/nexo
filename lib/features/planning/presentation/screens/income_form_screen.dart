import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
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
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_form.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_section_label.dart';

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

  /// «Más detalles» desplegado.
  bool _details = false;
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
    _details = i.accountId != null;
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
    final FinancialAccount? account = accounts
        .where((FinancialAccount a) => a.id == _accountId)
        .firstOrNull;
    return NexoFormScaffold(
      formKey: _form,
      title: editing == null ? l10n.incomeNewTitle : l10n.incomeEditTitle,
      submitLabel: l10n.obligationSave,
      loading: _busy,
      error: _error,
      onSubmit: _save,
      children: <Widget>[
        NexoAmountField(
          label: l10n.obligationAmountLabel,
          controller: _amount,
          enabled: !_busy,
          validator: (String? value) =>
              (parseMoneyInput(value ?? '')?.isPositive ?? false)
              ? null
              : l10n.financeErrorAmount,
        ),
        if (editing == null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: NexoSizes.small,
            children: <Widget>[
              NexoSectionLabel(text: l10n.formTemplates),
              // En una fila que se desliza, para no empujar el formulario.
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: Row(
                  spacing: NexoSizes.small,
                  children: <Widget>[
                    for (final IncomeTemplate t in IncomeTemplate.values)
                      ActionChip(
                        label: Text(incomeTemplateLabel(l10n, t)),
                        onPressed: _busy ? null : () => _useTemplate(t),
                      ),
                  ],
                ),
              ),
            ],
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: NexoSizes.small,
          children: <Widget>[
            NexoGroupedList(
              children: <Widget>[
                NexoFormTextField(
                  label: l10n.obligationNameLabel,
                  controller: _name,
                  enabled: !_busy,
                  textInputAction: TextInputAction.done,
                  inputFormatters: <TextInputFormatter>[
                    LengthLimitingTextInputFormatter(
                      PlanningUseCase.maxNameLength,
                    ),
                  ],
                  validator: (String? value) => (value ?? '').trim().isEmpty
                      ? l10n.obligationErrorName
                      : null,
                ),
                NexoFormValueRow(
                  label: l10n.obligationFrequencyLabel,
                  value: frequencyLabel(l10n, _frequency),
                  onTap: _busy ? null : _pickFrequency,
                ),
                NexoFormValueRow(
                  label: l10n.incomeDateLabel,
                  value: dayLabel(l10n, day: _date, today: _today),
                  onTap: _busy ? null : _pickDate,
                ),
              ],
            ),
            Text(
              l10n.incomeHelp,
              style: NexoTypography.helper.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
        if (accounts.isNotEmpty)
          NexoMoreDetails(
            label: l10n.formMoreDetails,
            expanded: _details,
            onToggle: () => setState(() => _details = !_details),
            children: <Widget>[
              NexoGroupedList(
                children: <Widget>[
                  NexoFormValueRow(
                    label: l10n.incomeAccountLabel,
                    value: account?.name ?? l10n.obligationAnyAccount,
                    placeholder: account == null,
                    onTap: _busy ? null : () => _pickAccount(accounts),
                  ),
                ],
              ),
            ],
          ),
        if (editing != null)
          NexoSecondaryButton(
            label: l10n.obligationArchive,
            icon: LucideIcons.archive,
            onPressed: _busy ? null : () => _archive(editing),
          ),
      ],
    );
  }

  Future<void> _pickFrequency() async {
    final AppLocalizations l10n = context.l10n;
    final ({ObligationFrequency value})? picked =
        await showNexoPicker<ObligationFrequency>(
          context,
          title: l10n.obligationFrequencyLabel,
          selected: _frequency,
          options: <NexoPickerOption<ObligationFrequency>>[
            for (final ObligationFrequency f in ObligationFrequency.values)
              (
                value: f,
                label: frequencyLabel(l10n, f),
                subtitle: null,
                icon: null,
              ),
          ],
        );
    if (picked != null) setState(() => _frequency = picked.value);
  }

  Future<void> _pickAccount(List<FinancialAccount> accounts) async {
    final AppLocalizations l10n = context.l10n;
    final ({String? value})? picked = await showNexoPicker<String?>(
      context,
      title: l10n.incomeAccountLabel,
      selected: accounts.any((FinancialAccount a) => a.id == _accountId)
          ? _accountId
          : null,
      options: <NexoPickerOption<String?>>[
        (
          value: null,
          label: l10n.obligationAnyAccount,
          subtitle: null,
          icon: LucideIcons.layoutGrid,
        ),
        for (final FinancialAccount a in accounts)
          (
            value: a.id,
            label: a.name,
            subtitle: null,
            icon: accountIcon(a.kind),
          ),
      ],
    );
    if (picked != null) setState(() => _accountId = picked.value);
  }
}
