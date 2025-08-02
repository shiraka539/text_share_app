import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  bool _twoFactorEnabled;
  bool _showQrCode;
  final SharedPreferences prefs;

  SettingsProvider({required this.prefs})
      : _twoFactorEnabled = prefs.getBool('two_factor_enabled') ?? true,
        _showQrCode = prefs.getBool('show_qr_code') ?? false;

  bool get twoFactorEnabled => _twoFactorEnabled;
  bool get showQrCode => _showQrCode;

  Future<void> setTwoFactorEnabled(bool value) async {
    _twoFactorEnabled = value;
    await prefs.setBool('two_factor_enabled', value);
    notifyListeners();
  }

  Future<void> setShowQrCode(bool value) async {
    _showQrCode = value;
    await prefs.setBool('show_qr_code', value);
    notifyListeners();
  }
}
