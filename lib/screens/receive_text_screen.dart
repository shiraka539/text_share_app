// lib/screens/receive_text_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../providers/history_provider.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import '../widgets/receiver_auth_dialog.dart';

class ReceiveTextScreen extends StatefulWidget {
  const ReceiveTextScreen({super.key});
  @override
  ReceiveTextScreenState createState() => ReceiveTextScreenState();
}

class ReceiveTextScreenState extends State<ReceiveTextScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _codeController = TextEditingController();
  String _receivedText = "";
  bool _isLoading = false;

  // 復号処理 (変更なし)
  String _decryptText(String encryptedText, String password) {
    try {
      final keyString = password.padRight(32, '0').substring(0, 32);
      final key = encrypt.Key.fromUtf8(keyString);
      final parts = encryptedText.split(':');
      final iv = encrypt.IV.fromBase64(parts[0]);
      final encrypter = encrypt.Encrypter(encrypt.AES(key));
      final decrypted = encrypter.decrypt64(parts[1], iv: iv);
      return decrypted;
    } catch (e) {
      throw Exception("復号に失敗しました。データが破損している可能性があります。");
    }
  }

  Future<void> _fetchText() async {
    final historyProvider =
        Provider.of<HistoryProvider>(context, listen: false);
    final String code = _codeController.text.trim();

    if (code.isEmpty) {
      setState(() {
        _receivedText = "⚠ パスコードを入力してください。";
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _receivedText = "";
    });

    try {
      final docRef = _firestore.collection('shared_texts').doc(code);
      final doc = await docRef.get();

      // ★★★ 変更点 ★★★
      // ドキュメントや必要なフィールドが存在するかチェック
      if (!doc.exists ||
          !doc.data()!.containsKey('encrypted_text') ||
          !doc.data()!.containsKey('secret_key')) {
        setState(() => _receivedText = "⚠ 無効なパスコードです。");
        return;
      }

      if (doc.data()!.containsKey('auth_code')) {
        final expectedCode = doc.get('auth_code') as String;
        final verified = await showDialog<bool>(
          context: context,
          builder: (_) => ReceiverAuthCodeDialog(expectedCode: expectedCode),
          barrierDismissible: false,
        );
        if (verified != true) {
          setState(() => _receivedText = "⚠ 認証に失敗しました。");
          return;
        }
      }

      // Firestoreから「暗号化されたテキスト」と「合言葉」を取得
      final encryptedText = doc.get('encrypted_text') as String;
      final secretKey = doc.get('secret_key') as String;

      // 取得した合言葉を使って復号
      final decryptedText = _decryptText(encryptedText, secretKey);

      setState(() {
        _receivedText = decryptedText;
      });
      await historyProvider.addReceiveHistory(decryptedText, code);

      await docRef.delete();
    } on Exception catch (e) {
      setState(() {
        _receivedText = "⚠ ${e.toString().replaceAll("Exception: ", "")}";
      });
    } catch (e) {
      debugPrint("Firestore 読み込みエラー: $e");
      setState(() {
        _receivedText = "⚠ エラーが発生しました。";
      });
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
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _codeController,
              decoration: const InputDecoration(
                labelText: "受け取るパスコードを入力",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            if (_isLoading)
              const CircularProgressIndicator()
            else
              ElevatedButton(
                onPressed: _fetchText,
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  textStyle: const TextStyle(fontSize: 16),
                ),
                child: const Text("テキストを取得"),
              ),
            const SizedBox(height: 24),
            if (_receivedText.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _receivedText.startsWith("⚠")
                      ? Colors.red.withOpacity(0.1)
                      : Theme.of(context).colorScheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                  border: _receivedText.startsWith("⚠")
                      ? Border.all(color: Colors.red)
                      : null,
                ),
                child: SelectableText(
                  _receivedText,
                  style: TextStyle(
                    color: _receivedText.startsWith("⚠")
                        ? Colors.red.shade900
                        : null,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
