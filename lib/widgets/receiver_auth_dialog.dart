import 'package:flutter/material.dart';

class ReceiverAuthCodeDialog extends StatefulWidget {
  final String expectedCode;
  const ReceiverAuthCodeDialog({super.key, required this.expectedCode});
  @override
  ReceiverAuthCodeDialogState createState() => ReceiverAuthCodeDialogState();
}

class ReceiverAuthCodeDialogState extends State<ReceiverAuthCodeDialog> {
  final TextEditingController _controller = TextEditingController();
  bool _isVerifying = false;
  String? _errorMessage;
  int _attempts = 0;
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("認証コード入力（受信側）"),
      content: TextField(
        controller: _controller,
        keyboardType: TextInputType.number,
        maxLength: 4,
        decoration: InputDecoration(
          hintText: "4桁のコード",
          errorText: _errorMessage,
        ),
      ),
      actions: [
        ElevatedButton(
          onPressed: _isVerifying
              ? null
              : () {
                  setState(() {
                    _isVerifying = true;
                  });
                  if (_controller.text.trim() == widget.expectedCode) {
                    Navigator.of(context).pop(true);
                  } else {
                    _attempts++;
                    if (_attempts >= 3) {
                      Navigator.of(context).pop(false);
                    } else {
                      setState(() {
                        _errorMessage = "認証コードが正しくありません（残り${3 - _attempts}回）";
                        _isVerifying = false;
                      });
                    }
                  }
                },
          child: _isVerifying
              ? const CircularProgressIndicator()
              : const Text("確認"),
        ),
      ],
    );
  }
}
