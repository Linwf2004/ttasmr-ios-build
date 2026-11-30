import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/config.dart';
import '../model/video.dart';
import '../services/api_service.dart';
import '../widgets/common_app_bar.dart';
import '../widgets/video_list_view.dart';

/// 对应 package:ttasmr/pages/author_page.dart。
class AuthorPage extends StatefulWidget {
  const AuthorPage({Key? key}) : super(key: key);

  @override
  State<AuthorPage> createState() => _AuthorPageState();
}

class _AuthorPageState extends State<AuthorPage> {
  List<Video> _list = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = context.read<ApiService>();
    final res = await api.authorVideoList(authorId: 0, page: 1);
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
      appBar: CommonAppBar(title: '作者主页'),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(AppTheme.accent),
              ),
            )
          : VideoListView(list: _list, emptyText: '该作者暂无作品'),
    );
  }
}
