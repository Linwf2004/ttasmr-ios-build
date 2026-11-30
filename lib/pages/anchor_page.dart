import 'package:flutter/material.dart';
import '../config/config.dart';
import '../widgets/common_app_bar.dart';

/// 对应 package:ttasmr/pages/anchor_page.dart + recommend_page.dart 中的
/// 直播间入口。安卓端接入穿山甲直播插件（com.byted.live.lite），iOS 无对应。
class AnchorPage extends StatelessWidget {
  const AnchorPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: CommonAppBar(title: '主播'),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.verified_outlined, size: 56, color: Colors.white24),
            const SizedBox(height: 14),
            const Text('直播功能在 iOS 端未接入',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
            const SizedBox(height: 6),
            const Text('安卓端由 com.byted.live.lite 提供',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
