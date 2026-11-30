import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/config.dart';
import '../model/video.dart';
import '../providers/view_data.dart';
import '../services/api_service.dart';
import '../widgets/video_list_view.dart';
import '../widgets/common_app_bar.dart';

/// 对应 package:ttasmr/pages/rank_page.dart。
/// 安卓端有 rankType 切换（日榜/周榜/月榜），GET getRankList。
class RankPage extends StatefulWidget {
  const RankPage({Key? key}) : super(key: key);

  @override
  State<RankPage> createState() => _RankPageState();
}

class _RankPageState extends State<RankPage> {
  int _rankType = 0;
  bool _loading = true;
  static const _labels = ['日榜', '周榜', '月榜'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final api = context.read<ApiService>();
    final view = context.read<ViewDataProvider>();
    final res = await api.getRankList(rankType: _rankType, page: 1);
    view.setRank(res.list<Video>(Video.fromJson));
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final view = context.watch<ViewDataProvider>();
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: CommonAppBar(title: '排行榜'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: List.generate(_labels.length, (i) {
                final active = i == _rankType;
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _rankType = i);
                      _load();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                      decoration: BoxDecoration(
                        color: active ? AppTheme.accent : AppTheme.card,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        _labels[i],
                        style: TextStyle(
                          color: active ? Colors.white : AppTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          Expanded(
            child: _loading && view.rankList.isEmpty
                ? const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(AppTheme.accent),
                    ),
                  )
                : VideoListView(list: view.rankList, emptyText: '暂无榜单数据'),
          ),
        ],
      ),
    );
  }
}
