import 'package:flutter/material.dart';
import '../config/config.dart';
import '../common/global.dart';
import 'collect_page.dart';
import 'download_page.dart';
import 'history_page.dart';
import 'message_page.dart';
import 'setting_page.dart';
import 'feedback_page.dart';
import 'person_page.dart';

/// 对应 package:ttasmr/pages/drawer_page.dart + widgets/drawer_item.dart。
class DrawerPage extends StatelessWidget {
  const DrawerPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppTheme.primary,
      child: SafeArea(
        child: Column(
          children: [
            _header(context),
            const Divider(height: 1, color: Colors.white12),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  DrawerItem(
                    icon: Icons.favorite_border,
                    label: '我的收藏',
                    onTap: () => _go(context, const CollectPage()),
                  ),
                  DrawerItem(
                    icon: Icons.download_outlined,
                    label: '下载管理',
                    onTap: () => _go(context, const DownloadPage()),
                  ),
                  DrawerItem(
                    icon: Icons.history,
                    label: '历史记录',
                    onTap: () => _go(context, const HistoryPage()),
                  ),
                  DrawerItem(
                    icon: Icons.message_outlined,
                    label: '消息',
                    onTap: () => _go(context, const MessagePage()),
                  ),
                  const Divider(height: 1, color: Colors.white12),
                  DrawerItem(
                    icon: Icons.settings_outlined,
                    label: '设置',
                    onTap: () => _go(context, const SettingPage()),
                  ),
                  DrawerItem(
                    icon: Icons.feedback_outlined,
                    label: '意见反馈',
                    onTap: () => _go(context, const FeedbackPage()),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'v${Global.appVersion}',
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _go(BuildContext context, Widget page) {
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  Widget _header(BuildContext context) {
    return InkWell(
      onTap: () => _go(context, const PersonPage()),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
        child: Row(
          children: [
            ClipOval(
              child: Image.asset(
                'logos/common/sex-male.png',
                width: 54,
                height: 54,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '点击登录',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '登录后可同步收藏与历史',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
          ],
        ),
      ),
    );
  }
}

/// 对应 package:ttasmr/widgets/drawer_item.dart。
class DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const DrawerItem({Key? key, required this.icon, required this.label, this.onTap})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.textPrimary, size: 22),
      title: Text(label, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 15)),
      trailing: const Icon(Icons.chevron_right, color: Colors.white24, size: 18),
      onTap: onTap,
    );
  }
}
