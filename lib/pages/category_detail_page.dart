import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/config.dart';
import '../model/topic.dart';
import '../model/video.dart';
import '../services/api_service.dart';
import '../widgets/video_list_view.dart';
import '../widgets/common_app_bar.dart';

/// 分类详情页（安卓端 CategoryPage 内嵌列表，这里拆成独立路由）。
class CategoryDetailPage extends StatefulWidget {
  final Category category;
  const CategoryDetailPage({Key? key, required this.category}) : super(key: key);

  @override
  State<CategoryDetailPage> createState() => _CategoryDetailPageState();
}

class _CategoryDetailPageState extends State<CategoryDetailPage> {
  List<Video> _list = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = context.read<ApiService>();
    final res = await api.categoryAudioList(categoryId: widget.category.categoryId ?? 0);
    if (!mounted) return;
    setState(() {
      _list = res.list<Video>(Video.fromJson);
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: CommonAppBar(title: widget.category.categoryName ?? '分类'),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(AppTheme.accent),
              ),
            )
          : VideoListView(list: _list, emptyText: '该分类下暂无音频'),
    );
  }
}
