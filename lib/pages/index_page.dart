import 'package:flutter/material.dart';
import '../config/config.dart';
import '../widgets/liquid_glass.dart';
import 'recommend_page.dart';
import 'rank_page.dart';
import 'category_page.dart';
import 'topic_page.dart';
import 'drawer_page.dart';

/// 首页。底部导航改用液态玻璃材质（iOS 26 Liquid Glass 风格）。
class IndexPage extends StatefulWidget {
  const IndexPage({Key? key}) : super(key: key);

  @override
  State<IndexPage> createState() => _IndexPageState();
}

class _IndexPageState extends State<IndexPage> {
  int _index = 0;

  static const _items = [
    GlassBottomBarItem(
      label: '推荐',
      icon: Icons.play_circle_outline,
      activeIcon: Icons.play_circle,
    ),
    GlassBottomBarItem(
      label: '排行榜',
      icon: Icons.bar_chart_outlined,
      activeIcon: Icons.bar_chart,
    ),
    GlassBottomBarItem(
      label: '分类',
      icon: Icons.grid_view_outlined,
      activeIcon: Icons.grid_view,
    ),
    GlassBottomBarItem(
      label: '话题',
      icon: Icons.tag_outlined,
      activeIcon: Icons.tag,
    ),
  ];

  final _pages = const [
    RecommendPage(),
    RankPage(),
    CategoryPage(),
    TopicPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      drawer: const DrawerPage(),
      extendBody: true, // 让内容延伸到玻璃底栏下方
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _index, children: _pages),
      ),
      bottomNavigationBar: GlassBottomBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: _items,
      ),
    );
  }
}
