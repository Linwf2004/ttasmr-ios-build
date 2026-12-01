import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/config.dart';
import '../services/content_repo.dart';
import '../widgets/video_grid_card.dart';
import '../widgets/liquid_glass.dart';
import 'player_page.dart';
import 'topic_detail_page.dart';

/// 推荐页。
///
/// 数据流：ContentRepo（17 关键词 × 多页聚合，去重+相关性过滤）
/// 顶部专题横滑 + 下方大网格无限滚动（可加载上千条 ASMR 助眠内容）。
class RecommendPage extends StatefulWidget {
  const RecommendPage({Key? key}) : super(key: key);

  @override
  State<RecommendPage> createState() => _RecommendPageState();
}

class _RecommendPageState extends State<RecommendPage>
    with AutomaticKeepAliveClientMixin {
  final _scroll = ScrollController();

  static const _topics = [
    {'title': 'ASMR 合集', 'keyword': 'ASMR', 'count': 1000},
    {'title': '助眠专区', 'keyword': '助眠', 'count': 1000},
    {'title': '白噪音', 'keyword': '白噪音', 'count': 1000},
    {'title': '哄睡轻语', 'keyword': '哄睡', 'count': 1000},
  ];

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

    return Column(
      children: [
        _sectionHeader('推荐专题', trailing: '${repo.count} 个音频'),
        _topicRow(),
        const SizedBox(height: 4),
        _sectionHeader('每日推荐', trailing: '下拉加载更多'),
        Expanded(
          child: list.isEmpty
              ? repo.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(AppTheme.accent)),
                    )
                  : Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.cloud_off,
                              size: 44, color: Colors.white24),
                          const SizedBox(height: 10),
                          Text(repo.error ?? '暂无内容',
                              style: const TextStyle(
                                  color: AppTheme.textSecondary, fontSize: 12)),
                          const SizedBox(height: 10),
                          TextButton(
                            onPressed: () => repo.loadInitial(),
                            child: const Text('重试',
                                style: TextStyle(color: AppTheme.accent)),
                          ),
                        ],
                      ),
                    )
              : RefreshIndicator(
                  onRefresh: () => repo.loadInitial(),
                  color: AppTheme.accent,
                  child: GridView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 100),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.86,
                    ),
                    itemCount: list.length + 1,
                    itemBuilder: (context, i) {
                      if (i >= list.length) {
                        return _loadMoreIndicator(repo);
                      }
                      final v = list[i];
                      return VideoGridCard(
                        video: v,
                        showDuration: true,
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
                ),
        ),
      ],
    );
  }

  Widget _loadMoreIndicator(ContentRepo repo) {
    if (!repo.hasMore) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('已加载全部',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
        ),
      );
    }
    if (repo.isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
                strokeWidth: 2, valueColor: AlwaysStoppedAnimation(AppTheme.accent)),
          ),
        ),
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: TextButton(
          onPressed: () => repo.loadMore(),
          child: const Text('加载更多',
              style: TextStyle(color: AppTheme.accent, fontSize: 12)),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, {String? trailing}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600)),
          if (trailing != null)
            Text(trailing,
                style: const TextStyle(
                    color: AppTheme.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _topicRow() {
    return SizedBox(
      height: 118,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: _topics.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final t = _topics[i];
          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TopicDetailPage(
                  title: t['title'] as String,
                  keyword: t['keyword'] as String,
                ),
              ),
            ),
            child: LiquidGlass(
              radius: 14,
              blur: 10,
              tintOpacity: 0.16,
              elevate: false,
              padding: const EdgeInsets.all(10),
              child: SizedBox(
                width: 150,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      [Icons.graphic_eq, Icons.nightlight_round, Icons.cloud,
                        Icons.record_voice_over][i % 4],
                      color: AppTheme.accent,
                      size: 28,
                    ),
                    const SizedBox(height: 8),
                    Text(t['title'] as String,
                        style: const TextStyle(
                            color: AppTheme.textPrimary, fontSize: 13)),
                    const SizedBox(height: 3),
                    Text('${t['count']} 个音频',
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 10)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
