import 'dart:math' as math;

import 'package:bible_reading_app/core/theme/app_theme.dart';
import 'package:bible_reading_app/features/book_journey/widgets/firefly_seed.dart';
import 'package:flutter/material.dart';

/// 반딧불 점들을 그린다.
class JourneyFireflyPainter extends CustomPainter {
  JourneyFireflyPainter({
    required this.progress,
    required this.seeds,
  });

  final double progress;
  final List<FireflySeed> seeds;

  @override
  void paint(Canvas canvas, Size size) {
    for (final seed in seeds) {
      final t = (progress * seed.speed + seed.phase) % 1.0;
      final dx = math.sin(t * math.pi * 2) * 18;
      final dy = math.cos(t * math.pi * 2) * 12;
      final opacity = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(t * math.pi * 4));
      final paint = Paint()
        ..color = JourneyColors.firefly.withValues(alpha: opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

      canvas.drawCircle(
        Offset(seed.x * size.width + dx, seed.y * size.height * 0.7 + dy),
        seed.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant JourneyFireflyPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
