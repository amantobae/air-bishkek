import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Хранит и уведомляет о смене языка приложения.
/// При первом запуске язык берётся из системы; выбор пользователя сохраняется.
class LocaleController extends ChangeNotifier {
  static const _keyLocale = 'app_locale';

  static const supportedLanguageCodes = ['ru', 'en', 'ky'];

  Locale _locale = resolveSystemLocale();

  Locale get locale => _locale;

  /// Язык устройства → поддерживаемый язык приложения.
  static Locale resolveSystemLocale() {
    try {
      final code = SchedulerBinding.instance.platformDispatcher.locale.languageCode;
      return normalizeLocale(code);
    } catch (_) {
      return const Locale('ru');
    }
  }

  static Locale normalizeLocale(String? code) {
    switch (code) {
      case 'en':
        return const Locale('en');
      case 'ky':
        return const Locale('ky');
      case 'ru':
        return const Locale('ru');
      default:
        return const Locale('ru');
    }
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_keyLocale);
    _locale = saved != null ? normalizeLocale(saved) : resolveSystemLocale();
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    final normalized = normalizeLocale(locale.languageCode);
    if (_locale.languageCode == normalized.languageCode) return;
    _locale = normalized;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLocale, normalized.languageCode);
    notifyListeners();
  }

  Future<void> resetToSystemLocale() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyLocale);
    _locale = resolveSystemLocale();
    notifyListeners();
  }
}
