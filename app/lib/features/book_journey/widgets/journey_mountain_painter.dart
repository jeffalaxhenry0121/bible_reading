import 'package:bible_reading_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// 위쪽 먼 산 실루엣을 그리는 페인터.
class JourneyMountainPainter extends CustomPainter {
  JourneyMountainPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final far = Paint()
      ..color = isDark
          ? JourneyColors.nightMountainFar
          : JourneyColors.dayMountainFar;
    final near = Paint()
      ..color =
          isDark ? JourneyColors.nightMountain : JourneyColors.dayMountain;

    final farPath = Path()
      ..moveTo(0, size.height * 0.22)
      ..lineTo(size.width * 0.18, size.height * 0.08)
      ..lineTo(size.width * 0.35, size.height * 0.18)
      ..lineTo(size.width * 0.55, size.height * 0.05)
      ..lineTo(size.width * 0.75, size.height * 0.16)
      ..lineTo(size.width, size.height * 0.1)
      ..lineTo(size.width, 0)
      ..lineTo(0, 0)
      ..close();

    final nearPath = Path()
      ..moveTo(0, size.height * 0.28)
      ..lineTo(size.width * 0.25, size.height * 0.14)
      ..lineTo(size.width * 0.45, size.height * 0.24)
      ..lineTo(size.width * 0.7, size.height * 0.12)
      ..lineTo(size.width, size.height * 0.22)
      ..lineTo(size.width, size.height * 0.35)
      ..lineTo(0, size.height * 0.35)
      ..close();

    canvas.drawPath(farPath, far);
    canvas.drawPath(nearPath, near);
  }

  @override
  bool shouldRepaint(covariant JourneyMountainPainter oldDelegate) {
    return oldDelegate.isDark != isDark;
  }
}
