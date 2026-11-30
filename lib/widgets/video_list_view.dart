import 'package:flutter/material.dart';
import '../config/config.dart';
import '../model/video.dart';
import '../pages/player_page.dart';

/// 对应 package:ttasmr/widgets/video_list_view.dart + audio_list_view.dart。
/// 每条包含封面、标题、作者、时长与播放按钮。
class VideoListView extends StatelessWidget {
  final List<Video> list;
  final String emptyText;
  final bool showIndex;

  const VideoListView({
    Key? key,
    required this.list,
    this.emptyText = '暂无内容',
    this.showIndex = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (list.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.28),
          Center(
            child: Column(
              children: [
                Icon(Icons.inbox_outlined, size: 52, color: Colors.white24),
                const SizedBox(height: 12),
                Text(
                  emptyText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 4),
      itemBuilder: (context, i) => _VideoTile(
        video: list[i],
        index: showIndex ? i + 1 : null,
        queue: list,
      ),
    );
  }
}

class _VideoTile extends StatelessWidget {
  final Video video;
  final int? index;
  final List<Video> queue;

  const _VideoTile({Key? key, required this.video, this.index, required this.queue})
      : super(key: key);

  String _durationText() {
    final d = video.duration;
    if (d.inSeconds <= 0) return '';
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PlayerPage(
            bvid: video.bvid ?? '',
            title: video.title ?? '',
            cover: video.cover ?? '',
            author: video.authorName ?? '',
            durationSeconds: ((video.durationMillis ?? 0) / 1000).round(),
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          children: [
            if (index != null)
              SizedBox(
                width: 26,
                child: Text(
                  '$index',
                  style: TextStyle(
                    color: index! <= 3 ? AppTheme.accent : AppTheme.textSecondary,
                    fontSize: 15,
                    fontWeight: index! <= 3 ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 58,
                height: 58,
                color: AppTheme.card,
                child: video.cover != null && video.cover!.isNotEmpty
                    ? Image.network(
                        video.cover!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            Image.asset('images/placeholder.jpg', fit: BoxFit.cover),
                      )
                    : Image.asset('images/placeholder.jpg', fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.title ?? '未命名音频',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 14,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.person_outline,
                          size: 12, color: AppTheme.textSecondary),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          video.authorName ?? '佚名',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      if (_durationText().isNotEmpty)
                        Text(
                          _durationText(),
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Image.asset(
              'logos/player/play.png',
              width: 26,
              height: 26,
              color: AppTheme.accent,
            ),
          ],
        ),
      ),
    );
  }
}
