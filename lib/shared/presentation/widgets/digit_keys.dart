import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Deja usar el teclado físico (la web en un computador) con un teclado
/// numérico en pantalla: los números llaman a [onDigit] y la tecla de borrar
/// a [onDelete]. Escucha el teclado de toda la app, pero solo responde si su
/// pantalla es la de arriba, está a la vista y no hay un campo de texto con
/// el foco (la pantalla de bloqueo se pinta encima de la app, así que el
/// foco no sirve para saberlo).
class DigitKeys extends StatefulWidget {
  const DigitKeys({
    super.key,
    required this.onDigit,
    required this.onDelete,
    required this.child,
    this.enabled = true,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onDelete;
  final bool enabled;
  final Widget child;

  @override
  State<DigitKeys> createState() => _DigitKeysState();
}

class _DigitKeysState extends State<DigitKeys> {
  static final RegExp _digit = RegExp(r'^[0-9]$');

  static final Map<LogicalKeyboardKey, String> _numpad =
      <LogicalKeyboardKey, String>{
        LogicalKeyboardKey.numpad0: '0',
        LogicalKeyboardKey.numpad1: '1',
        LogicalKeyboardKey.numpad2: '2',
        LogicalKeyboardKey.numpad3: '3',
        LogicalKeyboardKey.numpad4: '4',
        LogicalKeyboardKey.numpad5: '5',
        LogicalKeyboardKey.numpad6: '6',
        LogicalKeyboardKey.numpad7: '7',
        LogicalKeyboardKey.numpad8: '8',
        LogicalKeyboardKey.numpad9: '9',
      };

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  /// Si este teclado es el que se ve ahora.
  bool _active() {
    if (!mounted || !widget.enabled) return false;
    if (!TickerMode.valuesOf(context).enabled) return false;
    if (ModalRoute.of(context)?.isCurrent == false) return false;
    final BuildContext? focused = FocusManager.instance.primaryFocus?.context;
    if (focused == null || !focused.mounted) return true;
    return focused.widget is! EditableText &&
        focused.findAncestorWidgetOfExactType<EditableText>() == null;
  }

  bool _onKey(KeyEvent event) {
    if (event is KeyUpEvent || !_active()) return false;
    if (event.logicalKey == LogicalKeyboardKey.backspace) {
      widget.onDelete();
      return true;
    }
    final String? character = _numpad[event.logicalKey] ?? event.character;
    if (character != null && _digit.hasMatch(character)) {
      widget.onDigit(character);
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
