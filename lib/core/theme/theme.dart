import 'package:flutter/material.dart';

/// Values of `contracts/design-tokens.json`, shared with the web site. A test keeps them identical.
abstract final class Tokens {
  static const light = (
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFF7F7F7),
    text: Color(0xFF222222),
    textMuted: Color(0xFF666666),
    primary: Color(0xFF222222),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFFC4154F),
    onAccent: Color(0xFFFFFFFF),
    danger: Color(0xFFB42318),
    success: Color(0xFF07662A),
    secondary: Color(0xFF0F766E),
    highlight: Color(0xFF8A5100),
    info: Color(0xFF4338CA),
  );
  static const dark = (
    background: Color(0xFF121212),
    surface: Color(0xFF1E1E1E),
    text: Color(0xFFEDEDED),
    textMuted: Color(0xFFA8A8A8),
    primary: Color(0xFFEDEDED),
    onPrimary: Color(0xFF121212),
    accent: Color(0xFFFF7394),
    onAccent: Color(0xFF121212),
    danger: Color(0xFFF97066),
    success: Color(0xFF5FD38A),
    secondary: Color(0xFF4FD1C5),
    highlight: Color(0xFFF6C453),
    info: Color(0xFFA5B4FC),
  );
  static const spaceSm = 8.0;
  static const spaceMd = 16.0;
  static const spaceLg = 24.0;
  static const radiusMd = 12.0;

  /// The corner of every card, as on the site.
  static const radiusLg = 16.0;
  static const fontFamily = 'Fira Sans';
  static const touchTarget = 44.0;

  static ({Color success, Color secondary, Color highlight, Color info}) tones(
    BuildContext context,
  ) {
    final t = Theme.of(context).brightness == Brightness.light ? light : dark;
    return (
      success: t.success,
      secondary: t.secondary,
      highlight: t.highlight,
      info: t.info,
    );
  }
}

ThemeData buildTheme(Brightness brightness) {
  final t = brightness == Brightness.light ? Tokens.light : Tokens.dark;
  final shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(Tokens.radiusMd),
  );
  const minimum = Size(Tokens.touchTarget, 48);
  final outline = t.textMuted.withValues(alpha: 0.25);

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
          outlineVariant: outline,
          error: t.danger,
        ),
    scaffoldBackgroundColor: t.background,
    appBarTheme: AppBarTheme(
      backgroundColor: t.background,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.black38,
      scrolledUnderElevation: 3,
    ),
    cardTheme: CardThemeData(
      color: t.background,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.black45,
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: Tokens.spaceSm),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Tokens.radiusLg),
        side: BorderSide(color: outline),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: t.background,
      indicatorColor: t.accent.withValues(alpha: 0.12),
      // "Mes réservations" must hold on one line in a quarter of a phone.
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: 'Fira Sans',
          fontSize: 11,
          letterSpacing: 0,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: states.contains(WidgetState.selected) ? t.text : t.textMuted,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Tokens.radiusMd),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: minimum, shape: shape),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: minimum, shape: shape),
    ),
  );
}
