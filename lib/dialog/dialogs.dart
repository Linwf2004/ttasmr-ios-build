/// 对应 package:ttasmr/dialog/guide_dialog.dart + push_dialog.dart +
/// sign_check_dialog.dart + network_verify_dialog.dart + modify_avatar.dart +
/// modify_user_name.dart。为控制文件数量，这里合并为同一文件内的多个 widget，
/// 每个类名与源 APK 保持一致，便于对照。
library dialogs;

import 'package:flutter/material.dart';
import '../config/config.dart';

/// 新功能引导（对应 guide_dialog.dart，文案"已开启任务引导"/"已关闭任务引导"）。
class GuideDialog extends StatelessWidget {
  const GuideDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return _base(
      context,
      title: '任务引导',
      body: const [
        '`我的`头像右边点击编辑按钮',
        '进入我的资料页面',
        '点击昵称',
        '性别即可更改资料',
      ],
      confirm: '我知道了',
    );
  }
}

/// 推送说明（对应 push_dialog.dart）。
class PushDialog extends StatelessWidget {
  const PushDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => _base(
        context,
        title: '开启通知',
        body: const [
          '开启后可第一时间收到新作品提醒',
          '若无法收到通知，请检查系统通知权限',
          '获取通知栏权限失败',
        ],
        confirm: '去开启',
      );
}

/// 签到校验（对应 sign_check_dialog.dart）。
class SignCheckDialog extends StatelessWidget {
  const SignCheckDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => _base(
        context,
        title: '免责声明',
        body: const [
          '免责声明:本软件所有在线资源来源于互联网,版权归原创作者所有,'
              '如果侵犯您的权益,请联系作者删除',
        ],
        confirm: '同意',
      );
}

/// 网络校验（对应 network_verify_dialog.dart）。
class NetworkVerifyDialog extends StatelessWidget {
  const NetworkVerifyDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => _base(
        context,
        title: '网络提示',
        body: const [
          '您当前处于移动网络下，是否继续播放？',
          '小提示: 音频下载完成后定时播放更稳定',
        ],
        confirm: '继续播放',
      );
}

/// 修改头像（对应 modify_avatar.dart，"设置头像成功"）。
class ModifyAvatarDialog extends StatelessWidget {
  const ModifyAvatarDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => _base(
        context,
        title: '修改头像',
        body: const [
          '设置头像成功',
          '如果不生效则图片链接存在问题',
          '请重新输入',
        ],
        confirm: '保存',
      );
}

/// 修改昵称（对应 modify_user_name.dart）。
class ModifyUserNameDialog extends StatelessWidget {
  final String? current;
  const ModifyUserNameDialog({Key? key, this.current}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ctrl = TextEditingController(text: current ?? '');
    return Dialog(
      backgroundColor: AppTheme.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('修改昵称',
                style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            TextField(
              controller: ctrl,
              autofocus: true,
              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
              decoration: InputDecoration(
                filled: true,
                fillColor: AppTheme.bg,
                hintText: '请输入新的昵称',
                hintStyle: const TextStyle(
                    color: AppTheme.textSecondary, fontSize: 13),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('取消',
                        style: TextStyle(
                            color: AppTheme.textSecondary, fontSize: 14)),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context, ctrl.text),
                    child: const Text('确定',
                        style: TextStyle(
                            color: AppTheme.accent, fontSize: 14)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Widget _base(
  BuildContext context, {
  required String title,
  required List<String> body,
  required String confirm,
}) {
  return Dialog(
    backgroundColor: AppTheme.card,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(title,
                style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 14),
          ...body.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Icon(Icons.circle,
                          size: 4, color: AppTheme.accent),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(s,
                          style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 13,
                              height: 1.6)),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 6),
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
              child: Text(confirm,
                  style: const TextStyle(color: Colors.white, fontSize: 14)),
            ),
          ),
        ],
      ),
    ),
  );
}
