import 'package:flutter/material.dart';

class AdBanner extends StatelessWidget {
  const AdBanner({super.key});
  @override
  Widget build(BuildContext context) {
    // 実際は Google Mobile Ads の BannerAd ウィジェットを利用するが、ここではダミー表示
    return Container(
      color: Colors.grey,
      child: const Center(child: Text("Ad Banner")),
    );
  }
}
