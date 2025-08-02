import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class HistoryEntry {
  final String text;
  final String code;
  final DateTime timestamp;
  bool opened;

  HistoryEntry({
    required this.text,
    required this.code,
    required this.timestamp,
    this.opened = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'code': code,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'opened': opened,
    };
  }

  factory HistoryEntry.fromMap(Map<String, dynamic> map) {
    return HistoryEntry(
      text: map['text'],
      code: map['code'],
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp']),
      opened: map['opened'] ?? false,
    );
  }
}

class HistoryProvider extends ChangeNotifier {
  List<HistoryEntry> sendHistory = [];
  List<HistoryEntry> receiveHistory = [];
  final SharedPreferences prefs;

  HistoryProvider({required this.prefs}) {
    loadHistory();
  }

  Future<void> loadHistory() async {
    final sendJson = prefs.getString("send_history");
    if (sendJson != null) {
      List<dynamic> list = jsonDecode(sendJson);
      sendHistory = list.map((e) => HistoryEntry.fromMap(e)).toList();
    }

    final receiveJson = prefs.getString("receive_history");
    if (receiveJson != null) {
      List<dynamic> list = jsonDecode(receiveJson);
      receiveHistory = list.map((e) => HistoryEntry.fromMap(e)).toList();
    }
    notifyListeners();
  }

  Future<void> _saveHistory() async {
    final sendList = sendHistory.map((entry) => entry.toMap()).toList();
    final receiveList = receiveHistory.map((entry) => entry.toMap()).toList();
    await prefs.setString("send_history", jsonEncode(sendList));
    await prefs.setString("receive_history", jsonEncode(receiveList));
  }

  Future<void> addSendHistory(String text, String code) async {
    sendHistory.add(HistoryEntry(
      text: text,
      code: code,
      timestamp: DateTime.now(),
    ));
    await _saveHistory();
    notifyListeners();
  }

  Future<void> addReceiveHistory(String text, String code) async {
    receiveHistory.add(HistoryEntry(
      text: text,
      code: code,
      timestamp: DateTime.now(),
    ));
    await _saveHistory();
    notifyListeners();
  }

  Future<void> deleteSendHistoryEntry(int index) async {
    if (index >= 0 && index < sendHistory.length) {
      sendHistory.removeAt(index);
      await _saveHistory();
      notifyListeners();
    }
  }

  Future<void> deleteReceiveHistoryEntry(int index) async {
    if (index >= 0 && index < receiveHistory.length) {
      receiveHistory.removeAt(index);
      await _saveHistory();
      notifyListeners();
    }
  }

  Future<void> clearSendHistory() async {
    sendHistory.clear();
    await _saveHistory();
    notifyListeners();
  }

  Future<void> clearReceiveHistory() async {
    receiveHistory.clear();
    await _saveHistory();
    notifyListeners();
  }

  void refresh() {
    notifyListeners();
  }
}
