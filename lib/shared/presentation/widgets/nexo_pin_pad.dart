import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';

/// Puntos del PIN (pantalla 1 del Figma): rellenos y separados; los
/// [filled] primeros en el color del texto y los demás en gris (#7C7C7C en
/// oscuro). Con [error] se pintan del color de error.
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

  /// Figma: puntos de unos 14 con 62 entre centros.
  static const double _dot = 14;
  static const double _gap = 48;

  /// Gris de los puntos vacíos entre el fondo y el texto secundario.
  static const double _emptyMix = 0.55;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final Color color = error ? colors.error : colors.textPrimary;
    final Color empty = Color.lerp(
      colors.background,
      colors.textSecondary,
      _emptyMix,
    )!;
    return Semantics(
      label: label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (int i = 0; i < length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                margin: const EdgeInsets.symmetric(horizontal: _gap / 2),
                width: _dot,
                height: _dot,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < filled || error ? color : empty,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Teclado numérico del PIN: tres columnas, el 0 abajo en el centro, borrar
/// a la izquierda y, si hay [onBiometrics], la huella o el rostro a la
/// derecha (como el Figma).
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

  @override
  Widget build(BuildContext context) {
    Widget digit(String value) => _PadKey(
      label: value,
      enabled: enabled,
      onTap: () => onDigit(value),
      child: Text(value),
    );
    final Widget biometrics = switch ((onBiometrics, biometricsIcon)) {
      (final VoidCallback onTap?, final Widget icon?) => _PadKey(
        label: biometricsLabel ?? '',
        enabled: enabled,
        onTap: onTap,
        child: icon,
      ),
      _ => const SizedBox.square(dimension: _PadKey.size),
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (final List<String> row in <List<String>>[
          <String>['1', '2', '3'],
          <String>['4', '5', '6'],
          <String>['7', '8', '9'],
        ])
          _row(<Widget>[for (final String value in row) digit(value)]),
        _row(<Widget>[
          _PadKey(
            label: deleteLabel,
            enabled: enabled,
            onTap: onDelete,
            child: const Icon(FeatherIcons.delete, size: NexoSizes.icon),
          ),
          digit('0'),
          biometrics,
        ]),
      ],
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
  });

  static const double size = 72;

  final String label;
  final bool enabled;
  final VoidCallback onTap;
  final Widget child;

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
          color: Colors.transparent,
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
                  color: colors.textPrimary,
                ),
                child: IconTheme.merge(
                  data: IconThemeData(color: colors.textPrimary),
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
