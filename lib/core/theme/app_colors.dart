import 'package:flutter/material.dart';

/// Central color palette for the vibrant & playful design language.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF6C5CE7); // vivid indigo
  static const Color primaryDark = Color(0xFF4834D4);
  static const Color accent = Color(0xFFFF7675); // warm coral
  static const Color accent2 = Color(0xFFFD79A8); // pink

  // Semantic
  static const Color success = Color(0xFF00B894);
  static const Color warning = Color(0xFFFDCB6E);
  static const Color danger = Color(0xFFD63031);

  // Priority
  static const Color priorityHigh = Color(0xFFFF6B6B);
  static const Color priorityMedium = Color(0xFFFEA94A);
  static const Color priorityLow = Color(0xFF74B9FF);

  // Default category colors (hex strings stored in Firestore)
  static const Map<String, String> defaultCategoryColors = {
    'University': '#6C5CE7',
    'Work': '#00B894',
    'Personal': '#FF7675',
  };

  /// Brand gradient used for headers, the mic button, and hero surfaces.
  static const LinearGradient brandGradient = LinearGradient(
    colors: [primary, Color(0xFF8E7CFF), accent2],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [accent, accent2],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Parse a stored hex string like `#6C5CE7` into a [Color].
  static Color fromHex(String hex) {
    final cleaned = hex.replaceAll('#', '').trim();
    final value = cleaned.length == 6 ? 'FF$cleaned' : cleaned;
    return Color(int.parse(value, radix: 16));
  }

  static const List<Color> categoryPalette = [
    primary,
    success,
    accent,
    Color(0xFF0984E3),
    Color(0xFFE17055),
    Color(0xFF00CEC9),
    accent2,
    Color(0xFFA29BFE),
  ];
}
