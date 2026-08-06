import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'circular_slider_painter.dart';

class CircularSlider extends StatefulWidget {
  final double value;
  final double min;
  final double max;
  final ValueChanged<double>? onChanged;
  final double startAngle;
  final double endAngle;
  final Color trackColor;
  final Color progressColor;
  final Color thumbColor;
  final double strokeWidth;
  final double thumbRadius;
  final double size;
  final SweepGradient? gradient;
  final Widget? child;
  final int? steps;
  final bool hapticFeedback;
  final StrokeCap strokeCap;
  final Duration animationDuration;
  final Color? glowColor;
  final double glowWidth;

  /// New Ultra UI Properties
  final Widget? thumbWidget;
  final bool showTooltip;
  final List<double>? dashPattern;
  final TextStyle? tooltipTextStyle;

  const CircularSlider({
    super.key,
    required this.value,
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
    this.child,
    this.steps,
    this.hapticFeedback = true,
    this.strokeCap = StrokeCap.round,
    this.animationDuration = const Duration(milliseconds: 200),
    this.glowColor,
    this.glowWidth = 12.0,
    this.thumbWidget,
    this.showTooltip = false,
    this.dashPattern,
    this.tooltipTextStyle,
  });

  @override
  State<CircularSlider> createState() => _CircularSliderState();
}

class _CircularSliderState extends State<CircularSlider> with TickerProviderStateMixin {
  late AnimationController _valueController;
  late Animation<double> _valueAnimation;
  
  late AnimationController _thumbScaleController;
  late Animation<double> _thumbScaleAnimation;

  late double _internalValue;
  bool _isInteracting = false;

  @override
  void initState() {
    super.initState();
    _internalValue = widget.value;
    
    _valueController = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );
    
    _valueAnimation = Tween<double>(begin: _internalValue, end: _internalValue).animate(_valueController)
      ..addListener(() {
        setState(() {
          _internalValue = _valueAnimation.value;
        });
      });

    _thumbScaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    
    _thumbScaleAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _thumbScaleController, curve: Curves.easeOut),
    );
  }

  @override
  void didUpdateWidget(CircularSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !_isInteracting) {
      _animateToValue(widget.value);
    }
  }

  @override
  void dispose() {
    _valueController.dispose();
    _thumbScaleController.dispose();
    super.dispose();
  }

  void _animateToValue(double target) {
    _valueAnimation = Tween<double>(
      begin: _internalValue,
      end: target,
    ).animate(CurvedAnimation(parent: _valueController, curve: Curves.easeOutCirc));
    
    _valueController.forward(from: 0.0);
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
      if (percentage > 1.0 + ((2 * math.pi / totalSweep) - 1.0) / 2) {
        percentage = 0.0;
      } else {
        percentage = 1.0;
      }
    }

    double newValue = widget.min + (widget.max - widget.min) * percentage;
    
    if (widget.steps != null) {
      final stepSize = (widget.max - widget.min) / widget.steps!;
      newValue = (newValue / stepSize).round() * stepSize;
    }
    
    newValue = newValue.clamp(widget.min, widget.max);
    
    if (newValue != _internalValue && widget.onChanged != null) {
      if (widget.hapticFeedback) {
        HapticFeedback.selectionClick();
      }
      
      setState(() {
        _internalValue = newValue;
      });
      widget.onChanged!(newValue);
    }
  }

  Offset _getThumbPosition(double value, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - math.max(widget.strokeWidth, widget.thumbRadius * 2);
    
    final totalSweepAngle = (widget.endAngle - widget.startAngle) % (2 * math.pi);
    final percentage = (value - widget.min) / (widget.max - widget.min);
    final thumbAngle = widget.startAngle + (totalSweepAngle == 0 ? 2 * math.pi : totalSweepAngle) * percentage;

    return Offset(
      center.dx + radius * math.cos(thumbAngle),
      center.dy + radius * math.sin(thumbAngle),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = Size(widget.size, widget.size);
    final thumbPos = _getThumbPosition(_internalValue, size);

    return Semantics(
      label: 'Circular Slider',
      value: _internalValue.toStringAsFixed(1),
      slider: true,
      child: Container(
        width: widget.size,
        height: widget.size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            GestureDetector(
              onPanStart: (_) {
                setState(() => _isInteracting = true);
                _thumbScaleController.forward();
              },
              onPanUpdate: (details) => _handleInteraction(details.localPosition, size),
              onPanEnd: (_) {
                setState(() => _isInteracting = false);
                _thumbScaleController.reverse();
              },
              onPanCancel: () {
                setState(() => _isInteracting = false);
                _thumbScaleController.reverse();
              },
              onTapDown: (details) {
                setState(() => _isInteracting = true);
                _thumbScaleController.forward();
                _handleInteraction(details.localPosition, size);
              },
              onTapUp: (_) {
                setState(() => _isInteracting = false);
                _thumbScaleController.reverse();
              },
              child: AnimatedBuilder(
                animation: _thumbScaleAnimation,
                builder: (context, child) {
                  return CustomPaint(
                    size: size,
                    painter: CircularSliderPainter(
                      value: _internalValue,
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
                      strokeCap: widget.strokeCap,
                      thumbScale: _thumbScaleAnimation.value,
                      glowColor: widget.glowColor ?? widget.progressColor,
                      glowWidth: widget.glowWidth,
                      dashPattern: widget.dashPattern,
                      showThumb: widget.thumbWidget == null,
                    ),
                  );
                },
              ),
            ),
            if (widget.child != null) 
              IgnorePointer(child: widget.child!),
            if (widget.thumbWidget != null)
              Positioned(
                left: thumbPos.dx - widget.thumbRadius,
                top: thumbPos.dy - widget.thumbRadius,
                child: IgnorePointer(
                  child: AnimatedScale(
                    scale: _isInteracting ? 1.2 : 1.0,
                    duration: const Duration(milliseconds: 100),
                    child: Container(
                      width: widget.thumbRadius * 2,
                      height: widget.thumbRadius * 2,
                      child: widget.thumbWidget,
                    ),
                  ),
                ),
              ),
            if (widget.showTooltip && _isInteracting)
              Positioned(
                left: thumbPos.dx - 30,
                top: thumbPos.dy - 60,
                child: Material(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Text(
                      _internalValue.toStringAsFixed(1),
                      style: widget.tooltipTextStyle ?? const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
