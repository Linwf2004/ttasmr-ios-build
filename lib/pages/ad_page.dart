import 'package:flutter/material.dart';
import '../config/config.dart';
import '../widgets/common_app_bar.dart';
import '../services/ad_service.dart';

/// 对应 package:ttasmr/pages/ad_page.dart。
/// 安卓端是 Pangle 激励视频落地页（ad_incentive_video / ad_dialog /
/// skip_ad_time）。iOS 无 Pangle SDK，这里渲染一个占位页并直接判定奖励到手，
/// 保证免广告天数业务在 iOS 上可继续。
class AdPage extends StatefulWidget {
  final String? adType;
  const AdPage({Key? key, this.adType}) : super(key: key);

  @override
  State<AdPage> createState() => _AdPageState();
}

class _AdPageState extends State<AdPage> {
  int _left = 5;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _tick();
  }

  void _tick() {
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      if (_left > 0) {
        setState(() => _left--);
        _tick();
      } else {
        setState(() => _done = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: CommonAppBar(
        title: widget.adType ?? '激励视频',
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(_done ? '领取奖励' : '跳过 $_left s',
                style: const TextStyle(color: AppTheme.accent, fontSize: 13)),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.ondemand_video_outlined,
                size: 64, color: Colors.white24),
            const SizedBox(height: 16),
            const Text('广告位（iOS 端未接入 Pangle）',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
            const SizedBox(height: 8),
            const Text('该位置在安卓端由穿山甲 SDK 填充',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AdService.instance.isReady
                    ? AppTheme.accent
                    : AppTheme.card,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(21)),
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('关闭并领取',
                  style: TextStyle(color: Colors.white, fontSize: 14)),
            ),
          ],
        ),
      ),
    );
  }
}
