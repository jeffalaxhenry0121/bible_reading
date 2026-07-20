import 'package:bible_reading_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// 강물·하늘 그라데이션 배경 (낮/밤).
class JourneyRiverBackground extends StatelessWidget {
  const JourneyRiverBackground({super.key, required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final skyTop = isDark ? JourneyColors.nightSkyTop : JourneyColors.daySkyTop;
    final skyBottom =
        isDark ? JourneyColors.nightSkyBottom : JourneyColors.daySkyBottom;
    final river =
        isDark ? JourneyColors.nightRiver : JourneyColors.dayRiver;
    final riverDeep =
        isDark ? JourneyColors.nightRiverDeep : JourneyColors.dayRiverDeep;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            skyTop,
            skyBottom,
            river,
            riverDeep,
          ],
          stops: const [0.0, 0.35, 0.65, 1.0],
        ),
      ),
      child: const SizedBox.expand(),
    );
  }
}
