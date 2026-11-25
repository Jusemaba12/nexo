import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nexo/features/obligations/application/use_cases/obligations_use_case.dart';
import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/features/obligations/domain/services/obligation_templates.dart';
import 'package:nexo/features/obligations/presentation/helpers/obligation_helpers.dart';
import 'package:nexo/features/obligations/presentation/providers/obligations/obligations_provider.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/widgets/category_sheet.dart';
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

/// Crear (con plantillas colombianas) o editar una obligación.
class ObligationFormScreen extends ConsumerStatefulWidget {
  const ObligationFormScreen({super.key, this.obligationId});

  /// Nulo al crear.
  final String? obligationId;

  @override
  ConsumerState<ObligationFormScreen> createState() =>
      _ObligationFormScreenState();
}

class _ObligationFormScreenState extends ConsumerState<ObligationFormScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _amount = TextEditingController();
  TransactionCategory _category = TransactionCategory.housing;
  ObligationFrequency _frequency = ObligationFrequency.monthly;
  late DateTime _firstDue = _today;
  String? _accountId;
  bool _loaded = false;
  bool _busy = false;
  String? _error;

  DateTime get _today {
    final DateTime now = ref.read(clockProvider)();
    return DateTime(now.year, now.month, now.day);
  }

  Obligation? get _editing {
    final String? id = widget.obligationId;
    if (id == null) return null;
    return ref
        .read(obligationsControllerProvider)
        .value
        ?.where((Obligation o) => o.id == id)
        .firstOrNull;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Obligation? o = _editing;
    if (_loaded || o == null) return;
    _loaded = true;
    _name.text = o.name;
    _amount.text = moneyInputText(o.amount, locale: context.l10n.localeName);
    _category = o.category;
    _frequency = o.frequency;
    _firstDue = o.nextDue;
    _accountId = o.accountId;
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _useTemplate(ObligationTemplate template) {
    setState(() {
      _name.text = templateLabel(context.l10n, template);
      _category = template.category;
      _frequency = template.frequency;
      _firstDue = template.suggestedDue(today: _today);
    });
  }

  Future<void> _pickCategory() async {
    final TransactionCategory? picked = await showCategorySheet(
      context: context,
      income: false,
      selected: _category,
    );
    if (picked != null) setState(() => _category = picked);
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _firstDue,
      firstDate: DateTime(_today.year - 1),
      lastDate: DateTime(_today.year + 3),
    );
    if (picked != null) setState(() => _firstDue = picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final AppLocalizations l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    final Result<String> result = await ref
        .read(obligationsControllerProvider.notifier)
        .save(
          ObligationDraft(
            id: widget.obligationId,
            name: _name.text,
            amount: parseMoneyInput(_amount.text)!,
            category: _category,
            frequency: _frequency,
            firstDue: _firstDue,
            accountId: _accountId,
          ),
        );
    if (!mounted) return;
    switch (result) {
      case Ok<String>():
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.obligationSaved)));
        context.pop();
      case Err<String>(:final Failure failure):
        setState(() {
          _busy = false;
          _error = obligationFailureMessage(l10n, failure: failure);
        });
    }
  }

  Future<void> _archive(Obligation obligation) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.obligationArchiveTitle(obligation.name)),
        content: Text(l10n.obligationArchiveMessage),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.obligationArchive),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final Result<void> result = await ref
        .read(obligationsControllerProvider.notifier)
        .archive(obligation);
    if (!mounted) return;
    switch (result) {
      case Ok<void>():
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.obligationArchived)),
        );
        context.pop();
      case Err<void>(:final Failure failure):
        setState(
          () => _error = obligationFailureMessage(l10n, failure: failure),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final Obligation? editing = _editing;
    final List<FinancialAccount> accounts =
        ref.watch(financeControllerProvider).value?.snapshot.accounts ??
        const <FinancialAccount>[];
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
                    ? l10n.obligationNewTitle
                    : l10n.obligationEditTitle,
              ),
              if (editing == null) ...<Widget>[
                const SizedBox(height: NexoSizes.blockGap),
                Text(
                  l10n.obligationTemplates,
                  style: NexoTypography.label.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: NexoSizes.gap),
                Wrap(
                  spacing: NexoSizes.gap,
                  runSpacing: NexoSizes.gap / 2,
                  children: <Widget>[
                    for (final ObligationTemplate t
                        in ObligationTemplate.values)
                      ActionChip(
                        avatar: Icon(categoryIcon(t.category), size: 18),
                        label: Text(templateLabel(l10n, t)),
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
                    ObligationsUseCase.maxNameLength,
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
                      leading: Icon(categoryIcon(_category)),
                      title: Text(l10n.transactionCategoryLabel),
                      subtitle: Text(categoryLabel(l10n, _category)),
                      trailing: const Icon(FeatherIcons.chevronRight),
                      onTap: _busy ? null : _pickCategory,
                    ),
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
                      title: Text(l10n.obligationDueLabel),
                      subtitle: Text(
                        dayLabel(l10n, day: _firstDue, today: _today),
                      ),
                      trailing: const Icon(FeatherIcons.chevronRight),
                      onTap: _busy ? null : _pickDate,
                    ),
                    if (accounts.isNotEmpty)
                      ListTile(
                        leading: const Icon(FeatherIcons.pocket),
                        title: Text(l10n.obligationAccountLabel),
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
                l10n.obligationMatchHelp,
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
