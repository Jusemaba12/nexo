import 'package:flutter/material.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_input.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_sheet.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_input.dart';

/// Hoja para escribir un importe en pesos (p. ej. el saldo que muestra el
/// banco). [onSave] guarda y devuelve el mensaje de error, o nulo si salió
/// bien; entonces la hoja se cierra y devuelve verdadero.
///
/// Con [dated] pide también una fecha (hoy por defecto, nunca futura) y
/// guarda con su `onSave` en lugar de [onSave] (ADR-023: el saldo
/// confirmado con fecha).
Future<bool> showMoneySheet({
  required BuildContext context,
  required String title,
  required String message,
  required String label,
  required Future<String?> Function(Money amount) onSave,
  Money? initial,
  DatedSave? dated,
}) async =>
    await showNexoBottomSheet<bool>(
      context: context,
      title: title,
      child: _MoneyForm(
        message: message,
        label: label,
        initial: initial,
        onSave: onSave,
        dated: dated,
      ),
    ) ??
    false;

/// La fecha que pide [showMoneySheet]: su etiqueta, el día de hoy (el
/// máximo y el valor inicial) y cómo guardar el importe con el día elegido.
typedef DatedSave = ({
  String label,
  DateTime today,
  Future<String?> Function(Money amount, DateTime day) onSave,
});

class _MoneyForm extends StatefulWidget {
  const _MoneyForm({
    required this.message,
    required this.label,
    required this.initial,
    required this.onSave,
    required this.dated,
  });

  final String message;
  final String label;
  final Money? initial;
  final Future<String?> Function(Money amount) onSave;
  final DatedSave? dated;

  @override
  State<_MoneyForm> createState() => _MoneyFormState();
}

class _MoneyFormState extends State<_MoneyForm> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  late final TextEditingController _amount = TextEditingController();
  bool _busy = false;
  String? _error;
  late DateTime? _day = widget.dated?.today;

  Future<void> _pickDay(DateTime today) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _day ?? today,
      firstDate: DateTime(today.year - 5),
      lastDate: today,
    );
    if (picked != null) setState(() => _day = picked);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Money? initial = widget.initial;
    if (initial != null && _amount.text.isEmpty) {
      _amount.text = moneyInputText(initial, locale: context.l10n.localeName);
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final NavigatorState navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final Money amount = parseMoneyInput(_amount.text)!;
    final String? error = switch ((widget.dated, _day)) {
      (final DatedSave dated, final DateTime day) => await dated.onSave(
        amount,
        day,
      ),
      _ => await widget.onSave(amount),
    };
    if (!mounted) return;
    if (error == null) {
      navigator.pop(true);
      return;
    }
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              widget.message,
              style: NexoTypography.listRow.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: NexoSizes.blockGap),
            NexoInput(
              label: widget.label,
              hint: context.l10n.amountHint,
              controller: _amount,
              enabled: !_busy,
              autofocus: true,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: <MoneyInputFormatter>[
                MoneyInputFormatter(locale: context.l10n.localeName),
              ],
              onSubmitted: (_) => _save(),
              validator: (String? value) => parseMoneyInput(value ?? '') == null
                  ? context.l10n.financeErrorAmountEmpty
                  : null,
            ),
            if ((widget.dated, _day) case (
              final DatedSave dated,
              final DateTime day,
            )) ...<Widget>[
              const SizedBox(height: NexoSizes.gap),
              NexoGroupedList(
                children: <Widget>[
                  NexoListRow(
                    title: dated.label,
                    value: dayLabel(context.l10n, day: day, today: dated.today),
                    onTap: _busy ? null : () => _pickDay(dated.today),
                  ),
                ],
              ),
            ],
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
              label: context.l10n.save,
              loading: _busy,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
