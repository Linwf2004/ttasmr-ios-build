import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/config.dart';
import '../services/api_service.dart';
import '../services/bili_api.dart';
import '../widgets/video_grid_card.dart';
import 'player_page.dart';

/// 视频页。截图：两列/三列视频网格，带时长角标。
class VideoPage extends StatefulWidget {
  const VideoPage({Key? key}) : super(key: key);

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage>
    with AutomaticKeepAliveClientMixin {
  bool _loading = true;
  String? _error;
  List<BiliVideo> _list = [];

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = context.read<ApiService>();
      final list = await api.search('ASMR 视频', page: 1);
      if (!mounted) return;
      setState(() {
        _list = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(
            strokeWidth: 2, valueColor: AlwaysStoppedAnimation(AppTheme.accent)),
      );
    }
    if (_error != null) {
      return Center(
        child: Text(_error!,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      color: AppTheme.accent,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 90),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 10,
          childAspectRatio: 0.70,
        ),
        itemCount: _list.length,
        itemBuilder: (context, i) {
          final v = _list[i];
          return VideoGridCard(
            video: v,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PlayerPage(
                  bvid: v.bvid,
                  title: v.title,
                  cover: v.cover,
                  author: v.author,
                  durationSeconds: v.duration,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
