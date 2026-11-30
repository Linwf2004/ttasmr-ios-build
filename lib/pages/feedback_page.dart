import 'package:flutter/material.dart';
import '../config/config.dart';
import '../widgets/common_app_bar.dart';

/// 对应 package:ttasmr/pages/feedback_page.dart。
/// 源 APK 的文案："十分感谢你的反馈!"、"建议采用下面邮箱方式反馈"、
/// "可直接回复用户邮件进行解答"、"点击下面邮箱可直接唤起邮箱应用"。
class FeedbackPage extends StatelessWidget {
  static const String supportEmail = 'support@90us.net';

  const FeedbackPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: CommonAppBar(title: '意见反馈'),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('十分感谢你的反馈!',
                style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            const Text('建议采用下面邮箱方式反馈',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
            const SizedBox(height: 6),
            const Text('可直接回复用户邮件进行解答',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
            const SizedBox(height: 22),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.card,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('联系邮箱',
                      style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 11)),
                  const SizedBox(height: 6),
                  const SelectableText(supportEmail,
                      style: TextStyle(color: AppTheme.accent, fontSize: 15)),
                  const SizedBox(height: 8),
                  const Text('点击下面邮箱可直接唤起邮箱应用',
                      style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 11)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              '你遇到的问题或者你对本产品的建议',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.card,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const TextField(
                  maxLines: null,
                  expands: true,
                  style: TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: '描述你遇到的问题…',
                    hintStyle: TextStyle(
                        color: AppTheme.textSecondary, fontSize: 13),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(23)),
                ),
                onPressed: () {},
                child: const Text('提交',
                    style: TextStyle(fontSize: 15, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
