import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _themePreferenceKey = "user_theme_preference_dark";
  bool _isDarkMode;

  // Constructor now takes an initial cached state to completely eliminate visual UI stutter
  ThemeProvider(this._isDarkMode);

  bool get isDarkMode => _isDarkMode;
  ThemeMode get currentThemeMode =>
      _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themePreferenceKey, _isDarkMode);
  }
}
