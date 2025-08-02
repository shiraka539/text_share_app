import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PremiumProvider extends ChangeNotifier {
  bool _isPremium;
  final SharedPreferences prefs;

  PremiumProvider({required this.prefs})
      : _isPremium = prefs.getBool('is_premium') ?? false;

  bool get isPremium => _isPremium;

  Future<void> setPremium(bool value) async {
    _isPremium = value;
    await prefs.setBool('is_premium', value);
    notifyListeners();
  }
}
