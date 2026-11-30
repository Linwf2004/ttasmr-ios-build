import 'package:flutter/material.dart';
import '../config/config.dart';
import '../model/video.dart';
import '../widgets/common_app_bar.dart';

/// 对应 package:ttasmr/pages/comment_page.dart。
/// 源 APK 键名：comment_id / comment_like_valid / get_video_comments /
/// send_video_comment / like_video_comment。
class CommentPage extends StatefulWidget {
  final Video? video;
  const CommentPage({Key? key, this.video}) : super(key: key);

  @override
  State<CommentPage> createState() => _CommentPageState();
}

class _CommentPageState extends State<CommentPage> {
  final _ctrl = TextEditingController();
  final List<Map<String, String>> _mock = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: CommonAppBar(title: '评论 ${widget.video?.commentCount ?? 0}'),
      body: Column(
        children: [
          Expanded(
            child: _mock.isEmpty
                ? const Center(
                    child: Text('还没有评论，快来抢沙发',
                        style: TextStyle(
                            color: AppTheme.textSecondary, fontSize: 13)),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _mock.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, i) => Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipOval(
                          child: Image.asset('logos/common/sex-male.png',
                              width: 34, height: 34, fit: BoxFit.cover),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_mock[i]['name'] ?? '',
                                  style: const TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 11)),
                              const SizedBox(height: 4),
                              Text(_mock[i]['content'] ?? '',
                                  style: const TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontSize: 13,
                                      height: 1.6)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              color: AppTheme.primary,
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppTheme.card,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: TextField(
                          controller: _ctrl,
                          style: const TextStyle(
                              color: AppTheme.textPrimary, fontSize: 13),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintText: '说点什么…',
                            hintStyle: TextStyle(
                                color: AppTheme.textSecondary, fontSize: 13),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () {
                      final t = _ctrl.text.trim();
                      if (t.isEmpty) return;
                      setState(() {
                        _mock.add({'name': '我', 'content': t});
                        _ctrl.clear();
                      });
                    },
                    child: const Text('发送',
                        style:
                            TextStyle(color: AppTheme.accent, fontSize: 14)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
