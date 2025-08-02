// lib/screens/send_text_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';
import 'package:provider/provider.dart';
import '../providers/history_provider.dart';
import 'package:flutter/services.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import '../providers/settings_provider.dart';
import '../widgets/sender_auth_dialog.dart';

class SendTextScreen extends StatefulWidget {
  const SendTextScreen({super.key});
  @override
  SendTextScreenState createState() => SendTextScreenState();
}

class SendTextScreenState extends State<SendTextScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _textController = TextEditingController();
  String? _generatedCode;
  bool _isLoading = false;

  // FirestoreのドキュメントIDとして使う「パスコード」を生成
  String _generateCode() {
    const chars = 'abcdefghijkmnopqrstuvwxyz123456789';
    final rnd = Random.secure();
    return String.fromCharCodes(
      Iterable.generate(8, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))),
    );
  }

  // 暗号化に使う「合言葉」を生成
  String _generateSecretKey() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789';
    final rnd = Random.secure();
    return String.fromCharCodes(
      Iterable.generate(12, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))),
    );
  }

  // テキストを暗号化する処理
  String _encryptText(String plainText, String password) {
    final keyString = password.padRight(32, '0').substring(0, 32);
    final key = encrypt.Key.fromUtf8(keyString);
    final iv = encrypt.IV.fromLength(16);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));
    final encrypted = encrypter.encrypt(plainText, iv: iv);
    return '${iv.base64}:${encrypted.base64}';
  }

  Future<void> _shareText() async {
    final historyProvider =
        Provider.of<HistoryProvider>(context, listen: false);
    final settingsProvider =
        Provider.of<SettingsProvider>(context, listen: false);

    final String text = _textController.text.trim();

    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('共有するテキストを入力してください。')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _generatedCode = null;
    });

    String? authCode;
    if (settingsProvider.twoFactorEnabled) {
      authCode = await showDialog<String>(
        context: context,
        builder: (_) => const SenderAuthCodeDialog(),
        barrierDismissible: false,
      );
      if (authCode == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }
    }

    final String secretKey = _generateSecretKey();
    final String code = _generateCode();
    final String encryptedText = _encryptText(text, secretKey);

    final dataToSave = {
      'encrypted_text': encryptedText,
      'secret_key': secretKey,
      'timestamp': FieldValue.serverTimestamp(),
      if (authCode != null) 'auth_code': authCode,
    };

    try {
      await _firestore.collection('shared_texts').doc(code).set(dataToSave);
      await historyProvider.addSendHistory(text, code);

      if (mounted) {
        setState(() {
          _generatedCode = code;
        });
        await Clipboard.setData(ClipboardData(text: code));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('パスコード "$code" をコピーしました。')),
        );
      }
    } catch (e) {
      debugPrint("Firestore 保存エラー: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('エラーが発生しました。もう一度お試しください。')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _textController,
              decoration: const InputDecoration(
                labelText: "共有するテキストを入力",
                border: OutlineInputBorder(),
              ),
              maxLines: 5,
            ),
            const SizedBox(height: 20),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else
              ElevatedButton(
                onPressed: _shareText,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  textStyle: const TextStyle(fontSize: 16),
                ),
                child: const Text("パスコードを生成"),
              ),
            if (_generatedCode != null) ...[
              const Divider(height: 40),
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 8, 16), // 右側の余白を調整
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("パスコード (相手に伝える)",
                          style: Theme.of(context).textTheme.titleSmall),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.vpn_key,
                              size: 20,
                              color: Theme.of(context).colorScheme.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SelectableText(
                              _generatedCode!,
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                          ),
                          // ★★★ ここにコピーボタンを追加しました ★★★
                          IconButton(
                            icon: const Icon(Icons.copy, size: 22.0),
                            tooltip: 'コピー',
                            onPressed: () {
                              Clipboard.setData(
                                  ClipboardData(text: _generatedCode!));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('パスコードをコピーしました')),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
