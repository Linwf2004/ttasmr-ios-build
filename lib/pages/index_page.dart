import 'package:flutter/material.dart';
import '../config/config.dart';
import 'recommend_page.dart';
import 'rank_page.dart';
import 'category_page.dart';
import 'topic_page.dart';
import 'drawer_page.dart';

/// 对应 package:ttasmr/pages/index_page.dart。
/// 安卓端 MainActivity 承载的首页，底部四个 tab：推荐 / 排行榜 / 分类 / 话题，
/// 左侧抽屉（drawer_page）放收藏、下载、历史、消息、设置。
class IndexPage extends StatefulWidget {
  const IndexPage({Key? key}) : super(key: key);

  @override
  State<IndexPage> createState() => _IndexPageState();
}

class _IndexPageState extends State<IndexPage> {
  int _index = 0;

  final _tabs = const [
    _TabItem(label: '推荐', icon: Icons.play_circle_outline, active: Icons.play_circle),
    _TabItem(label: '排行榜', icon: Icons.bar_chart_outlined, active: Icons.bar_chart),
    _TabItem(label: '分类', icon: Icons.grid_view_outlined, active: Icons.grid_view),
    _TabItem(label: '话题', icon: Icons.tag_outlined, active: Icons.tag),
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
      body: SafeArea(
        child: IndexedStack(index: _index, children: _pages),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: _tabs
            .map((t) => BottomNavigationBarItem(
                  icon: Icon(t.icon),
                  activeIcon: Icon(t.active),
                  label: t.label,
                ))
            .toList(),
      ),
    );
  }
}

class _TabItem {
  final String label;
  final IconData icon;
  final IconData active;
  const _TabItem({required this.label, required this.icon, required this.active});
}
