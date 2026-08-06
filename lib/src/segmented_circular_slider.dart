import 'dart:math' as math;
import 'package:flutter/material.dart';

class SegmentedCircularSlider extends StatelessWidget {
  final double value;
  final double min;
  final double max;
  final int segments;
  final double segmentSpacing;
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;
  final double size;

  const SegmentedCircularSlider({
    super.key,
    required this.value,
    this.min = 0.0,
    this.max = 100.0,
    this.segments = 20,
    this.segmentSpacing = 0.05,
    this.trackColor = const Color(0xFFEEEEEE),
    this.progressColor = Colors.blue,
    this.strokeWidth = 12.0,
    this.size = 200.0,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: SegmentedCircularSliderPainter(
        value: value,
        min: min,
        max: max,
        segments: segments,
        segmentSpacing: segmentSpacing,
        trackColor: trackColor,
        progressColor: progressColor,
        strokeWidth: strokeWidth,
      ),
    );
  }
}

class SegmentedCircularSliderPainter extends CustomPainter {
  final double value;
  final double min;
  final double max;
  final int segments;
  final double segmentSpacing;
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;

  SegmentedCircularSliderPainter({
    required this.value,
    required this.min,
    required this.max,
    required this.segments,
    required this.segmentSpacing,
    required this.trackColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - strokeWidth;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final totalPercentage = (value - min) / (max - min);
    final filledSegments = (totalPercentage * segments).floor();
    
    final segmentArcLength = (2 * math.pi) / segments;
    final spacingArcLength = segmentArcLength * segmentSpacing;
    final activeArcLength = segmentArcLength - spacingArcLength;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < segments; i++) {
      final startAngle = -math.pi / 2 + i * segmentArcLength + spacingArcLength / 2;
      paint.color = i < filledSegments ? progressColor : trackColor;
      
      // For the partially filled segment
      if (i == filledSegments && totalPercentage * segments > filledSegments) {
        final partial = (totalPercentage * segments) - filledSegments;
        // Draw track background first
        canvas.drawArc(rect, startAngle, activeArcLength, false, paint..color = trackColor);
        // Draw partial progress
        canvas.drawArc(rect, startAngle, activeArcLength * partial, false, paint..color = progressColor);
      } else {
        canvas.drawArc(rect, startAngle, activeArcLength, false, paint);
      }
    }
  }

  @override
  bool shouldRepaint(SegmentedCircularSliderPainter old) => true;
}
