// lib/screens/history_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/history_provider.dart';
import '../widgets/expandable_text.dart';
import 'package:intl/intl.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Future<bool?> _showDeleteConfirmDialog(BuildContext context,
      {bool isAll = false}) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isAll ? '全ての履歴を削除' : '履歴の削除'),
        content:
            Text(isAll ? '本当に全ての送受信履歴を削除しますか？この操作は元に戻せません。' : 'この履歴を削除しますか？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('削除'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final historyProvider = Provider.of<HistoryProvider>(context);

    String formatTimestamp(DateTime dt) {
      return DateFormat('yyyy/MM/dd HH:mm').format(dt);
    }

    return RefreshIndicator(
      onRefresh: () => historyProvider.loadHistory(),
      child: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          ExpansionTile(
            title: const Text("送信履歴"),
            initiallyExpanded: true,
            children: historyProvider.sendHistory.isEmpty
                ? [const ListTile(title: Text("送信履歴はありません"))]
                : List.generate(historyProvider.sendHistory.length, (index) {
                    final entry =
                        historyProvider.sendHistory.reversed.toList()[index];
                    return ListTile(
                      leading: const Icon(Icons.upload_file),
                      title: ExpandableText(text: entry.text, maxLines: 1),
                      subtitle: Text(
                          "コード: ${entry.code}\n日時: ${formatTimestamp(entry.timestamp)}"),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          final confirmed =
                              await _showDeleteConfirmDialog(context);
                          if (confirmed == true && context.mounted) {
                            int originalIndex =
                                historyProvider.sendHistory.length - 1 - index;
                            await historyProvider
                                .deleteSendHistoryEntry(originalIndex);
                          }
                        },
                      ),
                    );
                  }),
          ),
          const SizedBox(height: 16),
          ExpansionTile(
            title: const Text("受信履歴"),
            initiallyExpanded: true,
            children: historyProvider.receiveHistory.isEmpty
                ? [const ListTile(title: Text("受信履歴はありません"))]
                : List.generate(historyProvider.receiveHistory.length, (index) {
                    final entry =
                        historyProvider.receiveHistory.reversed.toList()[index];
                    return ListTile(
                      leading: const Icon(Icons.download_done),
                      title: ExpandableText(text: entry.text, maxLines: 1),
                      subtitle: Text(
                          "コード: ${entry.code}\n日時: ${formatTimestamp(entry.timestamp)}"),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          final confirmed =
                              await _showDeleteConfirmDialog(context);
                          if (confirmed == true && context.mounted) {
                            int originalIndex =
                                historyProvider.receiveHistory.length -
                                    1 -
                                    index;
                            await historyProvider
                                .deleteReceiveHistoryEntry(originalIndex);
                          }
                        },
                      ),
                    );
                  }),
          ),
          const Divider(height: 40),
          if (historyProvider.sendHistory.isNotEmpty ||
              historyProvider.receiveHistory.isNotEmpty)
            TextButton.icon(
              icon: const Icon(Icons.delete_forever),
              label: const Text("全ての履歴を削除"),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () async {
                final confirmed =
                    await _showDeleteConfirmDialog(context, isAll: true);
                if (confirmed == true) {
                  await historyProvider.clearSendHistory();
                  await historyProvider.clearReceiveHistory();
                }
              },
            ),
        ],
      ),
    );
  }
}
