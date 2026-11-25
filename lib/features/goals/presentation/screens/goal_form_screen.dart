import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nexo/features/goals/application/use_cases/goals_use_case.dart';
import 'package:nexo/features/goals/domain/entities/goal.dart';
import 'package:nexo/features/goals/domain/services/goal_planning.dart';
import 'package:nexo/features/goals/presentation/helpers/goal_helpers.dart';
import 'package:nexo/features/goals/presentation/providers/goals/goals_provider.dart';
import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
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

/// Crear o editar una meta. Para el fondo de emergencias sugiere seis meses
/// del gasto del mes pasado.
class GoalFormScreen extends ConsumerStatefulWidget {
  const GoalFormScreen({super.key, this.goalId});

  /// Nulo al crear.
  final String? goalId;

  @override
  ConsumerState<GoalFormScreen> createState() => _GoalFormScreenState();
}

class _GoalFormScreenState extends ConsumerState<GoalFormScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _target = TextEditingController();
  GoalKind _kind = GoalKind.custom;
  DateTime? _date;
  bool _loaded = false;
  bool _busy = false;
  String? _error;

  DateTime get _today {
    final DateTime now = ref.read(clockProvider)();
    return DateTime(now.year, now.month, now.day);
  }

  Goal? get _editing {
    final String? id = widget.goalId;
    if (id == null) return null;
    return ref
        .read(goalsControllerProvider)
        .value
        ?.where((Goal g) => g.id == id)
        .firstOrNull;
  }

  /// Seis meses del gasto del mes pasado (o del actual si aún no hay).
  Money? get _emergencySuggestion {
    final FinancialSnapshot? s = ref
        .read(financeControllerProvider)
        .value
        ?.snapshot;
    if (s == null) return null;
    final Money base = s.previousExpense.isPositive
        ? s.previousExpense
        : s.expense;
    return base.isPositive
        ? Money(minor: base.minor * emergencyMonths, currency: base.currency)
        : null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Goal? g = _editing;
    if (_loaded || g == null) return;
    _loaded = true;
    _name.text = g.name;
    _target.text = moneyInputText(g.target, locale: context.l10n.localeName);
    _kind = g.kind;
    _date = g.targetDate;
  }

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  void _pickKind(GoalKind kind) {
    final AppLocalizations l10n = context.l10n;
    setState(() {
      final bool defaultName =
          _name.text.trim().isEmpty ||
          GoalKind.values.any(
            (GoalKind k) => goalKindLabel(l10n, k) == _name.text,
          );
      _kind = kind;
      if (defaultName && kind != GoalKind.custom) {
        _name.text = goalKindLabel(l10n, kind);
      }
    });
  }

  Future<void> _pickDate() async {
    final DateTime first = _today.add(const Duration(days: 1));
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime(_today.year + 1, _today.month, _today.day),
      firstDate: first,
      lastDate: DateTime(_today.year + 30),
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
        .read(goalsControllerProvider.notifier)
        .save(
          GoalDraft(
            id: widget.goalId,
            name: _name.text,
            kind: _kind,
            target: parseMoneyInput(_target.text)!,
            targetDate: _date,
          ),
        );
    if (!mounted) return;
    switch (result) {
      case Ok<String>():
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.goalSaved)));
        context.pop();
      case Err<String>(:final Failure failure):
        setState(() {
          _busy = false;
          _error = goalFailureMessage(l10n, failure: failure);
        });
    }
  }

  Future<void> _archive(Goal goal) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.goalArchiveTitle(goal.name)),
        content: Text(l10n.goalArchiveMessage),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.goalArchive),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final Result<void> result = await ref
        .read(goalsControllerProvider.notifier)
        .archive(goal);
    if (!mounted) return;
    switch (result) {
      case Ok<void>():
        messenger.showSnackBar(SnackBar(content: Text(l10n.goalArchived)));
        context.pop();
      case Err<void>(:final Failure failure):
        setState(() => _error = goalFailureMessage(l10n, failure: failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final Goal? editing = _editing;
    final Money? suggestion = _kind == GoalKind.emergency
        ? _emergencySuggestion
        : null;
    final DateTime? date = _date;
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
                title: editing == null ? l10n.goalNewTitle : l10n.goalEditTitle,
              ),
              const SizedBox(height: NexoSizes.blockGap),
              Wrap(
                spacing: NexoSizes.gap,
                runSpacing: NexoSizes.gap / 2,
                children: <Widget>[
                  for (final GoalKind k in GoalKind.values)
                    ChoiceChip(
                      avatar: Icon(goalKindIcon(k), size: 18),
                      label: Text(goalKindLabel(l10n, k)),
                      selected: _kind == k,
                      onSelected: _busy ? null : (_) => _pickKind(k),
                    ),
                ],
              ),
              const SizedBox(height: NexoSizes.blockGap),
              NexoInput(
                label: l10n.goalNameLabel,
                controller: _name,
                enabled: !_busy,
                textInputAction: TextInputAction.next,
                inputFormatters: <TextInputFormatter>[
                  LengthLimitingTextInputFormatter(GoalsUseCase.maxNameLength),
                ],
                validator: (String? value) =>
                    (value ?? '').trim().isEmpty ? l10n.goalErrorName : null,
              ),
              const SizedBox(height: NexoSizes.gap * 1.5),
              NexoInput(
                label: l10n.goalTargetLabel,
                hint: l10n.amountHint,
                controller: _target,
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
              if (suggestion != null) ...<Widget>[
                const SizedBox(height: NexoSizes.gap),
                Text(
                  l10n.goalEmergencySuggestion(
                    formatMoney(
                      money: suggestion,
                      locale: l10n.localeName,
                      showDecimals: false,
                    ),
                  ),
                  style: NexoTypography.label.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(
                            () => _target.text = moneyInputText(
                              suggestion,
                              locale: l10n.localeName,
                            ),
                          ),
                    child: Text(l10n.goalUseSuggestion),
                  ),
                ),
              ],
              const SizedBox(height: NexoSizes.gap * 1.5),
              NexoCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: const Icon(FeatherIcons.calendar),
                  title: Text(l10n.goalDateLabel),
                  subtitle: Text(
                    date == null
                        ? l10n.goalNoDate
                        : dayLabel(l10n, day: date, today: _today),
                  ),
                  trailing: date == null
                      ? const Icon(FeatherIcons.chevronRight)
                      : IconButton(
                          tooltip: l10n.goalClearDate,
                          icon: const Icon(FeatherIcons.x),
                          onPressed: _busy
                              ? null
                              : () => setState(() => _date = null),
                        ),
                  onTap: _busy ? null : _pickDate,
                ),
              ),
              const SizedBox(height: NexoSizes.gap),
              Text(
                l10n.goalVirtualHelp,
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
                label: l10n.goalSave,
                loading: _busy,
                onPressed: _save,
              ),
              if (editing != null) ...<Widget>[
                const SizedBox(height: NexoSizes.gap * 1.5),
                NexoSecondaryButton(
                  label: l10n.goalArchive,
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
