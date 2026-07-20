import 'dart:math' as math;

import 'package:bible_reading_app/features/book_journey/widgets/firefly_seed.dart';
import 'package:bible_reading_app/features/book_journey/widgets/journey_firefly_painter.dart';
import 'package:flutter/material.dart';

/// 다크모드에서만 보이는 반딧불.
class JourneyFireflies extends StatefulWidget {
  const JourneyFireflies({super.key});

  @override
  State<JourneyFireflies> createState() => _JourneyFirefliesState();
}

class _JourneyFirefliesState extends State<JourneyFireflies>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<FireflySeed> _seeds;

  @override
  void initState() {
    super.initState();
    final random = math.Random(42);
    _seeds = List.generate(14, (i) {
      return FireflySeed(
        x: random.nextDouble(),
        y: random.nextDouble(),
        phase: random.nextDouble(),
        speed: 0.4 + random.nextDouble() * 0.8,
        size: 3 + random.nextDouble() * 3,
      );
    });
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: JourneyFireflyPainter(
              progress: _controller.value,
              seeds: _seeds,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}
