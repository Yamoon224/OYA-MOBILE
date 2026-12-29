import 'package:flutter/material.dart';

/// Values of `contracts/design-tokens.json`. A test keeps them identical.
abstract final class Tokens {
  static const light = (
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFF2F6F6),
    text: Color(0xFF17232B),
    textMuted: Color(0xFF5B6770),
    primary: Color(0xFF13303B),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFF0F766E),
    onAccent: Color(0xFFFFFFFF),
    danger: Color(0xFFB42318),
  );
  static const dark = (
    background: Color(0xFF0E1A20),
    surface: Color(0xFF16262E),
    text: Color(0xFFE8EEF0),
    textMuted: Color(0xFFA3B1B8),
    primary: Color(0xFFD5E6EA),
    onPrimary: Color(0xFF0E1A20),
    accent: Color(0xFF4FBFB3),
    onAccent: Color(0xFF0E1A20),
    danger: Color(0xFFF97066),
  );
  static const spaceSm = 8.0;
  static const spaceMd = 16.0;
  static const spaceLg = 24.0;
  static const radiusMd = 8.0;
  static const fontFamily = 'Fira Sans';
  static const touchTarget = 44.0;
}

ThemeData buildTheme(Brightness brightness) {
  final t = brightness == Brightness.light ? Tokens.light : Tokens.dark;
  final shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(Tokens.radiusMd),
  );
  const minimum = Size(Tokens.touchTarget, 48);

  return ThemeData(
    brightness: brightness,
    fontFamily: Tokens.fontFamily,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: t.accent,
          brightness: brightness,
        ).copyWith(
          primary: t.accent,
          onPrimary: t.onAccent,
          surface: t.background,
          onSurface: t.text,
          onSurfaceVariant: t.textMuted,
          surfaceContainerLow: t.surface,
          error: t.danger,
        ),
    scaffoldBackgroundColor: t.background,
    cardTheme: CardThemeData(color: t.surface, elevation: 0, shape: shape),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: minimum, shape: shape),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: minimum, shape: shape),
    ),
  );
}
