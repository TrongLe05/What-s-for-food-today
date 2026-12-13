import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFFFF6B2B);
  static const Color primaryDark = Color(0xFFE04E10);
  static const Color secondary = Color(0xFFFFB703);
  static const Color background = Color(0xFFFFFBF7);
  static const Color surface = Colors.white;
  static const Color textDark = Color(0xFF231915);
  static const Color textMuted = Color(0xFF7A6A63);

  static const List<Color> wheelPalette = [
    Color(0xFFFF6B35),
    Color(0xFFF7B801),
    Color(0xFF2A9D8F),
    Color(0xFFE63946),
    Color(0xFF7B2CBF),
    Color(0xFF0096C7),
    Color(0xFFF15BB5),
    Color(0xFF43AA8B),
    Color(0xFFFB8500),
    Color(0xFF3A86FF),
  ];

  static const List<int> categoryColorOptions = [
    0xFFFF6B35,
    0xFFE63946,
    0xFF9B5DE5,
    0xFFF4A261,
    0xFF00BBF9,
    0xFFF15BB5,
    0xFF2A9D8F,
    0xFF43AA8B,
    0xFF3A86FF,
    0xFFFB8500,
  ];

  static ThemeData buildTheme() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      secondary: secondary,
      surface: surface,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: textDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textDark,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.orange.shade100.withValues(alpha: 0.8)),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        side: BorderSide(color: Colors.orange.shade100),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFFFF5EE),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: primary.withValues(alpha: 0.14),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? primaryDark : textMuted,
          );
        }),
      ),
    );
  }
}
