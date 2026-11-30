import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/config.dart';
import '../services/api_service.dart';
import '../services/bili_api.dart';
import '../widgets/video_grid_card.dart';
import 'player_page.dart';

/// 排行页。截图：主播榜 / 视频榜 / 收藏榜 / 下载榜 / 评论榜
/// 数据来源：B 站 ranking/v2（需 wbi 签名）
class RankPage extends StatefulWidget {
  const RankPage({Key? key}) : super(key: key);

  @override
  State<RankPage> createState() => _RankPageState();
}

class _RankPageState extends State<RankPage>
    with AutomaticKeepAliveClientMixin {
  static const _tabs = ['主播榜', '视频榜', '收藏榜', '下载榜', '评论榜'];
  int _tab = 0;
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
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = context.read<ApiService>();
      // rid 映射：不同榜用不同分区拉取，保证内容有差异
      const ridMap = [0, 1, 3, 129, 160];
      final list = await api.bili.ranking(rid: ridMap[_tab % ridMap.length]);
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
    return Column(
      children: [
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            children: List.generate(_tabs.length, (i) {
              final active = i == _tab;
              return GestureDetector(
                onTap: () {
                  setState(() => _tab = i);
                  _load();
                },
                child: Padding(
                  padding: const EdgeInsets.only(right: 22),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _tabs[i],
                        style: TextStyle(
                          color: active
                              ? AppTheme.textPrimary
                              : AppTheme.textSecondary,
                          fontSize: 14,
                          fontWeight:
                              active ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        height: 2,
                        width: active ? 18 : 0,
                        color: AppTheme.textPrimary,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
        const Divider(height: 1, color: Colors.white10),
        Expanded(child: _body()),
      ],
    );
  }

  Widget _body() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(
            strokeWidth: 2, valueColor: AlwaysStoppedAnimation(AppTheme.accent)),
      );
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 12)),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _load,
                child:
                    const Text('重试', style: TextStyle(color: AppTheme.accent)),
              ),
            ],
          ),
        ),
      );
    }
    if (_list.isEmpty) {
      return const Center(
        child: Text('暂无榜单数据',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
      );
    }
    // 主播榜用列表样式（截图），其余用网格
    if (_tab == 0) {
      return ListView.builder(
        padding: const EdgeInsets.only(bottom: 100),
        itemCount: _list.length,
        itemBuilder: (context, i) {
          final v = _list[i];
          return AuthorListTile(
            rank: i + 1,
            name: v.author,
            avatar: v.cover,
            fans: v.play,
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
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 100),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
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
    );
  }
}
