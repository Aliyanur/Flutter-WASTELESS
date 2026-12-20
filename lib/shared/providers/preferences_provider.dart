import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Bootstrap supplies the platform preferences instance.
final preferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Preferences must be provided at startup'),
);

final settingsProvider = NotifierProvider<AppSettings, ThemeMode>(
  AppSettings.new,
);

final localeProvider = NotifierProvider<AppLocale, Locale>(AppLocale.new);

class AppLocale extends Notifier<Locale> {
  @override
  Locale build() =>
      Locale(ref.watch(preferencesProvider).getString('appLanguage') ?? 'en');

  Future<void> setLanguage(String code) async {
    await ref.read(preferencesProvider).setString('appLanguage', code);
    state = Locale(code);
  }
}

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
