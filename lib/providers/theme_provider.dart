import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const _key = 'dark_mode';

  ThemeMode _mode;

  ThemeProvider(bool isDark) : _mode = isDark ? ThemeMode.dark : ThemeMode.light;

  ThemeMode get mode => _mode;

  Future<void> toggle() async {
    _mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, _mode == ThemeMode.dark);
    notifyListeners();
  }

  // Load saved preference before runApp so the app starts with the right theme.
  static Future<bool> loadSavedDark() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }
}
