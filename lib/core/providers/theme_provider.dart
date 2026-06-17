import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_colors.dart';

const _themeDarkKey = 'theme_dark';

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier(ThemeMode initial) : super(initial) {
    AppColors.isDark = initial == ThemeMode.dark;
    _applySystemUi(initial == ThemeMode.dark);
  }

  bool get isDarkMode => state == ThemeMode.dark;

  Future<void> setDarkMode(bool enabled) async {
    final mode = enabled ? ThemeMode.dark : ThemeMode.light;
    if (state == mode) return;

    AppColors.isDark = enabled;
    _applySystemUi(enabled);
    state = mode;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeDarkKey, enabled);
  }

  void _applySystemUi(bool dark) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      ),
    );
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  throw UnimplementedError('Erro no tema, não foi possível carregar o tema salvo');
});

Future<ThemeMode> loadSavedThemeMode() async {
  final prefs = await SharedPreferences.getInstance();
  final dark = prefs.getBool(_themeDarkKey) ?? true;
  return dark ? ThemeMode.dark : ThemeMode.light;
}
