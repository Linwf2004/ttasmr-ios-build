import 'package:flutter/material.dart';
import '../config/config.dart';
import '../widgets/common_app_bar.dart';

/// 对应 package:ttasmr/pages/message_page.dart。
class MessagePage extends StatelessWidget {
  const MessagePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: CommonAppBar(title: '消息'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _tile(Icons.campaign_outlined, '系统公告', '暂无新公告'),
          const SizedBox(height: 10),
          _tile(Icons.comment_outlined, '评论与回复', '暂无新消息'),
          const SizedBox(height: 10),
          _tile(Icons.favorite_border, '赞与收藏', '暂无新消息'),
        ],
      ),
    );
  }

  Widget _tile(IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.accent, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: AppTheme.textPrimary, fontSize: 14)),
                const SizedBox(height: 3),
                Text(subtitle,
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 11)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.white24, size: 18),
        ],
      ),
    );
  }
}
