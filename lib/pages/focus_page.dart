import 'package:flutter/material.dart';
import '../config/config.dart';
import '../widgets/common_app_bar.dart';
import 'author_page.dart';

/// 对应 package:ttasmr/pages/focus_page.dart（我的关注）。
class FocusPage extends StatelessWidget {
  const FocusPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: CommonAppBar(title: '我的关注'),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.person_add_alt, size: 56, color: Colors.white24),
            const SizedBox(height: 14),
            const Text('还没有关注的作者',
                style:
                    TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
            const SizedBox(height: 18),
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AuthorPage(
                    mid: 0,
                    name: 'ASMR',
                  ),
                ),
              ),
              child: const Text('随便看看',
                  style: TextStyle(color: AppTheme.accent, fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }
}
