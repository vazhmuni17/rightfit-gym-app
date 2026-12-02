import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;

  ThemeMode get themeMode => _themeMode;

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final theme = prefs.getString('theme') ?? 'Dark';
    _themeMode = _getThemeModeFromString(theme);
    notifyListeners();
  }

  Future<void> setTheme(String theme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', theme);
    _themeMode = _getThemeModeFromString(theme);
    notifyListeners();
  }

  ThemeMode _getThemeModeFromString(String theme) {
    switch (theme) {
      case 'Light':
        return ThemeMode.light;
      case 'System':
        return ThemeMode.system;
      case 'Dark':
      default:
        return ThemeMode.dark;
    }
  }

  String get themeString {
    switch (_themeMode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.system:
        return 'System';
      case ThemeMode.dark:
        return 'Dark';
    }
  }
}
