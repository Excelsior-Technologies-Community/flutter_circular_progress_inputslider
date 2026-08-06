import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'circular_slider_painter.dart';

class RangeCircularSlider extends StatefulWidget {
  final double startValue;
  final double endValue;
  final double min;
  final double max;
  final Function(double start, double end)? onChanged;
  final double startAngle;
  final double endAngle;
  final Color trackColor;
  final Color progressColor;
  final Color thumbColor;
  final double strokeWidth;
  final double thumbRadius;
  final double size;
  final SweepGradient? gradient;
  final bool hapticFeedback;

  const RangeCircularSlider({
    super.key,
    required this.startValue,
    required this.endValue,
    required this.onChanged,
    this.min = 0.0,
    this.max = 100.0,
    this.startAngle = -math.pi / 2,
    this.endAngle = 3 * math.pi / 2,
    this.trackColor = const Color(0xFFEEEEEE),
    this.progressColor = Colors.blue,
    this.thumbColor = Colors.white,
    this.strokeWidth = 12.0,
    this.thumbRadius = 14.0,
    this.size = 200.0,
    this.gradient,
    this.hapticFeedback = true,
  });

  @override
  State<RangeCircularSlider> createState() => _RangeCircularSliderState();
}

class _RangeCircularSliderState extends State<RangeCircularSlider> {
  late double _startValue;
  late double _endValue;
  bool _isDraggingStart = false;
  bool _isDraggingEnd = false;

  @override
  void initState() {
    super.initState();
    _startValue = widget.startValue;
    _endValue = widget.endValue;
  }

  void _handleInteraction(Offset localPosition, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final dx = localPosition.dx - center.dx;
    final dy = localPosition.dy - center.dy;

    double angle = math.atan2(dy, dx);
    double relativeAngle = (angle - widget.startAngle) % (2 * math.pi);
    double totalSweep = (widget.endAngle - widget.startAngle) % (2 * math.pi);
    if (totalSweep == 0) totalSweep = 2 * math.pi;

    double percentage = relativeAngle / totalSweep;
    if (percentage > 1.0) {
      percentage = percentage > 1.1 ? 0.0 : 1.0;
    }

    double newValue = widget.min + (widget.max - widget.min) * percentage;
    newValue = newValue.clamp(widget.min, widget.max);

    if (!_isDraggingStart && !_isDraggingEnd) {
      // Determine which thumb is closer
      double distStart = (newValue - _startValue).abs();
      double distEnd = (newValue - _endValue).abs();
      if (distStart < distEnd) {
        _isDraggingStart = true;
      } else {
        _isDraggingEnd = true;
      }
    }

    if (_isDraggingStart) {
      if (newValue != _startValue && newValue < _endValue) {
        if (widget.hapticFeedback) HapticFeedback.selectionClick();
        setState(() => _startValue = newValue);
        widget.onChanged?.call(_startValue, _endValue);
      }
    } else if (_isDraggingEnd) {
      if (newValue != _endValue && newValue > _startValue) {
        if (widget.hapticFeedback) HapticFeedback.selectionClick();
        setState(() => _endValue = newValue);
        widget.onChanged?.call(_startValue, _endValue);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (details) {
        _isDraggingStart = false;
        _isDraggingEnd = false;
        _handleInteraction(details.localPosition, Size(widget.size, widget.size));
      },
      onPanUpdate: (details) => _handleInteraction(details.localPosition, Size(widget.size, widget.size)),
      child: CustomPaint(
        size: Size(widget.size, widget.size),
        painter: RangeCircularSliderPainter(
          startValue: _startValue,
          endValue: _endValue,
          min: widget.min,
          max: widget.max,
          startAngle: widget.startAngle,
          endAngle: widget.endAngle,
          trackColor: widget.trackColor,
          progressColor: widget.progressColor,
          thumbColor: widget.thumbColor,
          strokeWidth: widget.strokeWidth,
          thumbRadius: widget.thumbRadius,
          gradient: widget.gradient,
        ),
      ),
    );
  }
}

class RangeCircularSliderPainter extends CustomPainter {
  final double startValue;
  final double endValue;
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

  RangeCircularSliderPainter({
    required this.startValue,
    required this.endValue,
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
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - math.max(strokeWidth, thumbRadius);
    final rect = Rect.fromCircle(center: center, radius: radius);
    final totalSweepAngle = (endAngle - startAngle) % (2 * math.pi);

    // Track
    canvas.drawArc(rect, startAngle, totalSweepAngle == 0 ? 2 * math.pi : totalSweepAngle, false, 
      Paint()..color = trackColor..style = PaintingStyle.stroke..strokeWidth = strokeWidth..strokeCap = StrokeCap.round);

    // Progress
    final startPerc = (startValue - min) / (max - min);
    final endPerc = (endValue - min) / (max - min);
    final progressStartAngle = startAngle + totalSweepAngle * startPerc;
    final progressSweepAngle = totalSweepAngle * (endPerc - startPerc);

    final progressPaint = Paint()..style = PaintingStyle.stroke..strokeWidth = strokeWidth..strokeCap = StrokeCap.round;
    if (gradient != null) {
      progressPaint.shader = gradient!.createShader(rect);
    } else {
      progressPaint.color = progressColor;
    }
    canvas.drawArc(rect, progressStartAngle, progressSweepAngle, false, progressPaint);

    // Thumbs
    _drawThumb(canvas, center, radius, progressStartAngle);
    _drawThumb(canvas, center, radius, progressStartAngle + progressSweepAngle);
  }

  void _drawThumb(Canvas canvas, Offset center, double radius, double angle) {
    final thumbCenter = Offset(center.dx + radius * math.cos(angle), center.dy + radius * math.sin(angle));
    canvas.drawCircle(thumbCenter, thumbRadius + 2, Paint()..color = Colors.black12..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    canvas.drawCircle(thumbCenter, thumbRadius, Paint()..color = thumbColor);
    canvas.drawCircle(thumbCenter, thumbRadius * 0.4, Paint()..color = progressColor.withOpacity(0.3));
  }

  @override
  bool shouldRepaint(RangeCircularSliderPainter old) => true;
}
