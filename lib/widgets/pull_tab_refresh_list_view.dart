import 'package:flutter/material.dart';
import 'pull_refresh_list_view.dart';

/// 对应 package:ttasmr/widgets/pull_tab_refresh_list_view.dart。
/// 带 TabBar 的多列表刷新容器（推荐页的 关注/推荐 切换等场景）。
class PullTabRefreshListView extends StatelessWidget {
  final List<String> tabs;
  final List<Widget> children;
  final ValueChanged<int>? onTabChanged;

  const PullTabRefreshListView({
    Key? key,
    required this.tabs,
    required this.children,
    this.onTabChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: tabs.length,
      child: Column(
        children: [
          TabBar(
            isScrollable: true,
            labelColor: const Color(0xFFEF8FA6),
            unselectedLabelColor: const Color(0xFF9A9AA2),
            indicatorColor: const Color(0xFFEF8FA6),
            indicatorSize: TabBarIndicatorSize.label,
            tabs: tabs.map((t) => Tab(text: t)).toList(),
            onTap: onTabChanged,
          ),
          Expanded(
            child: TabBarView(children: children),
          ),
        ],
      ),
    );
  }
}

/// 兼容别名：`pull_tab_refresh_list_view` 内的分页列表可直接复用同一实现。
typedef PullTabRefreshList = PullTabRefreshListView;
