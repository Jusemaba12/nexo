import 'package:flutter/material.dart';
import 'package:nexo/features/planning/domain/entities/forecast.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/domain/money.dart';

/// Línea del saldo proyectado con la línea de lo reservado y la de cero. Es
/// solo apoyo visual: las cifras están en el texto (accesibilidad).
class ProjectionChart extends StatelessWidget {
  const ProjectionChart({
    super.key,
    required this.points,
    required this.reserved,
    required this.semanticLabel,
  });

  final List<ForecastPoint> points;
  final Money reserved;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    child: SizedBox(
      height: 160,
      width: double.infinity,
      child: CustomPaint(
        painter: _ChartPainter(
          points: points,
          reserved: reserved,
          colors: context.colors,
        ),
      ),
    ),
  );
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.points,
    required this.reserved,
    required this.colors,
  });

  final List<ForecastPoint> points;
  final Money reserved;
  final NexoColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final List<int> values = <int>[
      for (final ForecastPoint p in points) p.balance.minor,
      reserved.minor,
      0,
    ];
    final int max = values.reduce((int a, int b) => a > b ? a : b);
    final int min = values.reduce((int a, int b) => a < b ? a : b);
    final double range = (max - min).toDouble() == 0
        ? 1
        : (max - min).toDouble();
    double y(int value) => size.height - (value - min) / range * size.height;
    double x(int index) => index / (points.length - 1) * size.width;

    final Paint guide = Paint()
      ..strokeWidth = 1
      ..color = colors.textSecondary.withValues(alpha: 0.4);
    canvas.drawLine(Offset(0, y(0)), Offset(size.width, y(0)), guide);
    canvas.drawLine(
      Offset(0, y(reserved.minor)),
      Offset(size.width, y(reserved.minor)),
      guide..color = colors.warning.withValues(alpha: 0.6),
    );

    final Path line = Path()..moveTo(x(0), y(points.first.balance.minor));
    for (int i = 1; i < points.length; i++) {
      line.lineTo(x(i), y(points[i].balance.minor));
    }
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = colors.primary,
    );
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.points != points || old.reserved != reserved || old.colors != colors;
}
