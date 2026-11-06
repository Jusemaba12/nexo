import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_sheet.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_input.dart';

/// Hoja para cambiar un texto corto (un nombre, una nota). [onSave] guarda y
/// devuelve el mensaje de error, o nulo si salió bien; entonces la hoja se
/// cierra y devuelve verdadero. Con [emptyMessage] el texto es obligatorio.
Future<bool> showTextEditSheet({
  required BuildContext context,
  required String title,
  required String label,
  required String initialValue,
  required int maxLength,
  required Future<String?> Function(String value) onSave,
  String? emptyMessage,
}) async =>
    await showNexoBottomSheet<bool>(
      context: context,
      title: title,
      child: _TextEditForm(
        label: label,
        initialValue: initialValue,
        maxLength: maxLength,
        emptyMessage: emptyMessage,
        onSave: onSave,
      ),
    ) ??
    false;

class _TextEditForm extends StatefulWidget {
  const _TextEditForm({
    required this.label,
    required this.initialValue,
    required this.maxLength,
    required this.emptyMessage,
    required this.onSave,
  });

  final String label;
  final String initialValue;
  final int maxLength;
  final String? emptyMessage;
  final Future<String?> Function(String value) onSave;

  @override
  State<_TextEditForm> createState() => _TextEditFormState();
}

class _TextEditFormState extends State<_TextEditForm> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  late final TextEditingController _text = TextEditingController(
    text: widget.initialValue,
  );
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final NavigatorState navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final String? error = await widget.onSave(_text.text);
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
      // Que el teclado no tape el campo.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            NexoInput(
              label: widget.label,
              controller: _text,
              enabled: !_busy,
              autofocus: true,
              textInputAction: TextInputAction.done,
              inputFormatters: <TextInputFormatter>[
                LengthLimitingTextInputFormatter(widget.maxLength),
              ],
              onSubmitted: (_) => _save(),
              validator: (String? value) =>
                  widget.emptyMessage != null && (value?.trim().isEmpty ?? true)
                  ? widget.emptyMessage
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
