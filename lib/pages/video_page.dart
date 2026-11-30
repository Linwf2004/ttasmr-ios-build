import 'package:flutter/material.dart';
import '../config/config.dart';
import '../widgets/common_app_bar.dart';

/// 对应 package:ttasmr/pages/video_page.dart + video_list_page.dart。
/// 安卓端有独立的 VideoPreviewActivity（launchMode=singleTask,
/// screenOrientation=portrait）承载视频预览，iOS 侧用同等页面替代。
class VideoPage extends StatelessWidget {
  final String? url;
  final String? title;

  const VideoPage({Key? key, this.url, this.title}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: Text(title ?? '视频', style: const TextStyle(fontSize: 14)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.play_circle_outline, size: 72, color: Colors.white24),
            const SizedBox(height: 16),
            Text(
              url ?? '该视频无法正常播放\n可能已被植入木马或广告弹窗等恶意代码',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: AppTheme.textSecondary, fontSize: 13, height: 1.7),
            ),
          ],
        ),
      ),
    );
  }
}

/// 对应 video_list_page.dart。
class VideoListPage extends StatelessWidget {
  const VideoListPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: CommonAppBar(title: '视频'),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('logos/player/video.png',
                width: 56, height: 56, color: AppTheme.textSecondary),
            const SizedBox(height: 14),
            const Text('暂无视频内容',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
