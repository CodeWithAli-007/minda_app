import 'package:flutter/material.dart';

/// Provides the current [ThemeMode] and a way to update it app-wide.
class ThemeModeProvider extends InheritedWidget {
  const ThemeModeProvider({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
    required super.child,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  static ThemeModeProvider? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ThemeModeProvider>();
  }

  static ThemeModeProvider maybeOf(BuildContext context) {
    final provider = of(context);
    assert(provider != null, 'ThemeModeProvider not found in context');
    return provider!;
  }

  @override
  bool updateShouldNotify(ThemeModeProvider oldWidget) {
    return themeMode != oldWidget.themeMode;
  }
}
