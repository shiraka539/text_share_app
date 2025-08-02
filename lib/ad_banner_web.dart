// ad_banner_web.dart
import 'package:flutter/material.dart';

class AdBanner extends StatelessWidget {
  const AdBanner({super.key});

  @override
  Widget build(BuildContext context) {
    // Web環境では広告を表示しない
    return SizedBox.shrink();
  }
}
