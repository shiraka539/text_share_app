import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/premium_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final premiumProvider = Provider.of<PremiumProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text("設定"),
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text("ダークモード"),
            value: themeProvider.isDarkMode,
            onChanged: (value) => themeProvider.toggleDarkMode(value),
          ),
          SwitchListTile(
            title: const Text("2段階認証有効"),
            value: settingsProvider.twoFactorEnabled,
            onChanged: (value) => settingsProvider.setTwoFactorEnabled(value),
          ),
          ListTile(
            title: const Text("Premiumプラン"),
            subtitle: Text(premiumProvider.isPremium ? "購入済み" : "未購入"),
            trailing: premiumProvider.isPremium
                ? null
                : ElevatedButton(
                    onPressed: () async {
                      await Future.delayed(const Duration(seconds: 2));
                      await premiumProvider.setPremium(true);
                    },
                    child: const Text("購入する"),
                  ),
          ),
        ],
      ),
    );
  }
}
