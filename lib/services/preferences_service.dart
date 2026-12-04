import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
class PreferencesService {
  static const _languageKey = 'yomi.arabic';
  static const _themeKey = 'yomi.theme';
  Future<bool> getArabic() async => (await SharedPreferences.getInstance()).getBool(_languageKey) ?? true;
  Future<void> setArabic(bool value) async => (await SharedPreferences.getInstance()).setBool(_languageKey, value);
  Future<ThemeMode> getThemeMode() async {
    final value = (await SharedPreferences.getInstance()).getString(_themeKey);
    return ThemeMode.values.where((e) => e.name == value).firstOrNull ?? ThemeMode.system;
  }
  Future<void> setThemeMode(ThemeMode value) async => (await SharedPreferences.getInstance()).setString(_themeKey, value.name);
}
