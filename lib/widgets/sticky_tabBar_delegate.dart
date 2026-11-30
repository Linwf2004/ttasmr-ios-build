import 'package:flutter/material.dart';

/// 对应 package:ttasmr/widgets/sticky_tabBar_delegate.dart。
/// 吸顶 TabBar 的 SliverPersistentHeader 委托。
class StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  final Color background;

  StickyTabBarDelegate({
    required this.tabBar,
    this.background = const Color(0xFF121216),
  });

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(color: background, child: tabBar);
  }

  @override
  bool shouldRebuild(StickyTabBarDelegate oldDelegate) =>
      tabBar != oldDelegate.tabBar || background != oldDelegate.background;
}
