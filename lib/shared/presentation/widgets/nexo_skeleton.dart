import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';

/// Carga con la forma real (NEXO 3): una lista agrupada de [rows] filas
/// grises con un brillo suave de 1,2 s, en vez de una rueda en el centro.
/// Se anuncia como «Cargando» y, si el sistema pide reducir el
/// movimiento, queda quieta.
class NexoSkeletonList extends StatefulWidget {
  const NexoSkeletonList({super.key, this.rows = 3});

  final int rows;

  @override
  State<NexoSkeletonList> createState() => _NexoSkeletonListState();
}

class _NexoSkeletonListState extends State<NexoSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shine = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _shine.stop();
    } else if (!_shine.isAnimating) {
      _shine.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.loading,
    liveRegion: true,
    child: ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _shine,
        builder: (BuildContext context, Widget? child) =>
            Opacity(opacity: 0.6 + 0.4 * _shine.value, child: child),
        child: NexoGroupedList(
          children: <Widget>[
            for (int i = 0; i < widget.rows; i++)
              _SkeletonRow(titleFactor: i.isEven ? 0.55 : 0.45),
          ],
        ),
      ),
    ),
  );
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow({required this.titleFactor});

  final double titleFactor;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    Widget bar({required double height, required Color color}) => Container(
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: NexoSizes.cardPadding,
        vertical: NexoSizes.gap + 2,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: NexoIconBox.size,
            height: NexoIconBox.size,
            decoration: BoxDecoration(
              color: colors.surfaceElevated,
              borderRadius: BorderRadius.circular(NexoSizes.radiusAvatar),
            ),
          ),
          const SizedBox(width: NexoSizes.gap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                FractionallySizedBox(
                  widthFactor: titleFactor,
                  child: bar(height: 12, color: colors.surfaceElevated),
                ),
                const SizedBox(height: 6),
                FractionallySizedBox(
                  widthFactor: titleFactor * 0.65,
                  child: bar(height: 10, color: colors.divider),
                ),
              ],
            ),
          ),
          const SizedBox(width: NexoSizes.gap),
          SizedBox(
            width: 60,
            child: bar(height: 12, color: colors.surfaceElevated),
          ),
        ],
      ),
    );
  }
}
