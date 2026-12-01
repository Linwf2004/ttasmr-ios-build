import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/config.dart';
import '../services/content_repo.dart';
import '../widgets/video_grid_card.dart';
import 'player_page.dart';

/// 视频页：ContentRepo 全量助眠内容的三列网格，无限滚动。
class VideoPage extends StatefulWidget {
  const VideoPage({Key? key}) : super(key: key);

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage>
    with AutomaticKeepAliveClientMixin {
  final _scroll = ScrollController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 600) {
        context.read<ContentRepo>().loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final repo = context.watch<ContentRepo>();
    final list = repo.list;

    if (list.isEmpty && repo.isLoading) {
      return const Center(
        child: CircularProgressIndicator(
            strokeWidth: 2, valueColor: AlwaysStoppedAnimation(AppTheme.accent)),
      );
    }

    return RefreshIndicator(
      onRefresh: () => repo.loadInitial(),
      color: AppTheme.accent,
      child: GridView.builder(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 100),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 10,
          childAspectRatio: 0.68,
        ),
        itemCount: list.length + (repo.hasMore ? 1 : 0),
        itemBuilder: (context, i) {
          if (i >= list.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(AppTheme.accent)),
                ),
              ),
            );
          }
          final v = list[i];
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
