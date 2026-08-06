import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';

class CircularSliderPainter extends CustomPainter {
  final double value;
  final double min;
  final double max;
  final double startAngle;
  final double endAngle;
  final Color trackColor;
  final Color progressColor;
  final Color thumbColor;
  final double strokeWidth;
  final double thumbRadius;
  final SweepGradient? gradient;
  final bool showThumb;
  final StrokeCap strokeCap;
  final double thumbScale;
  final Color? glowColor;
  final double glowWidth;
  
  /// New for Ultra UI
  final List<double>? dashPattern;

  CircularSliderPainter({
    required this.value,
    required this.min,
    required this.max,
    required this.startAngle,
    required this.endAngle,
    required this.trackColor,
    required this.progressColor,
    required this.thumbColor,
    required this.strokeWidth,
    required this.thumbRadius,
    this.gradient,
    this.showThumb = true,
    this.strokeCap = StrokeCap.round,
    this.thumbScale = 1.0,
    this.glowColor,
    this.glowWidth = 10.0,
    this.dashPattern,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - math.max(strokeWidth, thumbRadius * 2);

    final rect = Rect.fromCircle(center: center, radius: radius);
    final totalSweepAngle = _normalizeAngle(endAngle - startAngle);

    // Draw track
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = dashPattern == null ? strokeCap : StrokeCap.butt;

    if (dashPattern != null) {
      _drawDashedArc(canvas, rect, startAngle, totalSweepAngle, trackPaint, dashPattern!);
    } else {
      canvas.drawArc(rect, startAngle, totalSweepAngle, false, trackPaint);
    }

    // Draw progress
    final percentage = (value - min) / (max - min);
    final sweepAngle = totalSweepAngle * percentage;

    if (glowColor != null && glowColor != Colors.transparent && sweepAngle > 0) {
      final glowPaint = Paint()
        ..color = glowColor!.withOpacity(0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth + glowWidth
        ..strokeCap = dashPattern == null ? strokeCap : StrokeCap.butt
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, glowWidth / 2);
      
      if (dashPattern != null) {
        _drawDashedArc(canvas, rect, startAngle, sweepAngle, glowPaint, dashPattern!);
      } else {
        canvas.drawArc(rect, startAngle, sweepAngle, false, glowPaint);
      }
    }

    final progressPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = dashPattern == null ? strokeCap : StrokeCap.butt;

    if (gradient != null) {
      progressPaint.shader = gradient!.createShader(rect);
    } else {
      progressPaint.color = progressColor;
    }

    if (dashPattern != null) {
      _drawDashedArc(canvas, rect, startAngle, sweepAngle, progressPaint, dashPattern!);
    } else {
      canvas.drawArc(rect, startAngle, sweepAngle, false, progressPaint);
    }

    // Draw thumb
    if (showThumb) {
      final animatedThumbRadius = thumbRadius * thumbScale;
      final thumbAngle = startAngle + sweepAngle;
      final thumbCenter = Offset(
        center.dx + radius * math.cos(thumbAngle),
        center.dy + radius * math.sin(thumbAngle),
      );

      final shadowPaint1 = Paint()
        ..color = Colors.black.withOpacity(0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      
      canvas.drawCircle(thumbCenter, animatedThumbRadius + 4, shadowPaint1);

      final thumbPaint = Paint()
        ..color = thumbColor
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(thumbCenter, animatedThumbRadius, thumbPaint);
      
      final innerDetailPaint = Paint()
        ..color = (gradient?.colors.first ?? progressColor).withOpacity(0.3)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(thumbCenter, animatedThumbRadius * 0.5, innerDetailPaint);
    }
  }

  void _drawDashedArc(Canvas canvas, Rect rect, double startAngle, double sweepAngle, Paint paint, List<double> dashPattern) {
    final Path path = Path()..addArc(rect, startAngle, sweepAngle);
    final Path dashedPath = _dashPath(path, dashPattern);
    canvas.drawPath(dashedPath, paint);
  }

  Path _dashPath(Path source, List<double> dashPattern) {
    final Path dest = Path();
    for (final PathMetric metric in source.computeMetrics()) {
      double distance = 0.0;
      bool draw = true;
      int i = 0;
      while (distance < metric.length) {
        final double len = dashPattern[i];
        if (draw) {
          dest.addPath(metric.extractPath(distance, distance + len), Offset.zero);
        }
        distance += len;
        draw = !draw;
        i = (i + 1) % dashPattern.length;
      }
    }
    return dest;
  }

  double _normalizeAngle(double angle) {
    if (angle <= 0) angle += 2 * math.pi;
    return angle;
  }

  @override
  bool shouldRepaint(covariant CircularSliderPainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.min != min ||
        oldDelegate.max != max ||
        oldDelegate.startAngle != startAngle ||
        oldDelegate.endAngle != endAngle ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.thumbColor != thumbColor ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.thumbRadius != thumbRadius ||
        oldDelegate.gradient != gradient ||
        oldDelegate.showThumb != showThumb ||
        oldDelegate.strokeCap != strokeCap ||
        oldDelegate.thumbScale != thumbScale ||
        oldDelegate.glowColor != glowColor ||
        oldDelegate.glowWidth != glowWidth ||
        oldDelegate.dashPattern != dashPattern;
  }
}
