import 'package:flutter/material.dart';
import '../config/config.dart';
import '../widgets/common_app_bar.dart';

/// 对应 package:ttasmr/pages/helper_list_page.dart + helper_photo_page.dart。
/// 帮助与教程列表；源 APK 的文案包括
/// "小提示: 音频下载完成后定时播放更稳定"、"播放前请戴上耳机"、"调至合适音量使用"。
class HelperListPage extends StatelessWidget {
  const HelperListPage({Key? key}) : super(key: key);

  static const _items = [
    ['播放前请戴上耳机', '调至合适音量使用，避免长时间大音量损伤听力。'],
    ['小提示: 音频下载完成后定时播放更稳定', '建议先在 Wi-Fi 下下载，再使用定时关闭功能。'],
    ['后台稳定播放', '点击前往设置勾选"后台稳定播放"，锁屏后仍可持续播放。'],
    ['绑定邮箱作用?', '一个账号只可以绑定一个邮箱；绑定后可恢复收藏与历史记录。'],
    ['如何删除历史记录', '在"历史记录"页内长按条目即可删除。'],
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: CommonAppBar(title: '帮助与教程'),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) => Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_items[i][0],
                  style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text(_items[i][1],
                  style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                      height: 1.6)),
            ],
          ),
        ),
      ),
    );
  }
}

/// 对应 helper_photo_page.dart（帮助图文详情）。
class HelperPhotoPage extends StatelessWidget {
  final String? title;
  final String? imageUrl;

  const HelperPhotoPage({Key? key, this.title, this.imageUrl}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: CommonAppBar(title: title ?? '帮助'),
      body: Center(
        child: imageUrl != null && imageUrl!.isNotEmpty
            ? InteractiveViewer(
                child: Image.network(
                  imageUrl!,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                      Icons.broken_image_outlined,
                      color: Colors.white24,
                      size: 60),
                ),
              )
            : const Text('暂无图片',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
      ),
    );
  }
}
