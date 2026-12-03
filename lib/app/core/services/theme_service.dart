import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Bonus C — Dark/Light mode yang tersimpan permanen di SharedPreferences.
class ThemeService extends GetxService {
  static ThemeService get to => Get.find<ThemeService>();
  static const _key = 'isDarkMode';

  late final SharedPreferences _prefs;
  final isDarkMode = false.obs;

  ThemeMode get themeMode =>
      isDarkMode.value ? ThemeMode.dark : ThemeMode.light;

  Future<ThemeService> init() async {
    _prefs = await SharedPreferences.getInstance();
    isDarkMode.value = _prefs.getBool(_key) ?? false;
    return this;
  }

  Future<void> toggleTheme() async {
    isDarkMode.toggle();
    Get.changeThemeMode(themeMode);
    await _prefs.setBool(_key, isDarkMode.value);
  }
}
