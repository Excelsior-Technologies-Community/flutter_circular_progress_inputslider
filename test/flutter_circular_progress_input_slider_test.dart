import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_circular_progress_input_slider/flutter_circular_progress_input_slider.dart';

void main() {
  testWidgets('CircularSlider renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CircularSlider(
            value: 50,
            onChanged: (_) {},
          ),
        ),
      ),
    );

    expect(find.byType(CircularSlider), findsOneWidget);
  });

  testWidgets('CircularSlider interaction updates value', (WidgetTester tester) async {
    double value = 0.0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: CircularSlider(
              value: value,
              min: 0,
              max: 100,
              size: 200,
              onChanged: (newValue) {
                value = newValue;
              },
            ),
          ),
        ),
      ),
    );

    final slider = find.byType(CircularSlider);
    final center = tester.getCenter(slider);
    
    // Tap at the right side (90 degrees clockwise from top)
    // startAngle is -pi/2. 90 deg clockwise is 0 rad.
    // Percentage = (0 - (-pi/2)) / (2*pi) = (pi/2) / (2*pi) = 0.25
    await tester.tapAt(Offset(center.dx + 50, center.dy));
    await tester.pump();

    expect(value, closeTo(25.0, 0.1));
  });

  testWidgets('CircularSlider with steps snaps correctly', (WidgetTester tester) async {
    double value = 0.0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: CircularSlider(
              value: value,
              min: 0,
              max: 100,
              steps: 10,
              size: 200,
              onChanged: (newValue) {
                value = newValue;
              },
            ),
          ),
        ),
      ),
    );

    final slider = find.byType(CircularSlider);
    final center = tester.getCenter(slider);
    
    // Tap near 25% (should snap to 20 or 30)
    // Let's tap a bit off 25.0, say at 27% equivalent position
    // Percentage 0.27 -> angle = -pi/2 + 0.27 * 2*pi
    double targetAngle = -math.pi / 2 + 0.27 * 2 * math.pi;
    double dx = 50 * math.cos(targetAngle);
    double dy = 50 * math.sin(targetAngle);

    await tester.tapAt(Offset(center.dx + dx, center.dy + dy));
    await tester.pump();

    // 0.27 * 100 = 27. Should snap to 30.
    expect(value, 30.0);
  });

  testWidgets('RangeCircularSlider renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RangeCircularSlider(
            startValue: 20,
            endValue: 80,
            onChanged: (s, e) {},
          ),
        ),
      ),
    );

    expect(find.byType(RangeCircularSlider), findsOneWidget);
  });

  testWidgets('SegmentedCircularSlider renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SegmentedCircularSlider(
            value: 50,
            segments: 10,
          ),
        ),
      ),
    );

    expect(find.byType(SegmentedCircularSlider), findsOneWidget);
  });
}
