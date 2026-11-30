import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/config.dart';
import '../services/api_service.dart';
import '../services/bili_api.dart';
import '../widgets/video_grid_card.dart';
import '../widgets/liquid_glass.dart';
import 'player_page.dart';
import 'author_page.dart';
import 'topic_detail_page.dart';

/// 推荐页。还原截图的四个区块：
///   1) 推荐专题（横向卡片）
///   2) 每日推荐（热门接口）
///   3) 按作者分组
///   4) 分类区（口腔音/摩擦音/耳语）
class RecommendPage extends StatefulWidget {
  const RecommendPage({Key? key}) : super(key: key);

  @override
  State<RecommendPage> createState() => _RecommendPageState();
}

class _RecommendPageState extends State<RecommendPage>
    with AutomaticKeepAliveClientMixin {
  bool _loading = true;
  String? _error;
  List<BiliVideo> _daily = [];
  final Map<String, List<BiliVideo>> _sections = {};

  static const _topics = [
    {'title': '恶龙咆哮合集', 'keyword': 'ASMR 恶龙咆哮', 'count': 149},
    {'title': '触发音合集', 'keyword': 'ASMR 触发音', 'count': 1631},
    {'title': '撒娇音合集', 'keyword': 'ASMR 撒娇', 'count': 820},
  ];

  static const _authorSections = ['恩七不甜', '轩子', '秋水助眠'];
  static const _categorySections = ['口腔音', '摩擦音', '耳语'];

  @override
  bool get wantKeepAlive => true;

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
    final api = context.read<ApiService>();
    try {
      // 每日推荐用 popular（无需签名，稳定）
      List<BiliVideo> daily;
      try {
        daily = await api.bili.popular(page: 1, size: 20);
      } catch (_) {
        daily = await api.search('ASMR 助眠', page: 1);
      }

      final sections = <String, List<BiliVideo>>{};
      for (final a in _authorSections) {
        try {
          sections[a] = await api.search('ASMR $a', page: 1);
        } catch (_) {
          sections[a] = [];
        }
      }
      for (final c in _categorySections) {
        try {
          sections[c] = await api.search('ASMR $c', page: 1);
        } catch (_) {
          sections[c] = [];
        }
      }
      if (!mounted) return;
      setState(() {
        _daily = daily;
        _sections
          ..clear()
          ..addAll(sections);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '$e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation(AppTheme.accent),
        ),
      );
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, color: Colors.white24, size: 48),
              const SizedBox(height: 14),
              Text(_error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 12)),
              const SizedBox(height: 16),
              TextButton(
                onPressed: _load,
                child: const Text('重试',
                    style: TextStyle(color: AppTheme.accent)),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      color: AppTheme.accent,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          _sectionHeader('推荐专题', trailing: '更多'),
          _topicRow(),
          const SizedBox(height: 6),
          _sectionHeader('每日推荐', trailing: '最新 >'),
          _grid(_daily.take(6).toList(), columns: 2),
          for (final a in _authorSections) ...[
            _sectionHeader(a, trailing: '更多 >'),
            _grid((_sections[a] ?? []).take(3).toList(), columns: 3),
          ],
          for (final c in _categorySections) ...[
            _sectionHeader(c, trailing: '更多 >'),
            _grid((_sections[c] ?? []).take(3).toList(), columns: 3),
          ],
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, {String? trailing}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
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
                    color: AppTheme.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _topicRow() {
    return SizedBox(
      height: 132,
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
              padding: const EdgeInsets.all(8),
              child: SizedBox(
                width: 176,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          for (var k = 0; k < 3; k++)
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(right: k < 2 ? 4 : 0),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: _thumbAt(i * 3 + k),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(t['title'] as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: AppTheme.textPrimary, fontSize: 13)),
                    const SizedBox(height: 3),
                    Text('共${t['count']}个音频',
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 11)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _thumbAt(int idx) {
    if (idx >= _daily.length) return Container(color: AppTheme.card);
    final url = _daily[idx].cover;
    if (url.isEmpty) return Container(color: AppTheme.card);
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(color: AppTheme.card),
    );
  }

  Widget _grid(List<BiliVideo> list, {int columns = 3}) {
    if (list.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Text('暂无内容',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: 12,
        crossAxisSpacing: 10,
        childAspectRatio: columns == 2 ? 0.90 : 0.68,
      ),
      itemCount: list.length,
      itemBuilder: (context, i) {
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
          onAuthorTap: v.authorMid > 0
              ? () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AuthorPage(
                        mid: v.authorMid,
                        name: v.author,
                        avatar: v.cover,
                      ),
                    ),
                  )
              : null,
        );
      },
    );
  }
}
