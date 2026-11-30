import 'package:flutter/material.dart';
import '../common/global.dart';
import '../config/config.dart';
import '../config/service_url.dart';
import '../services/api_service.dart';
import '../services/app_service.dart';
import 'index_page.dart';

/// 对应 package:ttasmr/pages/start_page.dart。
/// 安卓端 SplashActivity 之后进入 MainActivity（Flutter），这里做同样的启动页 →
/// 检查更新（update_dialog）→ 首页 的逻辑。
class StartPage extends StatefulWidget {
  const StartPage({Key? key}) : super(key: key);

  @override
  State<StartPage> createState() => _StartPageState();
}

class _StartPageState extends State<StartPage> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await Future.delayed(const Duration(milliseconds: 900));

    // 拉取 app_config（公告、免广告天数、跳过广告秒数等）
    final app = AppService();
    await app.loadConfig();

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const IndexPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 启动图（安卓 SplashActivity 用的 ic_launcher）
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'images/default.jpg',
                width: 96,
                height: 96,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              '天天静听',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'v${Global.appVersion}',
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 36),
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(AppTheme.accent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
