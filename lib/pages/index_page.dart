import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/config.dart';
import '../providers/player.dart';
import '../widgets/control_glass.dart';
import 'recommend_page.dart';
import 'video_page.dart';
import 'anchor_page.dart';
import 'rank_page.dart';
import 'person_page.dart';
import 'drawer_page.dart';
import 'search_page.dart';

/// 首页。
///
/// 布局：内容区（RepaintBoundary，作为玻璃的折射源）+ 浮在上面的控制层
///   - 顶部标题栏（玻璃）
///   - 底部 Tab 栏（shader 液态玻璃，折射下层内容）
///   - 迷你播放条（shader 液态玻璃）
class IndexPage extends StatefulWidget {
  const IndexPage({Key? key}) : super(key: key);

  @override
  State<IndexPage> createState() => _IndexPageState();
}

class _IndexPageState extends State<IndexPage> {
  int _index = 1;
  final _contentKey = GlobalKey();
  final _tabKey = GlobalKey();
  final _miniKey = GlobalKey();

  static const _tabs = [
    _TabItem('我的', Icons.person_outline, Icons.person),
    _TabItem('推荐', Icons.explore_outlined, Icons.explore),
    _TabItem('视频', Icons.play_circle_outline, Icons.play_circle),
    _TabItem('主播', Icons.mic_none, Icons.mic),
    _TabItem('排行', Icons.leaderboard_outlined, Icons.leaderboard),
  ];

  final _pages = const [
    PersonPage(embedded: true),
    RecommendPage(),
    VideoPage(),
    AnchorPage(),
    RankPage(),
  ];

  /// 获取某个控件相对内容区的左上角坐标。
  Offset _offsetInContent(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    final content = _contentKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || content == null || !box.hasSize) return Offset.zero;
    final global = box.localToGlobal(Offset.zero);
    final contentGlobal = content.localToGlobal(Offset.zero);
    return global - contentGlobal;
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    final tabH = 64.0 + bottom;
    final tabOffset = _offsetInContent(_tabKey);
    final miniOffset = _offsetInContent(_miniKey);

    return Scaffold(
      backgroundColor: AppTheme.bg,
      drawer: const DrawerPage(),
      extendBody: true,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // ===== 内容区（折射源）=====
          Positioned.fill(
            child: RepaintBoundary(
              key: _contentKey,
              child: Column(
                children: [
                  _topBar(),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: tabH + 44),
                      child: IndexedStack(index: _index, children: _pages),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ===== 控制层：迷你播放条 =====
          Positioned(
            left: 12,
            right: 12,
            bottom: tabH + 4,
            child: MiniPlayerBar(
              controlKey: _miniKey,
              backdropKey: _contentKey,
              offsetX: miniOffset.dx,
              offsetY: miniOffset.dy,
            ),
          ),

          // ===== 控制层：底部 Tab =====
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _GlassTabBar(
              controlKey: _tabKey,
              backdropKey: _contentKey,
              offsetX: tabOffset.dx,
              offsetY: tabOffset.dy,
              tabs: _tabs,
              index: _index,
              onTap: (i) => setState(() => _index = i),
            ),
          ),
        ],
      ),
    );
  }

  Widget _topBar() {
    return SizedBox(
      height: 46,
      child: Row(
        children: [
          Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(Icons.menu,
                  color: AppTheme.textPrimary, size: 24),
              onPressed: () => Scaffold.of(ctx).openDrawer(),
            ),
          ),
          const SizedBox(width: 4),
          const Text('天天静听',
              style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w600)),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.search,
                color: AppTheme.textPrimary, size: 23),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchPage()),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabItem {
  final String label;
  final IconData icon;
  final IconData active;
  const _TabItem(this.label, this.icon, this.active);
}

/// 底部 Tab 栏（shader 液态玻璃）。
class _GlassTabBar extends StatelessWidget {
  const _GlassTabBar({
    required this.controlKey,
    required this.backdropKey,
    required this.offsetX,
    required this.offsetY,
    required this.tabs,
    required this.index,
    required this.onTap,
  });

  final GlobalKey controlKey;
  final GlobalKey backdropKey;
  final double offsetX;
  final double offsetY;
  final List<_TabItem> tabs;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      key: controlKey,
      padding: EdgeInsets.fromLTRB(12, 8, 12, bottom > 0 ? bottom : 10),
      child: ControlGlass(
        backdropKey: backdropKey,
        offsetX: offsetX,
        offsetY: offsetY,
        radius: 30,
        refraction: 7.0,
        highlight: 0.55,
        tint: const Color(0x14FFFFFF),
        accent: AppTheme.accent,
        height: 56,
        child: Row(
          children: List.generate(tabs.length, (i) {
            final active = i == index;
            final t = tabs[i];
            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: active
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppTheme.accent.withOpacity(0.34),
                              AppTheme.accent.withOpacity(0.12),
                            ],
                          )
                        : null,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(active ? t.active : t.icon,
                          size: 20,
                          color: active
                              ? AppTheme.accent
                              : AppTheme.textSecondary),
                      const SizedBox(height: 2),
                      Text(t.label,
                          style: TextStyle(
                            fontSize: 10,
                            color: active
                                ? AppTheme.accent
                                : AppTheme.textSecondary,
                            fontWeight:
                                active ? FontWeight.w600 : FontWeight.normal,
                          )),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

/// 全局迷你播放条（shader 液态玻璃）。无播放内容时不占位。
class MiniPlayerBar extends StatelessWidget {
  const MiniPlayerBar({
    Key? key,
    this.controlKey,
    required this.backdropKey,
    required this.offsetX,
    required this.offsetY,
  }) : super(key: key);

  final GlobalKey? controlKey;
  final GlobalKey backdropKey;
  final double offsetX;
  final double offsetY;

  @override
  Widget build(BuildContext context) {
    return Consumer<PlayerProvider>(
      builder: (context, p, _) {
        final t = p.current;
        if (t == null) return const SizedBox.shrink();
        return Container(
          key: controlKey,
          child: ControlGlass(
            backdropKey: backdropKey,
            offsetX: offsetX,
            offsetY: offsetY,
            radius: 20,
            refraction: 6.0,
            highlight: 0.5,
            tint: const Color(0x16FFFFFF),
            accent: AppTheme.accent,
            height: 56,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(7),
                    child: SizedBox(
                      width: 38,
                      height: 38,
                      child: t.cover.isEmpty
                          ? Container(color: AppTheme.card)
                          : Image.network(
                              t.cover,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  Container(color: AppTheme.card),
                            ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(t.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: AppTheme.textPrimary, fontSize: 12.5)),
                        if (t.author.isNotEmpty) ...[
                          const SizedBox(height: 1),
                          Text(t.author,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: AppTheme.textSecondary, fontSize: 10.5)),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(p.isPlaying ? Icons.pause : Icons.play_arrow,
                        color: AppTheme.textPrimary, size: 24),
                    onPressed: p.toggle,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
