import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService extends ChangeNotifier {
  static const _keyCelsius = 'use_celsius';
  static const _keyNotifyMinutes = 'notify_interval_minutes';
  static const _keyLastNotify = 'last_notify_ms';
  static const _keyThemeMode = 'theme_mode';

  bool _useCelsius = true;
  int _notifyIntervalMinutes = 15;
  ThemeMode _themeMode = ThemeMode.system;

  bool get useCelsius => _useCelsius;
  int get notifyIntervalMinutes => _notifyIntervalMinutes;
  ThemeMode get themeMode => _themeMode;

  String formatTemp(double celsius) {
    if (_useCelsius) return '${celsius.round()}°C';
    return '${(celsius * 9 / 5 + 32).round()}°F';
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _useCelsius = prefs.getBool(_keyCelsius) ?? true;
    _notifyIntervalMinutes = prefs.getInt(_keyNotifyMinutes) ?? 15;
    if (_notifyIntervalMinutes < 15) _notifyIntervalMinutes = 15;
    _themeMode = _parseThemeMode(prefs.getString(_keyThemeMode));
    notifyListeners();
  }

  ThemeMode _parseThemeMode(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    final stored = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(_keyThemeMode, stored);
    notifyListeners();
  }

  Future<void> setUseCelsius(bool value) async {
    _useCelsius = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyCelsius, value);
    notifyListeners();
  }

  Future<void> setNotifyIntervalMinutes(int minutes) async {
    _notifyIntervalMinutes = minutes < 15 ? 15 : minutes;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyNotifyMinutes, _notifyIntervalMinutes);
    notifyListeners();
  }

  /// Можно ли отправить уведомление (не чаще выбранного интервала).
  Future<bool> canNotify() async {
    final prefs = await SharedPreferences.getInstance();
    final last = prefs.getInt(_keyLastNotify);
    if (last == null) return true;
    final elapsed = DateTime.now().millisecondsSinceEpoch - last;
    return elapsed >= _notifyIntervalMinutes * 60 * 1000;
  }

  Future<void> markNotified() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyLastNotify, DateTime.now().millisecondsSinceEpoch);
  }
}
