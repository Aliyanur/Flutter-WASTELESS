import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Главная точка входа передаёт сюда локальное хранилище настроек.
final preferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Preferences must be provided at startup'),
);

final settingsProvider = NotifierProvider<AppSettings, ThemeMode>(
  AppSettings.new,
);

final localeProvider = NotifierProvider<AppLocale, Locale>(AppLocale.new);

/// Загружает выбранный язык и сохраняет его после изменения.
class AppLocale extends Notifier<Locale> {
  @override
  Locale build() =>
      Locale(ref.watch(preferencesProvider).getString('appLanguage') ?? 'en');

  Future<void> setLanguage(String code) async {
    await ref.read(preferencesProvider).setString('appLanguage', code);
    state = Locale(code);
  }
}

/// Управляет светлой и тёмной темой, сохраняя выбор пользователя.
class AppSettings extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final prefs = ref.watch(preferencesProvider);
    return prefs.getBool('darkTheme') == true
        ? ThemeMode.dark
        : ThemeMode.light;
  }

  Future<void> setDark(bool enabled) async {
    await ref.read(preferencesProvider).setBool('darkTheme', enabled);
    state = enabled ? ThemeMode.dark : ThemeMode.light;
  }
}
