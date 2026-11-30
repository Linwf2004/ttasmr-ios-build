import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../common/app_config.dart';
import '../common/global.dart';
import '../config/config.dart';
import '../services/app_service.dart';
import '../providers/setting.dart';
import '../widgets/common_app_bar.dart';
import '../dialog/set_timer_close_dialog.dart';
import '../dialog/update_dialog.dart';
import 'helper_list_page.dart';
import 'feedback_page.dart';

/// 对应 package:ttasmr/pages/setting_page.dart。
/// 开关项名称取自 libapp.so：后台稳定播放 / 跟随系统主题 / 允许移动网络 /
/// 自动清理广告下载文件 / 任务引导 / 免广告天数。
class SettingPage extends StatelessWidget {
  const SettingPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final setting = context.watch<SettingProvider>();

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: CommonAppBar(title: '设置'),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _section('播放'),
          _switch('后台稳定播放', '点击前往设置勾选"后台稳定播放"',
              setting.data.backgroundStable,
              (v) => setting.setBackgroundStable(v)),
          _switch('允许移动网络下载', '关闭后仅在 Wi-Fi 下下载',
              setting.data.allowCellular, (v) => setting.setAllowCellular(v)),
          _switch('自动播放', '进入详情页自动开始播放',
              setting.data.autoPlay, (v) => setting.setAutoPlay(v)),
          ListTile(
            title: const Text('定时关闭',
                style: TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
            trailing: Text(
              setting.data.timerCloseMinutes > 0
                  ? '${setting.data.timerCloseMinutes} 分钟'
                  : '未开启',
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
            onTap: () => showDialog(
              context: context,
              builder: (_) => const SetTimerCloseDialog(),
            ),
          ),
          _section('外观'),
          _switch('跟随系统主题', '', setting.data.followSystemTheme,
              (v) => setting.setFollowSystemTheme(v)),
          ListTile(
            title: const Text('播放速度',
                style: TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
            trailing: Text('${setting.data.playSpeed / 100}x',
                style: const TextStyle(
                    color: AppTheme.textSecondary, fontSize: 12)),
            onTap: null,
          ),
          _section('其他'),
          ListTile(
            title: const Text('自动清理广告下载文件',
                style: TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
            subtitle: const Text('但是免广告天数未增加', style: TextStyle(
                color: AppTheme.textSecondary, fontSize: 11)),
            trailing: const Icon(Icons.chevron_right, color: Colors.white24, size: 18),
            onTap: () {},
          ),
          ListTile(
            title: const Text('帮助与教程',
                style: TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
            trailing: const Icon(Icons.chevron_right, color: Colors.white24, size: 18),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HelperListPage()),
            ),
          ),
          ListTile(
            title: const Text('意见反馈',
                style: TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
            trailing: const Icon(Icons.chevron_right, color: Colors.white24, size: 18),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FeedbackPage()),
            ),
          ),
          ListTile(
            title: const Text('检查更新',
                style: TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
            trailing: const Icon(Icons.chevron_right, color: Colors.white24, size: 18),
            onTap: () => showDialog(
              context: context,
              builder: (_) => const UpdateDialog(),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              '免广告天数：${AppService.config.maxVideoRewardNum ?? 0}',
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              'v${Global.appVersion} (${Global.buildNumber})',
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _section(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
        child: Text(t,
            style: const TextStyle(
                color: AppTheme.accent,
                fontSize: 12,
                fontWeight: FontWeight.w600)),
      );

  Widget _switch(String title, String sub, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      activeColor: AppTheme.accent,
      title: Text(title,
          style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
      subtitle: sub.isEmpty
          ? null
          : Text(sub,
              style: const TextStyle(
                  color: AppTheme.textSecondary, fontSize: 11)),
    );
  }
}
