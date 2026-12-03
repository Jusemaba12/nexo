import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_input.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_sheet.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_month_picker.dart';

/// Formulario de pantalla completa (NEXO 3): arriba «Cancelar» y el título
/// centrado; en medio la cifra primero, la lista agrupada y «Más detalles»;
/// abajo el botón fijo, que sube con el teclado, con el error encima si lo
/// hay. La lista construye todos los campos: `Form.validate()` solo revisa
/// los que están montados.
class NexoFormScaffold extends StatelessWidget {
  const NexoFormScaffold({
    super.key,
    required this.formKey,
    required this.title,
    required this.children,
    required this.submitLabel,
    required this.onSubmit,
    this.loading = false,
    this.error,
  });

  final GlobalKey<FormState> formKey;
  final String title;
  final List<Widget> children;
  final String submitLabel;

  /// Nulo deja el botón desactivado.
  final VoidCallback? onSubmit;
  final bool loading;
  final String? error;

  static const double _gap = 22;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final String? message = error;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Form(
          key: formKey,
          child: Column(
            children: <Widget>[
              SizedBox(
                height: 56,
                child: NavigationToolbar(
                  leading: TextButton(
                    onPressed: () => context.pop(),
                    child: Text(l10n.cancel),
                  ),
                  middle: Semantics(
                    header: true,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NexoTypography.listRow.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  middleSpacing: NexoSizes.small,
                ),
              ),
              Expanded(
                child: ListView(
                  scrollCacheExtent: const ScrollCacheExtent.pixels(100000),
                  padding: const EdgeInsets.fromLTRB(
                    NexoSizes.gutter,
                    NexoSizes.small,
                    NexoSizes.gutter,
                    NexoSizes.blockGap,
                  ),
                  children: <Widget>[
                    for (final (int i, Widget child)
                        in children.indexed) ...<Widget>[
                      if (i > 0) const SizedBox(height: _gap),
                      child,
                    ],
                  ],
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.background,
                  border: Border(top: BorderSide(color: colors.divider)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      NexoSizes.gutter,
                      NexoSizes.gap,
                      NexoSizes.gutter,
                      NexoSizes.gap,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      spacing: NexoSizes.gap,
                      children: <Widget>[
                        if (message != null)
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              message,
                              style: NexoTypography.helper.copyWith(
                                color: colors.error,
                              ),
                            ),
                          ),
                        NexoPrimaryButton(
                          label: submitLabel,
                          loading: loading,
                          onPressed: onSubmit,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// La cifra del formulario, grande y centrada: la pregunta encima
/// ([label]), el importe y una ayuda debajo. El error del validador ocupa
/// el lugar de la ayuda, también centrado (el campo alinea los dos como su
/// texto). Lo escrito lleva el «$ » delante; el formateador y
/// `parseMoneyInput` solo leen los dígitos, así que no cambia el valor.
class NexoAmountField extends StatefulWidget {
  const NexoAmountField({
    super.key,
    required this.label,
    required this.controller,
    this.helper,
    this.validator,
    this.enabled = true,
    this.autofocus = false,
    this.textInputAction = TextInputAction.done,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? helper;
  final FormFieldValidator<String>? validator;
  final bool enabled;
  final bool autofocus;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  State<NexoAmountField> createState() => _NexoAmountFieldState();
}

class _NexoAmountFieldState extends State<NexoAmountField> {
  static const double _size = 44;
  static const String _symbol = r'$ ';

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_addSymbol);
    _addSymbol();
  }

  @override
  void didUpdateWidget(NexoAmountField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_addSymbol);
      widget.controller.addListener(_addSymbol);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_addSymbol);
    super.dispose();
  }

  /// Pone el símbolo delante de lo escrito (también si se rellena desde
  /// fuera, como «Usar sugerencia»).
  void _addSymbol() {
    final String text = widget.controller.text;
    if (text.isEmpty || text.startsWith(_symbol)) return;
    final String withSymbol = '$_symbol${text.replaceFirst(r'$', '').trim()}';
    widget.controller.value = TextEditingValue(
      text: withSymbol,
      selection: TextSelection.collapsed(offset: withSymbol.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    const InputBorder none = InputBorder.none;
    final String? helper = widget.helper;
    return TextFormField(
      controller: widget.controller,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      validator: widget.validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      keyboardType: TextInputType.number,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onSubmitted,
      inputFormatters: <TextInputFormatter>[
        MoneyInputFormatter(locale: l10n.localeName),
      ],
      textAlign: TextAlign.center,
      style: NexoTypography.amountHero.copyWith(
        fontSize: _size,
        color: colors.textPrimary,
      ),
      decoration: InputDecoration(
        label: Text(widget.label),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        floatingLabelAlignment: FloatingLabelAlignment.center,
        floatingLabelStyle: NexoTypography.helper.copyWith(
          color: colors.textSecondary,
        ),
        hintText: l10n.amountHint,
        hintStyle: NexoTypography.amountHero.copyWith(
          fontSize: _size,
          // Gris entero: con menos no llega a 3:1 sobre el fondo.
          color: colors.textSecondary,
        ),
        helperText: helper,
        helperMaxLines: 3,
        helperStyle: NexoTypography.helper.copyWith(
          fontSize: 12,
          color: colors.textSecondary,
        ),
        errorMaxLines: 3,
        filled: false,
        border: none,
        enabledBorder: none,
        focusedBorder: none,
        disabledBorder: none,
        errorBorder: none,
        focusedErrorBorder: none,
        contentPadding: const EdgeInsets.only(top: NexoSizes.small),
      ),
    );
  }
}

/// Campo de texto como fila de una lista agrupada: la etiqueta a la
/// izquierda en gris y lo escrito a la derecha. El error va debajo.
class NexoFormTextField extends StatelessWidget {
  const NexoFormTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.validator,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
    this.autofillHints,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final bool autofocus;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    const InputBorder none = InputBorder.none;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NexoSizes.cardPadding),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        autofocus: autofocus,
        autofillHints: autofillHints,
        validator: validator,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        textInputAction: textInputAction,
        onFieldSubmitted: onSubmitted,
        style: NexoTypography.listRow.copyWith(
          fontWeight: FontWeight.w600,
          color: colors.textPrimary,
        ),
        decoration: InputDecoration(
          prefixIcon: NexoFormLabel(text: label),
          prefixIconConstraints: const BoxConstraints(
            minWidth: NexoFormLabel.width,
          ),
          hintText: hint,
          hintStyle: NexoTypography.listRow.copyWith(
            color: colors.textSecondary,
          ),
          filled: false,
          border: none,
          enabledBorder: none,
          focusedBorder: none,
          disabledBorder: none,
          errorBorder: none,
          focusedErrorBorder: none,
          errorMaxLines: 3,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }
}

/// Fila de una lista agrupada que muestra un valor elegido y lo cambia al
/// tocarla: la etiqueta en gris, opcionalmente una marca ([leading]), el
/// valor y la flecha, o un [trailing] propio (por ejemplo, la x para
/// quitar una fecha).
class NexoFormValueRow extends StatelessWidget {
  const NexoFormValueRow({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.leading,
    this.trailing,
    this.placeholder = false,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;
  final Widget? leading;
  final Widget? trailing;

  /// El valor es un texto de relleno («Sin fecha»): va en gris.
  final bool placeholder;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final Widget? mark = leading;
    return Semantics(
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: NexoSizes.cardPadding,
              end: NexoSizes.small,
            ),
            child: Row(
              children: <Widget>[
                NexoFormLabel(text: label),
                if (mark != null) ...<Widget>[
                  mark,
                  const SizedBox(width: NexoSizes.small + 2),
                ],
                Expanded(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: NexoTypography.listRow.copyWith(
                      fontWeight: placeholder
                          ? FontWeight.w400
                          : FontWeight.w600,
                      color: placeholder
                          ? colors.textSecondary
                          : colors.textPrimary,
                    ),
                  ),
                ),
                trailing ??
                    Padding(
                      padding: const EdgeInsets.all(NexoSizes.small),
                      child: Icon(
                        LucideIcons.chevronRight,
                        size: NexoSizes.iconSmall,
                        color: colors.textSecondary,
                      ),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Etiqueta de una fila de formulario, en gris y con ancho fijo para que
/// los valores queden alineados.
class NexoFormLabel extends StatelessWidget {
  const NexoFormLabel({super.key, required this.text});

  final String text;

  static const double width = 100;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(end: NexoSizes.small),
        child: Text(
          text,
          maxLines: 2,
          style: NexoTypography.listRow.copyWith(
            fontSize: 14,
            color: context.colors.textSecondary,
          ),
        ),
      ),
    ),
  );
}

/// «Más detalles» (NEXO 3): enlace que despliega los campos opcionales.
/// Plegados siguen montados, así que el formulario los valida igual.
class NexoMoreDetails extends StatelessWidget {
  const NexoMoreDetails({
    super.key,
    required this.label,
    required this.expanded,
    required this.onToggle,
    required this.children,
  });

  /// Qué hay dentro: «Más detalles (cupo)».
  final String label;
  final bool expanded;
  final VoidCallback onToggle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Center(
        child: NexoLinkButton(
          label: label,
          icon: expanded ? LucideIcons.chevronUp : LucideIcons.chevronDown,
          onPressed: onToggle,
        ),
      ),
      Visibility(
        visible: expanded,
        maintainState: true,
        child: Padding(
          padding: const EdgeInsets.only(top: NexoSizes.small),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: NexoSizes.gap,
            children: children,
          ),
        ),
      ),
    ],
  );
}

/// Una opción de [showNexoPicker].
typedef NexoPickerOption<T> = ({
  T value,
  String label,
  String? subtitle,
  IconData? icon,
});

/// Hoja con la lista de [options] y [selected] marcada; devuelve la
/// elegida (en un registro, para distinguir «nada» de elegir un nulo) o
/// nulo si se cierra sin elegir.
Future<({T value})?> showNexoPicker<T>(
  BuildContext context, {
  required String title,
  required List<NexoPickerOption<T>> options,
  required T selected,
}) => showNexoBottomSheet<({T value})>(
  context: context,
  title: title,
  child: Builder(
    builder: (BuildContext context) => NexoGroupedList(
      children: <Widget>[
        for (final NexoPickerOption<T> o in options)
          NexoListRow(
            title: o.label,
            subtitle: o.subtitle,
            icon: o.icon,
            showChevron: false,
            trailing: o.value == selected ? const NexoCheckMark() : null,
            onTap: () => Navigator.of(context).pop((value: o.value)),
          ),
      ],
    ),
  ),
);
