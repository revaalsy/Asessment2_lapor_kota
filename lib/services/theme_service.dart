
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

final ValueNotifier<ThemeMode> appThemeMode =
    ValueNotifier<ThemeMode>(ThemeMode.light);

const String themeKey = 'is_dark_mode';

Future<void> loadSavedTheme() async {
  final prefs = await SharedPreferences.getInstance();

  final isDark = prefs.getBool(themeKey) ?? false;

  appThemeMode.value =
      isDark ? ThemeMode.dark : ThemeMode.light;
}

Future<void> saveTheme(bool isDark) async {
  final prefs = await SharedPreferences.getInstance();

  await prefs.setBool(themeKey, isDark);

  appThemeMode.value =
      isDark ? ThemeMode.dark : ThemeMode.light;
}
