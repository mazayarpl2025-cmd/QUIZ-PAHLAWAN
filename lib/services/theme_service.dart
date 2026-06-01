import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ThemeService {
  static final Rx<ThemeMode> themeMode = ThemeMode.light.obs;

  static bool isDark() => themeMode.value == ThemeMode.dark;

  static void toggle() {
    themeMode.value = isDark() ? ThemeMode.light : ThemeMode.dark;
  }

  static void setDark(bool dark) {
    themeMode.value = dark ? ThemeMode.dark : ThemeMode.light;
  }

  static void init() {}
}
