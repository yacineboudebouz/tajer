import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/enums.dart';

class ThemeProvider extends ChangeNotifier {
  static const _key = 'theme_mode';

  AppThemeMode _themeMode = AppThemeMode.system;

  ThemeProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved != null) {
      _themeMode = AppThemeMode.values.firstWhere(
        (e) => e.name == saved,
        orElse: () => AppThemeMode.system,
      );
      notifyListeners();
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, _themeMode.name);
  }

  ThemeMode get themeMode {
    switch (_themeMode) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }

  AppThemeMode get appThemeMode => _themeMode;

  void setThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        _themeMode = AppThemeMode.light;
      case ThemeMode.dark:
        _themeMode = AppThemeMode.dark;
      case ThemeMode.system:
        _themeMode = AppThemeMode.system;
    }
    notifyListeners();
    _save();
  }

  void setAppThemeMode(AppThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
    _save();
  }

  bool get isDarkMode {
    if (_themeMode == AppThemeMode.dark) return true;
    if (_themeMode == AppThemeMode.light) return false;
    return WidgetsBinding.instance.platformDispatcher.platformBrightness ==
        Brightness.dark;
  }
}
