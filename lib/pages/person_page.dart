import 'package:flutter/material.dart';
import '../config/config.dart';
import '../services/common_service.dart';
import '../widgets/common_app_bar.dart';
import '../dialog/dialogs.dart';
import 'collect_page.dart';
import 'download_page.dart';
import 'history_page.dart';

/// 对应 package:ttasmr/pages/person_page.dart + model/person_page_info.dart。
/// 源 APK 文案：`我的`头像右边点击编辑按钮 / 进入我的资料页面 / 点击昵称 /
/// 性别即可更改资料。
class PersonPage extends StatelessWidget {
  const PersonPage({Key? key, this.embedded = false}) : super(key: key);

  /// embedded=true 时嵌在首页 Tab 里，不显示返回按钮。
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final name = CommonService.userName.isEmpty ? '点击登录' : CommonService.userName;
    final avatar = CommonService.userAvatar;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: embedded ? null : CommonAppBar(title: '我的'),
      body: ListView(
        children: [
          const SizedBox(height: 10),
          Center(
            child: Column(
              children: [
                ClipOval(
                  child: SizedBox(
                    width: 82,
                    height: 82,
                    child: avatar.isNotEmpty
                        ? Image.network(avatar,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                Image.asset('logos/common/sex-male.png', fit: BoxFit.cover))
                        : Image.asset('logos/common/sex-male.png', fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () => showDialog(
                    context: context,
                    builder: (_) => ModifyUserNameDialog(current: CommonService.userName),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(name,
                          style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(width: 6),
                      Image.asset('logos/common/edit.png',
                          width: 16, height: 16, color: AppTheme.textSecondary),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                const Text('`我的`头像右边点击编辑按钮',
                    style: TextStyle(
                        color: AppTheme.textSecondary, fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _stat('收藏', () => _go(context, const CollectPage())),
                _stat('下载', () => _go(context, const DownloadPage())),
                _stat('历史', () => _go(context, const HistoryPage())),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _tile(Icons.mail_outline, '绑定邮箱', () {}),
          _tile(Icons.info_outline, '关于', () {}),
        ],
      ),
    );
  }

  void _go(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  Widget _stat(String label, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 5),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text('0',
                  style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(label,
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tile(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.textPrimary, size: 21),
      title: Text(title,
          style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
      trailing: const Icon(Icons.chevron_right, color: Colors.white24, size: 18),
      onTap: onTap,
    );
  }
}
