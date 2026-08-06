import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_circular_progress_input_slider/flutter_circular_progress_input_slider.dart';

enum SliderType { classic, neon, range, segmented, gauge, cyberpunk }

class SliderPlayground extends StatefulWidget {
  final SliderType type;
  final String title;

  const SliderPlayground({
    super.key,
    required this.type,
    required this.title,
  });

  @override
  State<SliderPlayground> createState() => _SliderPlaygroundState();
}

class _SliderPlaygroundState extends State<SliderPlayground> {
  double _value = 50.0;
  double _startValue = 20.0;
  double _endValue = 80.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(letterSpacing: 2, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: widget.type == SliderType.cyberpunk ? BoxDecoration(
          border: Border.all(color: Colors.cyanAccent.withOpacity(0.1), width: 2),
        ) : null,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildValueDisplay(),
              const SizedBox(height: 50),
              _buildSlider(),
              const SizedBox(height: 50),
              if (widget.type == SliderType.gauge || widget.type == SliderType.cyberpunk)
                TextButton.icon(
                  onPressed: () => setState(() => _value = 0),
                  icon: const Icon(Icons.refresh, color: Colors.cyanAccent),
                  label: const Text("RESET SYSTEM", style: TextStyle(color: Colors.cyanAccent)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildValueDisplay() {
    if (widget.type == SliderType.range) {
      return Text(
        "${_startValue.toInt()} - ${_endValue.toInt()}",
        style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: Colors.orange, letterSpacing: -2),
      );
    }
    
    Color textColor = Colors.white;
    if (widget.type == SliderType.cyberpunk) textColor = Colors.cyanAccent;
    if (widget.type == SliderType.neon) textColor = Colors.purpleAccent;

    return Column(
      children: [
        Text(
          "${_value.toInt()}",
          style: TextStyle(fontSize: 72, fontWeight: FontWeight.w900, color: textColor, letterSpacing: -4),
        ),
        Text(
          widget.type == SliderType.cyberpunk ? "D R O N E  L I N K" : "C A P A C I T Y",
          style: TextStyle(color: textColor.withOpacity(0.5), letterSpacing: 4, fontSize: 10),
        ),
      ],
    );
  }

  Widget _buildSlider() {
    switch (widget.type) {
      case SliderType.classic:
        return CircularSlider(
          value: _value,
          onChanged: (v) => setState(() => _value = v),
          size: 280,
          showTooltip: true,
        );
      case SliderType.neon:
        return CircularSlider(
          value: _value,
          size: 280,
          glowColor: Colors.purpleAccent,
          showTooltip: true,
          onChanged: (v) => setState(() => _value = v),
          gradient: const SweepGradient(
            colors: [Colors.purpleAccent, Colors.blueAccent, Colors.cyanAccent, Colors.purpleAccent],
          ),
        );
      case SliderType.range:
        return RangeCircularSlider(
          startValue: _startValue,
          endValue: _endValue,
          onChanged: (s, e) => setState(() {
            _startValue = s;
            _endValue = e;
          }),
          size: 280,
          progressColor: Colors.orange,
        );
      case SliderType.segmented:
        return Column(
          children: [
            SegmentedCircularSlider(
              value: _value,
              size: 280,
              segments: 30,
              segmentSpacing: 0.1,
              progressColor: Colors.greenAccent,
            ),
            const SizedBox(height: 30),
            Slider(
              value: _value,
              min: 0,
              max: 100,
              activeColor: Colors.greenAccent,
              onChanged: (v) => setState(() => _value = v),
            ),
          ],
        );
      case SliderType.gauge:
        return CircularSlider(
          value: _value,
          min: 0,
          max: 100,
          size: 280,
          startAngle: -math.pi * 1.25,
          endAngle: math.pi * 0.25,
          progressColor: Colors.pinkAccent,
          dashPattern: const [6, 3],
          showTooltip: true,
          onChanged: (v) => setState(() => _value = v),
        );
      case SliderType.cyberpunk:
        return CircularSlider(
          value: _value,
          size: 300,
          strokeWidth: 4,
          glowWidth: 20,
          glowColor: Colors.cyanAccent,
          dashPattern: const [2, 2],
          onChanged: (v) => setState(() => _value = v),
          thumbWidget: Container(
            decoration: const BoxDecoration(
              color: Colors.cyanAccent,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.cyanAccent, blurRadius: 15)],
            ),
            child: const Icon(Icons.airplanemode_active, size: 14, color: Colors.black),
          ),
          gradient: const SweepGradient(
            colors: [Colors.cyanAccent, Colors.transparent, Colors.cyanAccent],
          ),
          child: Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.cyanAccent.withOpacity(0.1)),
            ),
            child: const Center(
              child: Icon(Icons.radar, color: Colors.cyanAccent, size: 40),
            ),
          ),
        );
    }
  }
}
