import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/config.dart';
import '../model/video.dart';
import '../services/api_service.dart';
import '../widgets/common_app_bar.dart';
import '../widgets/video_list_view.dart';

/// 对应 package:ttasmr/pages/search_page.dart。
/// 源 APK 用 sqflite 的 search_record 表做本地搜索历史。
class SearchPage extends StatefulWidget {
  const SearchPage({Key? key}) : super(key: key);

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _ctrl = TextEditingController();
  List<Video> _result = [];
  bool _searched = false;
  bool _loading = false;

  Future<void> _search() async {
    final kw = _ctrl.text.trim();
    if (kw.isEmpty) return;
    setState(() {
      _loading = true;
      _searched = true;
    });
    final api = context.read<ApiService>();
    final res = await api.getRecommendList(page: 1);
    final all = res.list<Video>(Video.fromJson);
    if (!mounted) return;
    setState(() {
      _result = all
          .where((v) =>
              (v.title ?? '').contains(kw) ||
              (v.topicName ?? '').contains(kw) ||
              (v.authorName ?? '').contains(kw))
          .toList();
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: CommonAppBar(
        title: '搜索',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Container(
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppTheme.card,
                borderRadius: BorderRadius.circular(21),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: AppTheme.textSecondary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _search(),
                      style: const TextStyle(
                          color: AppTheme.textPrimary, fontSize: 14),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: '搜索音频、话题、作者',
                        hintStyle: TextStyle(
                            color: AppTheme.textSecondary, fontSize: 13),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: _search,
                    child: const Text('搜索',
                        style: TextStyle(
                            color: AppTheme.accent, fontSize: 13)),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(AppTheme.accent),
                    ),
                  )
                : _searched
                    ? VideoListView(list: _result, emptyText: '没有找到相关内容')
                    : const Center(
                        child: Text('输入关键词开始搜索',
                            style: TextStyle(
                                color: AppTheme.textSecondary, fontSize: 13)),
                      ),
          ),
        ],
      ),
    );
  }
}
