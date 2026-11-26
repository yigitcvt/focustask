import 'package:flutter/material.dart';

enum AccentPalette {
  indigo(
    key: 'accentIndigo',
    lightPrimary: Color(0xFF4F46E5),
    lightSecondary: Color(0xFF7C3AED),
    darkPrimary: Color(0xFF818CF8),
    darkSecondary: Color(0xFFA78BFA),
    heroDarkStart: Color(0xFF3730A3),
    heroDarkEnd: Color(0xFF5B21B6),
  ),
  emerald(
    key: 'accentEmerald',
    lightPrimary: Color(0xFF059669),
    lightSecondary: Color(0xFF0D9488),
    darkPrimary: Color(0xFF34D399),
    darkSecondary: Color(0xFF2DD4BF),
    heroDarkStart: Color(0xFF065F46),
    heroDarkEnd: Color(0xFF115E59),
  ),
  ocean(
    key: 'accentOcean',
    lightPrimary: Color(0xFF0284C7),
    lightSecondary: Color(0xFF2563EB),
    darkPrimary: Color(0xFF38BDF8),
    darkSecondary: Color(0xFF60A5FA),
    heroDarkStart: Color(0xFF075985),
    heroDarkEnd: Color(0xFF1E40AF),
  ),
  coral(
    key: 'accentCoral',
    lightPrimary: Color(0xFFE11D48),
    lightSecondary: Color(0xFFF97316),
    darkPrimary: Color(0xFFFB7185),
    darkSecondary: Color(0xFFFB923C),
    heroDarkStart: Color(0xFF9F1239),
    heroDarkEnd: Color(0xFF9A3412),
  ),
  amber(
    key: 'accentAmber',
    lightPrimary: Color(0xFFD97706),
    lightSecondary: Color(0xFFEA580C),
    darkPrimary: Color(0xFFFBBF24),
    darkSecondary: Color(0xFFFB923C),
    heroDarkStart: Color(0xFF92400E),
    heroDarkEnd: Color(0xFF9A3412),
  ),
  plum(
    key: 'accentPlum',
    lightPrimary: Color(0xFF9333EA),
    lightSecondary: Color(0xFFDB2777),
    darkPrimary: Color(0xFFC084FC),
    darkSecondary: Color(0xFFF472B6),
    heroDarkStart: Color(0xFF6B21A8),
    heroDarkEnd: Color(0xFF9D174D),
  );

  const AccentPalette({
    required this.key,
    required this.lightPrimary,
    required this.lightSecondary,
    required this.darkPrimary,
    required this.darkSecondary,
    required this.heroDarkStart,
    required this.heroDarkEnd,
  });

  final String key;
  final Color lightPrimary;
  final Color lightSecondary;
  final Color darkPrimary;
  final Color darkSecondary;
  final Color heroDarkStart;
  final Color heroDarkEnd;

  Color primary(bool isDark) => isDark ? darkPrimary : lightPrimary;
  Color secondary(bool isDark) => isDark ? darkSecondary : lightSecondary;

  List<Color> heroGradient(bool isDark) => isDark
      ? [heroDarkStart, heroDarkEnd]
      : [lightPrimary, lightSecondary];

  static AccentPalette fromName(String? name) {
    for (final value in AccentPalette.values) {
      if (value.name == name) return value;
    }
    return AccentPalette.indigo;
  }
}
