import 'package:bible_reading_app/features/book_journey/widgets/journey_mountain_painter.dart';
import 'package:flutter/material.dart';

/// 위쪽 먼 산 실루엣.
class JourneyMountainBackdrop extends StatelessWidget {
  const JourneyMountainBackdrop({super.key, required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: JourneyMountainPainter(isDark: isDark),
      size: Size.infinite,
    );
  }
}
