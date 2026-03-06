import 'package:flutter/material.dart';

class AppColors {
  // Primary color (light mode)
  static const Color primary = Color(0xFF133D65);
  // Secondary color (light mode)
  static const Color secondary = Color(0xFF2F85C2);

  /// Theme-aware primary: primary in light mode, secondary in dark mode.
  static Color primaryOf(BuildContext context) =>
      Theme.of(context).colorScheme.primary;
  /// Theme-aware secondary: secondary in light mode, primary in dark mode.
  static Color secondaryOf(BuildContext context) =>
      Theme.of(context).colorScheme.secondary;
  
  // Background colors
  static const Color backgroundLight = Color(0xFFfafafa);
  static const Color backgroundDark = Color(0xFF17191c);
  
  // Text colors
  static const Color textPrimary = Color(0xFF111218);
  static const Color textSecondary = Color(0xFF616161);
  static const Color textTertiary = Color(0xFFaaaaaa);
  
  // Additional colors from designs (tints of primary/secondary)
  static const Color primaryAlt1 = Color(0xFF1E4A75);
  static const Color primaryAlt2 = Color(0xFF4A7BA8);
  
  static const Color backgroundLightAlt1 = Color(0xFFf7f7f7);
  static const Color backgroundLightAlt2 = Color(0xFFf9fafa);
  static const Color backgroundLightAlt3 = Color(0xFFffffff);
  
  static const Color backgroundDarkAlt1 = Color(0xFF1a1a1a);
  static const Color backgroundDarkAlt2 = Color(0xFF191e29);
  static const Color backgroundDarkAlt3 = Color(0xFF1d1f2b);
  static const Color backgroundDarkAlt4 = Color(0xFF1c1e22);
  
  static const Color gray400 = Color(0xFF5e6487);
  static const Color gray500 = Color(0xFFcccccc);
  static const Color gray600 = Color(0xFF333b4d);
  
  // Surface colors for settings
  static const Color surfaceLight = Color(0xFFf8f9fa);
  static const Color surfaceDark = Color(0xFF242424);
}
