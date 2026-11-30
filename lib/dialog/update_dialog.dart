import 'package:flutter/material.dart';
import '../common/global.dart';
import '../config/config.dart';

/// 对应 package:ttasmr/dialog/update_dialog.dart。
/// 文案来自源 APK 资源表："该视频无法正常播放/可能已被植入木马或广告弹窗等恶意代码/
/// 请点击右下方按钮下载官方版本APP/需要首先卸载掉当前非官方版本" 一类提示，
/// 这里复用于版本更新提醒。
class UpdateDialog extends StatelessWidget {
  final String? version;
  final String? content;
  final VoidCallback? onUpdate;

  const UpdateDialog({Key? key, this.version, this.content, this.onUpdate})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.system_update_alt,
                color: AppTheme.accent, size: 38),
            const SizedBox(height: 14),
            const Text('发现新版本',
                style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(
              version != null ? '当前版本 v${Global.appVersion}，最新 v$version' : '当前已是最新版本 v${Global.appVersion}',
              style: const TextStyle(
                  color: AppTheme.textSecondary, fontSize: 13),
            ),
            if (content != null) ...[
              const SizedBox(height: 10),
              Text(content!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                      height: 1.6)),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 42,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(21)),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('我知道了',
                    style: TextStyle(color: Colors.white, fontSize: 14)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
