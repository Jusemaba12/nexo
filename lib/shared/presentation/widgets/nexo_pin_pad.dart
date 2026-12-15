import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/widgets/digit_keys.dart';

/// Puntos del PIN (NEXO 3): los [filled] primeros rellenos en el color del
/// texto y los demás como un aro gris. Con [error] se pintan todos del
/// color de error.
class NexoPinDots extends StatelessWidget {
  const NexoPinDots({
    super.key,
    required this.length,
    required this.filled,
    required this.label,
    this.error = false,
  });

  final int length;
  final int filled;

  /// Para lectores de pantalla, p. ej. «3 de 6 dígitos».
  final String label;
  final bool error;

  static const double _dot = 12;
  static const double _gap = 18;
  static const double _ring = 1.5;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final Color filledColor = error ? colors.error : colors.textPrimary;
    final Color ringColor = error ? colors.error : colors.textSecondary;
    return Semantics(
      label: label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: _gap,
          children: <Widget>[
            for (int i = 0; i < length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: _dot,
                height: _dot,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < filled ? filledColor : Colors.transparent,
                  border: i < filled
                      ? null
                      : Border.all(color: ringColor, width: _ring),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Teclado numérico del PIN (NEXO 3): teclas redondas sobre la superficie,
/// tres columnas, el 0 abajo en el centro, la huella o el rostro a la
/// izquierda en el acento (si hay [onBiometrics]) y borrar a la derecha.
class NexoPinPad extends StatelessWidget {
  const NexoPinPad({
    super.key,
    required this.onDigit,
    required this.onDelete,
    required this.deleteLabel,
    this.onBiometrics,
    this.biometricsIcon,
    this.biometricsLabel,
    this.enabled = true,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onDelete;
  final String deleteLabel;
  final VoidCallback? onBiometrics;

  /// Icono de la huella o del rostro (Face ID del Figma).
  final Widget? biometricsIcon;
  final String? biometricsLabel;
  final bool enabled;

  /// En pantallas más bajas que esto (un iPhone SE, o con texto grande),
  /// las teclas y los espacios se reducen para que quepa todo.
  static const double compactBelow = 700;

  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).height < compactBelow ||
      MediaQuery.textScalerOf(context).scale(1) > 1.3;

  @override
  Widget build(BuildContext context) {
    final bool compact = isCompact(context);
    final double size = compact ? 64 : _PadKey.regular;
    Widget digit(String value) => _PadKey(
      label: value,
      enabled: enabled,
      filled: true,
      size: size,
      onTap: () => onDigit(value),
      child: Text(value),
    );
    final Widget biometrics = switch ((onBiometrics, biometricsIcon)) {
      (final VoidCallback onTap?, final Widget icon?) => _PadKey(
        label: biometricsLabel ?? '',
        enabled: enabled,
        onTap: onTap,
        accent: true,
        size: size,
        child: icon,
      ),
      _ => SizedBox.square(dimension: size),
    };
    return DigitKeys(
      enabled: enabled,
      onDigit: onDigit,
      onDelete: onDelete,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: compact ? 8 : 14,
        children: <Widget>[
          for (final List<String> row in <List<String>>[
            <String>['1', '2', '3'],
            <String>['4', '5', '6'],
            <String>['7', '8', '9'],
          ])
            _row(<Widget>[for (final String value in row) digit(value)]),
          _row(<Widget>[
            biometrics,
            digit('0'),
            _PadKey(
              label: deleteLabel,
              enabled: enabled,
              onTap: onDelete,
              size: size,
              child: const Icon(LucideIcons.delete, size: 26),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _row(List<Widget> keys) => Padding(
    padding: EdgeInsets.zero,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: keys,
    ),
  );
}

class _PadKey extends StatelessWidget {
  const _PadKey({
    required this.label,
    required this.enabled,
    required this.onTap,
    required this.child,
    this.filled = false,
    this.accent = false,
    this.size = _PadKey.regular,
  });

  static const double regular = 72;

  final double size;

  final String label;
  final bool enabled;
  final VoidCallback onTap;
  final Widget child;

  /// Los dígitos van sobre la superficie; borrar y la huella, sin fondo.
  final bool filled;

  /// La huella o el rostro, en el acento.
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return Semantics(
      button: true,
      label: label,
      enabled: enabled,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: Material(
          color: filled ? colors.surface : Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled
                ? () {
                    HapticFeedback.selectionClick();
                    onTap();
                  }
                : null,
            child: Center(
              child: DefaultTextStyle.merge(
                style: NexoTypography.pinDigit.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w500,
                  color: colors.textPrimary,
                ),
                child: IconTheme.merge(
                  data: IconThemeData(
                    color: accent ? colors.secondary : colors.textPrimary,
                    size: 30,
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
