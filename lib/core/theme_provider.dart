import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Theme mode provider with persistence
final themeModeProvider =
    AsyncNotifierProvider<ThemeModeNotifier, ThemeMode>(() {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends AsyncNotifier<ThemeMode> {
  static const String _themeKey = 'theme_mode';

  @override
  Future<ThemeMode> build() async {
    return await _loadThemeMode();
  }

  Future<ThemeMode> _loadThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeIndex = prefs.getInt(_themeKey) ?? 0;
      return ThemeMode.values[themeIndex];
    } catch (e) {
      // If loading fails, return system default
      return ThemeMode.system;
    }
  }

  Future<void> _saveThemeMode(ThemeMode mode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_themeKey, mode.index);
    } catch (e) {
      // Ignore save errors
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = AsyncValue.data(mode);
    await _saveThemeMode(mode);
  }

  Future<void> toggleTheme() async {
    final currentMode = state.value ?? ThemeMode.system;
    final newMode =
        currentMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    await setThemeMode(newMode);
  }
}
