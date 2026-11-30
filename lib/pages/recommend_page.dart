import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/config.dart';
import '../model/video.dart';
import '../providers/view_data.dart';
import '../services/api_service.dart';
import '../widgets/video_list_view.dart';
import '../widgets/common_app_bar.dart';
import 'search_page.dart';

/// 对应 package:ttasmr/pages/recommend_page.dart。
class RecommendPage extends StatefulWidget {
  const RecommendPage({Key? key}) : super(key: key);

  @override
  State<RecommendPage> createState() => _RecommendPageState();
}

class _RecommendPageState extends State<RecommendPage> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final api = context.read<ApiService>();
    final view = context.read<ViewDataProvider>();
    final res = await api.getRecommendList(page: 1);
    final list = res.list<Video>(Video.fromJson);
    view.setRecommend(list);
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final view = context.watch<ViewDataProvider>();
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: CommonAppBar(
        title: '天天静听',
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: AppTheme.textPrimary),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchPage()),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppTheme.accent,
        onRefresh: _load,
        child: _loading && view.recommendList.isEmpty
            ? const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(AppTheme.accent),
                ),
              )
            : VideoListView(
                list: view.recommendList,
                emptyText: '暂无推荐内容\n下拉刷新试试',
              ),
      ),
    );
  }
}
