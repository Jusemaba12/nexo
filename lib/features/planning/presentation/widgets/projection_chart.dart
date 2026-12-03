import 'package:flutter/material.dart';
import 'package:nexo/features/planning/domain/entities/forecast.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/domain/money.dart';

/// Línea del saldo proyectado en el acento, con la de lo reservado
/// punteada en ámbar y la de cero. Con [lowestColor], un punto marca el
/// saldo más bajo. Es solo apoyo visual: las cifras están en el texto
/// (accesibilidad).
class ProjectionChart extends StatelessWidget {
  const ProjectionChart({
    super.key,
    required this.points,
    required this.reserved,
    required this.semanticLabel,
    this.height = 160,
    this.lowestColor,
  });

  final List<ForecastPoint> points;
  final Money reserved;
  final String semanticLabel;
  final double height;
  final Color? lowestColor;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _ChartPainter(
          points: points,
          reserved: reserved,
          colors: context.colors,
          lowestColor: lowestColor,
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
    required this.lowestColor,
  });

  final List<ForecastPoint> points;
  final Money reserved;
  final NexoColors colors;
  final Color? lowestColor;

  static const double _dash = 3;
  static const double _gap = 4;
  static const double _dot = 4;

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
    final Paint dashed = Paint()
      ..strokeWidth = 1
      ..color = colors.warning;
    for (double dx = 0; dx < size.width; dx += _dash + _gap) {
      canvas.drawLine(
        Offset(dx, y(reserved.minor)),
        Offset((dx + _dash).clamp(0, size.width), y(reserved.minor)),
        dashed,
      );
    }

    final Path line = Path()..moveTo(x(0), y(points.first.balance.minor));
    for (int i = 1; i < points.length; i++) {
      line.lineTo(x(i), y(points[i].balance.minor));
    }
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = colors.secondary,
    );
    final Color? dot = lowestColor;
    if (dot != null) {
      int lowest = 0;
      for (int i = 1; i < points.length; i++) {
        if (points[i].balance < points[lowest].balance) lowest = i;
      }
      canvas.drawCircle(
        Offset(x(lowest), y(points[lowest].balance.minor)),
        _dot,
        Paint()..color = dot,
      );
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.points != points ||
      old.reserved != reserved ||
      old.colors != colors ||
      old.lowestColor != lowestColor;
}
