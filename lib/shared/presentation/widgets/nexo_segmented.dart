import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';

/// Una opción de [NexoSegmented].
@immutable
class NexoSegment<T> {
  const NexoSegment({required this.value, required this.label});

  final T value;
  final String label;
}

/// Control segmentado (NEXO 3): sirve para cambiar de vista (Gasto o
/// Ingreso, Mes o Año). Para filtrar o elegir se usa la píldora.
/// La opción elegida va en relieve sobre la superficie de control.
class NexoSegmented<T> extends StatelessWidget {
  const NexoSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.dense = false,
  });

  final List<NexoSegment<T>> segments;

  /// Letra más pequeña, para cuatro opciones o más.
  final bool dense;
  final T selected;
  final ValueChanged<T> onChanged;

  static const double height = 40;
  static const double _inset = 4;
  static const double _innerRadius = 10;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return Container(
      height: height,
      padding: const EdgeInsets.all(_inset),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: BorderRadius.circular(NexoSizes.radiusList),
      ),
      child: Row(
        children: <Widget>[
          for (final (int i, NexoSegment<T> segment)
              in segments.indexed) ...<Widget>[
            if (i > 0) const SizedBox(width: _inset),
            Expanded(
              child: _Segment(
                label: segment.label,
                dense: dense,
                selected: segment.value == selected,
                onTap: () => onChanged(segment.value),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.dense,
  });

  final String label;
  final bool dense;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final BorderRadius radius = BorderRadius.circular(
      NexoSegmented._innerRadius,
    );
    return Semantics(
      selected: selected,
      button: true,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected ? colors.controlSelected : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: selected ? null : onTap,
          borderRadius: radius,
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: NexoTypography.label.copyWith(
                fontSize: dense ? 12 : 13,
                color: selected ? colors.textPrimary : colors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
