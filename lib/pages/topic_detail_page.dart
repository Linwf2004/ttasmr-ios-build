import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/config.dart';
import '../services/api_service.dart';
import '../services/bili_api.dart';
import '../widgets/video_grid_card.dart';
import 'player_page.dart';

/// 专题/分类详情页（推荐页的卡片点进来）。
class TopicDetailPage extends StatefulWidget {
  const TopicDetailPage({
    Key? key,
    required this.title,
    required this.keyword,
  }) : super(key: key);

  final String title;
  final String keyword;

  @override
  State<TopicDetailPage> createState() => _TopicDetailPageState();
}

class _TopicDetailPageState extends State<TopicDetailPage> {
  bool _loading = true;
  String? _error;
  List<BiliVideo> _list = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = context.read<ApiService>();
      final list = await api.search(widget.keyword, page: 1);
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
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(widget.title, style: const TextStyle(fontSize: 15)),
        iconTheme: const IconThemeData(color: AppTheme.textPrimary),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(AppTheme.accent)),
            )
          : _error != null
              ? Center(
                  child: Text(_error!,
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 12)),
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 90),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.68,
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
