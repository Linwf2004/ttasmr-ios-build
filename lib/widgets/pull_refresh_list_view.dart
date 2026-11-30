import 'package:flutter/material.dart';

/// 对应 package:ttasmr/widgets/pull_refresh_list_view.dart +
/// pull_tab_refresh_list_view.dart（基于 loading_more_list 的分页封装）。
/// 这里用 Flutter 内置 RefreshIndicator + ScrollController 实现同等能力。
class PullRefreshListView extends StatefulWidget {
  final Future<void> Function()? onRefresh;
  final Future<void> Function()? onLoadMore;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final bool hasMore;
  final Widget? empty;

  const PullRefreshListView({
    Key? key,
    this.onRefresh,
    this.onLoadMore,
    required this.itemCount,
    required this.itemBuilder,
    this.hasMore = true,
    this.empty,
  }) : super(key: key);

  @override
  State<PullRefreshListView> createState() => _PullRefreshListViewState();
}

class _PullRefreshListViewState extends State<PullRefreshListView> {
  final _ctrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() {
      if (_ctrl.position.pixels >= _ctrl.position.maxScrollExtent - 200 &&
          widget.hasMore) {
        widget.onLoadMore?.call();
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.itemCount == 0 && widget.empty != null) {
      return RefreshIndicator(
        onRefresh: widget.onRefresh ?? () async {},
        child: ListView(children: [SizedBox(height: 200), widget.empty!]),
      );
    }

    return RefreshIndicator(
      onRefresh: widget.onRefresh ?? () async {},
      color: const Color(0xFFEF8FA6),
      child: ListView.builder(
        controller: _ctrl,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: widget.itemCount + (widget.hasMore ? 1 : 0),
        itemBuilder: (context, i) {
          if (i >= widget.itemCount) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          }
          return widget.itemBuilder(context, i);
        },
      ),
    );
  }
}
