import 'package:flutter/material.dart';

/// 主题定义。源 APK 的 NormalTheme 资源（0x7f12011f）与深色播放界面一致，
/// 这里还原深色主色 + Material3 关闭（与原 Flutter 2.18 版本行为一致）。
class AppTheme {
  static const Color primary = Color(0xFF1A1A1E);
  static const Color accent = Color(0xFFEF8FA6);
  static const Color bg = Color(0xFF121216);
  static const Color card = Color(0xFF1E1E24);
  static const Color textPrimary = Color(0xFFEDEDED);
  static const Color textSecondary = Color(0xFF9A9AA2);

  static ThemeData get dark => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        primaryColor: accent,
        useMaterial3: false,
        colorScheme: const ColorScheme.dark(
          primary: accent,
          secondary: accent,
          surface: card,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: bg,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
          iconTheme: IconThemeData(color: textPrimary),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: primary,
          selectedItemColor: accent,
          unselectedItemColor: textSecondary,
          type: BottomNavigationBarType.fixed,
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: textPrimary),
          bodySmall: TextStyle(color: textSecondary),
        ),
      );

  static ThemeData get light => ThemeData(
        brightness: Brightness.light,
        primaryColor: accent,
        useMaterial3: false,
        colorScheme: const ColorScheme.light(primary: accent),
      );
}
