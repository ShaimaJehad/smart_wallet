import 'package:flutter/material.dart';

class AppTheme {
  static const Color ink = Color(0xFF0B0F14);
  static const Color navy = Color(0xFF081A5C);
  static const Color royal = Color(0xFF2F5BFF);
  static const Color lime = Color(0xFFD4F53C);
  static const Color danger = Color(0xFFF0556B);

  static const Color gradientStart = navy;
  static const Color gradientEnd = royal;

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: royal,
      brightness: Brightness.light,
    ).copyWith(
      primary: royal,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFDEE4FF),
      onPrimaryContainer: navy,
      secondary: navy,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFE6E9F7),
      onSecondaryContainer: navy,
      tertiary: lime,
      onTertiary: ink,
      tertiaryContainer: const Color(0xFFF1FBB8),
      onTertiaryContainer: const Color(0xFF2B3300),
      error: danger,
      onError: Colors.white,
      errorContainer: const Color(0xFFFDE3E7),
      onErrorContainer: const Color(0xFF7A1226),
      surface: const Color(0xFFEEF0FB),
      onSurface: ink,
      surfaceContainerLow: Colors.white,
    );
    return _build(scheme);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: royal,
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFF7B97FF),
      onPrimary: navy,
      primaryContainer: navy,
      onPrimaryContainer: const Color(0xFFDEE4FF),
      secondary: const Color(0xFF9DB0FF),
      onSecondary: navy,
      secondaryContainer: const Color(0xFF0F2373),
      onSecondaryContainer: const Color(0xFFDEE4FF),
      tertiary: lime,
      onTertiary: ink,
      tertiaryContainer: const Color(0xFF3A4500),
      onTertiaryContainer: const Color(0xFFF1FBB8),
      error: const Color(0xFFFF8A9B),
      onError: const Color(0xFF4A0A18),
      errorContainer: const Color(0xFF5C1426),
      onErrorContainer: const Color(0xFFFFD9DE),
      surface: ink,
      onSurface: const Color(0xFFF2F4FF),
      surfaceContainerLow: const Color(0xFF121A2E),
    );
    return _build(scheme);
  }

  static ThemeData _build(ColorScheme scheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
      ),
      chipTheme: ChipThemeData(selectedColor: scheme.primaryContainer),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
    );
  }
}
