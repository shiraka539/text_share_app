import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode;
  final SharedPreferences prefs;

  ThemeProvider({required this.prefs})
      : _isDarkMode = prefs.getBool('dark_mode') ?? false;

  bool get isDarkMode => _isDarkMode;

  void toggleDarkMode(bool value) {
    _isDarkMode = value;
    prefs.setBool('dark_mode', value);
    notifyListeners();
  }
}
