import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_input.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_sheet.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_input.dart';

/// Hoja para escribir un importe en pesos (p. ej. el saldo que muestra el
/// banco). [onSave] guarda y devuelve el mensaje de error, o nulo si salió
/// bien; entonces la hoja se cierra y devuelve verdadero.
Future<bool> showMoneySheet({
  required BuildContext context,
  required String title,
  required String message,
  required String label,
  required Future<String?> Function(Money amount) onSave,
  Money? initial,
}) async =>
    await showNexoBottomSheet<bool>(
      context: context,
      title: title,
      child: _MoneyForm(
        message: message,
        label: label,
        initial: initial,
        onSave: onSave,
      ),
    ) ??
    false;

class _MoneyForm extends StatefulWidget {
  const _MoneyForm({
    required this.message,
    required this.label,
    required this.initial,
    required this.onSave,
  });

  final String message;
  final String label;
  final Money? initial;
  final Future<String?> Function(Money amount) onSave;

  @override
  State<_MoneyForm> createState() => _MoneyFormState();
}

class _MoneyFormState extends State<_MoneyForm> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  late final TextEditingController _amount = TextEditingController();
  bool _busy = false;
  String? _error;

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
    final String? error = await widget.onSave(parseMoneyInput(_amount.text)!);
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
