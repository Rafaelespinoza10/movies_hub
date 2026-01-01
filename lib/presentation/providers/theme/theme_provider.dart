import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ThemeState {
  final ThemeMode themeMode;
  ThemeState({required this.themeMode});

  ThemeState copyWith({ThemeMode? themeMode}) => ThemeState(
    themeMode: themeMode ?? this.themeMode,
  );
}

class ThemeNotifier extends StateNotifier<ThemeState> {
  ThemeNotifier() : super(ThemeState(themeMode: ThemeMode.system)) {
    _loadTheme();
  }

  void _loadTheme() {
    state = ThemeState(themeMode: ThemeMode.system);
  }

  void toggleTheme() {
    final newMode = state.themeMode == ThemeMode.light
        ? ThemeMode.dark
        : ThemeMode.light;
    state = state.copyWith(themeMode: newMode);
    _saveTheme(newMode);
  }

  void setTheme(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    _saveTheme(mode);
  }

  void _saveTheme(ThemeMode mode) {
    //!TODO: Save in SharedPreferences
    //SharedPreferences.getInstance().then((prefs) {
    //  prefs.setString('theme', mode.toString());
    //});
  }
}

final themeNotifierProvider = StateNotifierProvider<ThemeNotifier, ThemeState>((ref) {
  return ThemeNotifier();
});