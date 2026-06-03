import 'package:flutter/material.dart';

enum AppPalette {
  ocean(Color(0xFF2ED7B3)),
  berry(Colors.pink),
  forest(Colors.green),
  amber(Colors.amber),
  coral(Color(0xFFFF7A59)),
  indigo(Color(0xFF5B6CFF)),
  lavender(Color(0xFF9B7BFF)),
  rose(Color(0xFFFF6B8A));

  const AppPalette(this.seed);

  final Color seed;
}

class AppTheme {
  const AppTheme._();

  static ThemeData light(AppPalette palette) {
    return _theme(Brightness.light, palette);
  }

  static ThemeData dark(AppPalette palette) {
    return _theme(Brightness.dark, palette);
  }

  static ThemeData _theme(Brightness brightness, AppPalette palette) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: palette.seed,
      brightness: brightness,
    ).copyWith(primary: palette.seed);
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: isDark
          ? const Color(0xFF141414)
          : const Color(0xFFF6F6F6),
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: isDark ? const Color(0xFF222222) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF222222) : Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(32),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
