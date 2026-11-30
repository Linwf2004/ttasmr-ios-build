import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/config.dart';
import '../model/topic.dart';
import '../model/video.dart';
import '../services/api_service.dart';
import '../widgets/video_list_view.dart';
import '../widgets/common_app_bar.dart';

/// 对应 package:ttasmr/pages/topic_detail_page.dart。
class TopicDetailPage extends StatefulWidget {
  final Topic topic;
  const TopicDetailPage({Key? key, required this.topic}) : super(key: key);

  @override
  State<TopicDetailPage> createState() => _TopicDetailPageState();
}

class _TopicDetailPageState extends State<TopicDetailPage> {
  List<Video> _list = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = context.read<ApiService>();
    final res = await api.topicAudioList(topicId: widget.topic.topicId ?? 0);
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
      appBar: CommonAppBar(title: '# ${widget.topic.topicName ?? ''}'),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(AppTheme.accent),
              ),
            )
          : VideoListView(list: _list, emptyText: '该话题下暂无作品'),
    );
  }
}
