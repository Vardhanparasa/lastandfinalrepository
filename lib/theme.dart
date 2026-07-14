import 'package:flutter/material.dart';

/// Mirrors the CSS custom properties :root (dark) and [data-theme="light"].
class AppColors {
  final Color bg;
  final Color card;
  final Color card2;
  final Color line;
  final Color text;
  final Color muted;
  final Color accent;
  final Color green;
  final Color red;
  final Color blue;

  const AppColors({
    required this.bg,
    required this.card,
    required this.card2,
    required this.line,
    required this.text,
    required this.muted,
    required this.accent,
    required this.green,
    required this.red,
    required this.blue,
  });

  static const dark = AppColors(
    bg: Color(0xFF0C1220),
    card: Color(0xFF141D30),
    card2: Color(0xFF1B263F),
    line: Color(0xFF28324C),
    text: Color(0xFFEEF2F8),
    muted: Color(0xFF8A97AD),
    accent: Color(0xFFF6822D),
    green: Color(0xFF35C759),
    red: Color(0xFFFF4D4F),
    blue: Color(0xFF4AA3FF),
  );

  static const light = AppColors(
    bg: Color(0xFFEEF1F6),
    card: Color(0xFFFFFFFF),
    card2: Color(0xFFF3F5F9),
    line: Color(0xFFE0E5EE),
    text: Color(0xFF16202E),
    muted: Color(0xFF63718A),
    accent: Color(0xFFF6822D),
    green: Color(0xFF35C759),
    red: Color(0xFFFF4D4F),
    blue: Color(0xFF4AA3FF),
  );

  static AppColors of(String theme) => theme == 'light' ? light : dark;
}

ThemeData buildTheme(AppColors c) {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: c.bg,
    fontFamily: 'Roboto',
    colorScheme: ColorScheme(
      brightness: c.bg.computeLuminance() < 0.5 ? Brightness.dark : Brightness.light,
      primary: c.accent,
      onPrimary: const Color(0xFF1A1200),
      secondary: c.blue,
      onSecondary: Colors.white,
      error: c.red,
      onError: Colors.white,
      surface: c.card,
      onSurface: c.text,
    ),
    cardColor: c.card,
    dividerColor: c.line,
    textTheme: Typography.material2021().black.apply(
          bodyColor: c.text,
          displayColor: c.text,
        ),
  );
}
