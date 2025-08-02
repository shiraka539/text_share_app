import 'package:flutter/material.dart';

class SenderAuthCodeDialog extends StatefulWidget {
  const SenderAuthCodeDialog({super.key});
  @override
  SenderAuthCodeDialogState createState() => SenderAuthCodeDialogState();
}

class SenderAuthCodeDialogState extends State<SenderAuthCodeDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _errorMessage;
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("認証コード入力（送信側）"),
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
          onPressed: () {
            final input = _controller.text.trim();
            if (input.length == 4) {
              Navigator.of(context).pop(input);
            } else {
              setState(() {
                _errorMessage = "4桁のコードを入力してください";
              });
            }
          },
          child: const Text("確認"),
        ),
      ],
    );
  }
}
