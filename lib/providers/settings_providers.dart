import 'package:fintrackapp/main.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  bool _notificationsEnabled = true;
  Locale _appLocale = const Locale('id'); // default Indonesia

  bool get notificationsEnabled => _notificationsEnabled;
  Locale get appLocale => _appLocale;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _notificationsEnabled = prefs.getBool('notificationsEnabled') ?? true;
    notificationsEnabledGlobally = _notificationsEnabled;
    final langCode = prefs.getString('languageCode') ?? 'id';
    _appLocale = Locale(langCode);
    notifyListeners();
  }

 Future<void> toggleNotifications(bool enabled) async {
  _notificationsEnabled = enabled;
  notificationsEnabledGlobally = enabled; // 🔥 sinkronkan dengan global flag
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('notificationsEnabled', enabled);
  notifyListeners();
}


  Future<void> setLanguage(String langCode) async {
    _appLocale = Locale(langCode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('languageCode', langCode);
    notifyListeners();
  }
}
