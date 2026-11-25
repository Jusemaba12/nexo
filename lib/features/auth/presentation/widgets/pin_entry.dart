import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nexo/features/auth/domain/services/pin_rules.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_pin_pad.dart';

/// Escribe un PIN con el teclado de NEXO. Al llegar a [pinLength] dígitos
/// llama a [onCompleted]; si devuelve un mensaje, lo muestra y vacía los
/// puntos para volver a intentarlo. Para empezar de cero en otro paso, dar
/// otra `key`.
class PinEntry extends StatefulWidget {
  const PinEntry({
    super.key,
    required this.title,
    required this.onCompleted,
    this.subtitle,
    this.initialError,
    this.onBiometrics,
    this.biometricsIcon,
    this.biometricsLabel,
    this.showHeading = true,
  });

  final String title;

  /// Sin título ni subtítulo visibles (la pantalla de bloqueo del Figma solo
  /// tiene los puntos); el título queda para los lectores de pantalla.
  final bool showHeading;
  final String? subtitle;

  /// Mensaje que trae el paso anterior (p. ej. «Los PIN no coinciden»).
  final String? initialError;

  /// Devuelve el mensaje de error, o nulo si el PIN sirvió.
  final Future<String?> Function(String pin) onCompleted;
  final VoidCallback? onBiometrics;
  final Widget? biometricsIcon;
  final String? biometricsLabel;

  @override
  State<PinEntry> createState() => _PinEntryState();
}

class _PinEntryState extends State<PinEntry> {
  String _pin = '';
  late String? _error = widget.initialError;
  bool _busy = false;

  Future<void> _add(String digit) async {
    if (_busy || _pin.length >= pinLength) return;
    setState(() {
      _pin += digit;
      _error = null;
    });
    if (_pin.length < pinLength) return;
    setState(() => _busy = true);
    final String? error = await widget.onCompleted(_pin);
    if (!mounted) return;
    if (error != null) HapticFeedback.heavyImpact();
    setState(() {
      _busy = false;
      if (error != null) {
        _error = error;
        _pin = '';
      }
    });
  }

  void _delete() {
    if (_busy || _pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (!widget.showHeading)
          Semantics(header: true, label: widget.title, child: const SizedBox())
        else
          Semantics(
            header: true,
            child: Text(
              widget.title,
              textAlign: TextAlign.center,
              style: NexoTypography.cardTitle.copyWith(
                color: colors.textPrimary,
              ),
            ),
          ),
        if (widget.showHeading && widget.subtitle != null) ...<Widget>[
          const SizedBox(height: NexoSizes.gap),
          Text(
            widget.subtitle!,
            textAlign: TextAlign.center,
            style: NexoTypography.text.copyWith(color: colors.textSecondary),
          ),
        ],
        if (widget.showHeading)
          const SizedBox(height: NexoSizes.blockGap + NexoSizes.gap),
        NexoPinDots(
          length: pinLength,
          filled: _pin.length,
          error: _error != null,
          label: l10n.pinDigits(_pin.length, pinLength),
        ),
        // Alto fijo para que el teclado no salte al aparecer el mensaje.
        SizedBox(
          height: 64,
          child: Center(
            child: _error == null
                ? null
                : Semantics(
                    liveRegion: true,
                    child: Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: NexoTypography.listRow.copyWith(
                        color: colors.error,
                      ),
                    ),
                  ),
          ),
        ),
        NexoPinPad(
          enabled: !_busy,
          onDigit: _add,
          onDelete: _delete,
          deleteLabel: l10n.pinDelete,
          onBiometrics: widget.onBiometrics,
          biometricsIcon: widget.biometricsIcon,
          biometricsLabel: widget.biometricsLabel,
        ),
      ],
    );
  }
}
