# Circular Progress Slider

A premium, enterprise-grade circular input suite for Flutter. Built for modern applications, it delivers SaaS-grade visual experiences with high-performance rendering, advanced haptics, and intelligent animations.

## Features
- ✨ **Sophisticated Visuals** - Support for glassmorphism effects, neon gradients, and professional-grade custom thumb widgets.
- 🚀 **High-Performance Rendering** - Built with optimized CustomPainters and PathMetrics to maintain 60FPS even with complex glow effects.
- 🏗️ **Animation-Driven UX** - Clean separation of concerns with integrated AnimationControllers for smooth value transitions and interactive scaling.
- 🎨 **SaaS-Grade Customization** - Fully customizable properties that control every pixel, from dash patterns to glow width and interaction states.
- 📐 **Versatile Geometry** - Intelligent arc engine that handles full circles, semi-circles, or any custom gauge angle with ease.
- 🌐 **Multi-Platform** - Works flawlessly across Web, Mobile (iOS/Android), and Desktop with consistent rendering performance.

## Preview
![circular_progressbar.gif](assets/circular_progressbar.gif)

## Project Structure
```text
flutter_circular_progress_input_slider/
├── lib/
│   ├── flutter_circular_progress_input_slider.dart   # Public API & Exports
│   └── src/
│       ├── circular_slider.dart                     # Main Slider Component
│       ├── range_circular_slider.dart               # Range Selector
│       ├── segmented_circular_slider.dart           # Activity Ring Style
│       └── circular_slider_painter.dart             # Core Rendering Engine
├── example/                                         # Modern Dashboard Demo
├── test/                                            # Unit & Integration tests
├── pubspec.yaml
└── README.md
```

## Installation
Add to your pubspec.yaml:

```yaml
dependencies:
  flutter_circular_progress_input_slider:
    path: ./path_to_package # or your specific git/pub path
```

## Basic Usage
```dart
import 'package:flutter/material.dart';
import 'package:flutter_circular_progress_input_slider/flutter_circular_progress_input_slider.dart';

class SliderView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CircularSlider(
      value: 75.0,
      onChanged: (value) => print("Selection: $value"),
      glowColor: Colors.cyanAccent,
      gradient: SweepGradient(
        colors: [Colors.cyan, Colors.blue],
      ),
      child: Text("75%", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
    );
  }
}
```

## Core Components

### 🏗️ CircularSlider Suite
The primary input hub that manages single and multi-value selection. It tracks interaction, manages internal animations, and provides tactile haptic feedback. It supports various modes including Classic, Neon, and Gauge.

### 🎨 Custom UI Engine
A sophisticated configuration layer that allows you to control the visual identity of every component. Customize glow properties, staggered animation curves, and component spacing to match your application's design system.

### 🕒 Intelligent Animation Engine
A robust service layer that implements a multi-strategy approach for smooth interactions:
- **Primary**: High-speed value synchronization via AnimationControllers.
- **Feedback**: Integrated HapticFeedback for a premium tactile feel.
- **Failover**: Automatic boundary snapping and geographic coordinate verification for touch detection.

## Performance Tips
- **Staggered Rendering**: The painter uses optimized PathMetrics to maintain 60FPS even with thousands of dash segments.
- **Isolated Rebuilds**: Uses `AnimatedBuilder` and `AnimatedScale` to ensure interaction feedback (like thumb scaling) doesn't block the UI thread.

## 📜 License
MIT License

Copyright (c) 2026 Excelsior Technologies

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
