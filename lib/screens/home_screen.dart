import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// 各タブ用画面
import 'send_text_screen.dart';
import 'receive_text_screen.dart';
import 'history_screen.dart';
// 設定画面
import 'settings_screen.dart';
// Provider（広告表示用）
import '../providers/premium_provider.dart';
import '../widgets/ad_banner.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  HomeScreenState createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final premiumProvider = Provider.of<PremiumProvider>(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          // 左上に設定ボタン
          leading: IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
          title: const Text('テキスト共有システム'),
          bottom: const TabBar(
            tabs: [
              Tab(text: "送信"),
              Tab(text: "受信"),
              Tab(text: "履歴"),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            SendTextScreen(),
            ReceiveTextScreen(),
            HistoryScreen(),
          ],
        ),
        bottomNavigationBar: premiumProvider.isPremium
            ? const SizedBox.shrink()
            : const SizedBox(height: 50, child: AdBanner()),
      ),
    );
  }
}
