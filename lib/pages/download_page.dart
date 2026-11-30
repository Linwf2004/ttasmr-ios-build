import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/config.dart';
import '../model/video.dart';
import '../services/api_service.dart';
import '../widgets/common_app_bar.dart';
import '../widgets/video_list_view.dart';

/// 对应 package:ttasmr/pages/download_page.dart。
/// 安卓端用 flutter_downloader 存到
/// /sdcard/Android/data/com.chen.ttasmr/files/TTDownload/，
/// iOS 侧改存沙盒 Documents/TTDownload（见 Global.downloadDir）。
class DownloadPage extends StatefulWidget {
  const DownloadPage({Key? key}) : super(key: key);

  @override
  State<DownloadPage> createState() => _DownloadPageState();
}

class _DownloadPageState extends State<DownloadPage> {
  List<Video> _list = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = context.read<ApiService>();
    final res = await api.getRecommendList(page: 1);
    if (!mounted) return;
    setState(() {
      _list = res.list<Video>(Video.fromJson);
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: CommonAppBar(title: '下载管理'),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(AppTheme.accent),
              ),
            )
          : VideoListView(list: _list, emptyText: '暂无下载任务'),
    );
  }
}
