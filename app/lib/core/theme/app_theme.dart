import 'package:flutter/material.dart';

/// 낮(옥색 강물) / 밤(노을빛 강물) 테마 토큰.
abstract final class JourneyColors {
  static const Color daySkyTop = Color(0xFFB8E8F5);
  static const Color daySkyBottom = Color(0xFF7EC8B8);
  static const Color dayRiver = Color(0xFF4DB6AC);
  static const Color dayRiverDeep = Color(0xFF2A9D8F);
  static const Color dayMountain = Color(0xFF5B8A72);
  static const Color dayMountainFar = Color(0xFF8BB5A0);

  static const Color nightSkyTop = Color(0xFF1A1A2E);
  static const Color nightSkyBottom = Color(0xFF4A3060);
  static const Color nightRiver = Color(0xFFC45C26);
  static const Color nightRiverDeep = Color(0xFF8B3A1F);
  static const Color nightMountain = Color(0xFF2D2A3E);
  static const Color nightMountainFar = Color(0xFF3D3550);

  static const Color stone = Color(0xFF8B7355);
  static const Color stoneHighlight = Color(0xFFA89070);
  static const Color stoneShadow = Color(0xFF5C4A35);
  static const Color goldBorder = Color(0xFFE8B923);
  static const Color footprint = Color(0xFF5C4A35);
  static const Color firefly = Color(0xFFE8F5A0);
}

abstract final class AppTheme {
  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: JourneyColors.dayRiver,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: JourneyColors.daySkyBottom,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Color(0xFF1A3A32),
      ),
    );
  }

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: JourneyColors.nightRiver,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: JourneyColors.nightSkyTop,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Color(0xFFF5E6D3),
      ),
    );
  }
}
