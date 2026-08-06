import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_circular_progress_input_slider/flutter_circular_progress_input_slider.dart';
import 'slider_playground.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _bgController;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Animated Background
          AnimatedBuilder(
            animation: _bgController,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF0F172A),
                      Color.lerp(const Color(0xFF1E293B), const Color(0xFF334155), _bgController.value)!,
                      const Color(0xFF0F172A),
                    ],
                  ),
                ),
              );
            },
          ),
          
          // Content
          CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 200,
                floating: false,
                pinned: true,
                backgroundColor: Colors.transparent,
                flexibleSpace: FlexibleSpaceBar(
                  centerTitle: true,
                  title: const Text(
                    'CIRCULAR PROGRESS SLIDER',
                    style: TextStyle(
                      letterSpacing: 2,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  background: Center(
                    child: Opacity(
                      opacity: 0.2,
                      child: Icon(Icons.blur_circular, size: 150, color: Colors.blue.withOpacity(0.5)),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverGrid.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 20,
                  crossAxisSpacing: 20,
                  children: [
                    _buildGlassCard(context, 'CLASSIC', 'Base interaction', Colors.blue, SliderType.classic, 
                      const CircularSlider(value: 70, onChanged: null, size: 60, strokeWidth: 4, thumbRadius: 6, glowWidth: 0)),
                    
                    _buildGlassCard(context, 'NEON', 'Cyberpunk glow', Colors.cyanAccent, SliderType.neon,
                      CircularSlider(value: 60, onChanged: null, size: 60, strokeWidth: 4, thumbRadius: 6, glowColor: Colors.cyanAccent,
                        gradient: const SweepGradient(colors: [Colors.cyanAccent, Colors.blueAccent, Colors.cyanAccent]))),
                    
                    _buildGlassCard(context, 'RANGE', 'Dual thumb', Colors.orange, SliderType.range,
                      const RangeCircularSlider(startValue: 20, endValue: 80, onChanged: null, size: 60, strokeWidth: 4, thumbRadius: 6)),
                    
                    _buildGlassCard(context, 'SEGMENTED', 'Discrete blocks', Colors.green, SliderType.segmented,
                      const SegmentedCircularSlider(value: 65, segments: 12, size: 60, strokeWidth: 6, progressColor: Colors.green)),
                    
                    _buildGlassCard(context, 'DASHED', 'Pro dashboard', Colors.pinkAccent, SliderType.gauge,
                      CircularSlider(value: 50, onChanged: null, size: 60, strokeWidth: 4, thumbRadius: 6, startAngle: -math.pi * 1.25, endAngle: math.pi * 0.25,
                        progressColor: Colors.pinkAccent, dashPattern: const [4, 4])),

                    _buildGlassCard(context, 'CYBER', 'Neural link', Colors.cyanAccent, SliderType.cyberpunk,
                      CircularSlider(value: 40, onChanged: null, size: 60, strokeWidth: 2, thumbRadius: 4, glowColor: Colors.cyanAccent,
                        dashPattern: const [1, 1], gradient: const SweepGradient(colors: [Colors.cyanAccent, Colors.transparent, Colors.cyanAccent]))),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGlassCard(BuildContext context, String title, String subtitle, Color color, SliderType type, Widget preview) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => SliderPlayground(type: type, title: title)));
              },
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(child: Center(child: preview)),
                    const SizedBox(height: 12),
                    Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                    Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 10), textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
