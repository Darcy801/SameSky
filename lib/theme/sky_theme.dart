import 'package:flutter/material.dart';

import '../models/sky_entry.dart';

class SkyColors {
  const SkyColors._();

  static const ink = Color(0xFF2F4E6E);
  static const inkSoft = Color(0xFF71889E);
  static const inkFaint = Color(0xFF9FB1C1);
  static const line = Color(0xFFE7EDF3);
  static const page = Color(0xFFFBF9F7);
  static const cream = Color(0xFFFFFBF5);
  static const blue = Color(0xFFDBEDFB);
  static const pink = Color(0xFFFBE1EB);
  static const blueDeep = Color(0xFF7FB4DC);
  static const pinkDeep = Color(0xFFE3A2B9);
  static const hairline = Color(0x14203C5A);

  static const double radius = 18;

  static const pagePadding = EdgeInsets.fromLTRB(20, 6, 20, 28);
}

const Color kNight = Color(0xFF17243C);

Color moodColor(Mood mood) {
  switch (mood) {
    case Mood.sunny:
      return const Color(0xFFF2B04A);
    case Mood.cloudy:
      return const Color(0xFF8FA6B8);
    case Mood.rainy:
      return const Color(0xFF5D90BE);
    case Mood.thunder:
      return const Color(0xFF6F74A8);
    case Mood.snowy:
      return const Color(0xFF9FC4D8);
  }
}

IconData moodIcon(Mood mood) {
  switch (mood) {
    case Mood.sunny:
      return Icons.wb_sunny_rounded;
    case Mood.cloudy:
      return Icons.cloud_rounded;
    case Mood.rainy:
      return Icons.water_drop_rounded;
    case Mood.thunder:
      return Icons.flash_on_rounded;
    case Mood.snowy:
      return Icons.ac_unit_rounded;
  }
}

const Map<Mood, List<Color>> _dayGradients = {
  Mood.sunny: [Color(0xFFFFF9EE), Color(0xFFE4F0FB)],
  Mood.cloudy: [Color(0xFFF6F4F2), Color(0xFFDFEBF7)],
  Mood.rainy: [Color(0xFFD5E3EF), Color(0xFFF1F2F7)],
  Mood.thunder: [Color(0xFFD2D7E4), Color(0xFFF0EDF4)],
  Mood.snowy: [Color(0xFFF3F8FC), Color(0xFFFFFCF8)],
};

/// 天空底色：心情决定色系，当地时间决定亮暗。
List<Color> skyGradient(Mood? mood, {required bool night}) {
  final base = _dayGradients[mood] ??
      const [Color(0xFFEEF5FC), Color(0xFFFFEFF5)];
  if (!night) {
    // 白天加一点奶白，让粉蓝不至于发灰。
    return [
      Color.lerp(base.first, SkyColors.cream, 0.18)!,
      Color.lerp(base.last, SkyColors.cream, 0.12)!,
    ];
  }
  // 夜晚不是纯黑，靠近地面留一点暖紫，和粉色的城市卡片呼应。
  final top = Color.lerp(base.first, const Color(0xFF1B2946), 0.80)!;
  final bottom = Color.lerp(base.last, const Color(0xFF473A50), 0.74)!;
  return [top, bottom];
}

/// 夜间文字颜色需要变浅，否则在深色天空上看不清。
Color inkFor(bool night, {bool soft = false}) {
  if (night) {
    return soft ? const Color(0xFFC2D0E2) : const Color(0xFFF2F7FD);
  }
  return soft ? SkyColors.inkSoft : SkyColors.ink;
}

class SkyTheme {
  static ThemeData build() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: SkyColors.blueDeep,
        primary: SkyColors.ink,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: SkyColors.page,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: SkyColors.ink,
        displayColor: SkyColors.ink,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        foregroundColor: SkyColors.ink,
        titleTextStyle: TextStyle(
          color: SkyColors.ink,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: SkyColors.ink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
      ),
      dividerTheme: const DividerThemeData(
        color: SkyColors.line,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
