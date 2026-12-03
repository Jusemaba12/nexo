import 'package:flutter/widgets.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';

/// Oculta las cifras de lo que envuelve (el ojo de Inicio), para mirar la
/// app delante de otras personas. `NexoAmount` y [shownMoney] lo leen.
class HiddenAmounts extends InheritedWidget {
  const HiddenAmounts({super.key, required this.hidden, required super.child});

  final bool hidden;

  /// Lo que se ve en lugar de la cifra.
  static const String mask = '••••••';

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HiddenAmounts>()?.hidden ??
      false;

  @override
  bool updateShouldNotify(HiddenAmounts oldWidget) =>
      hidden != oldWidget.hidden;
}

/// [formatted] o, si las cifras están ocultas, la máscara con el símbolo.
String shownMoney(BuildContext context, {required String formatted}) =>
    HiddenAmounts.of(context) ? '\$ ${HiddenAmounts.mask}' : formatted;

/// Lo que dice el lector de pantalla en lugar de una cifra oculta.
String hiddenAmountLabel(BuildContext context) => context.l10n.amountHidden;
