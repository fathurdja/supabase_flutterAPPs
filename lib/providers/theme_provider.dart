import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ThemeProvider with ChangeNotifier {
  AppThemeType _currentTheme = AppThemeType.classic;

  ThemeData get themeData => AppTheme.themes[_currentTheme]!;

  AppThemeType get currentTheme => _currentTheme;

  void setTheme(AppThemeType theme) {
    _currentTheme = theme;
    notifyListeners();
  }
}
