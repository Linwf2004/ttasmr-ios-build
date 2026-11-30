import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../common/global.dart';
import '../config/config.dart';
import '../model/video.dart';
import '../providers/player.dart';
import '../widgets/progress_slider_track_shape.dart';

/// 对应 package:ttasmr/pages/player_page.dart + providers/player.dart。
/// 播放控制、进度条、倍速、循环模式、定时关闭、收藏、评论入口。
class PlayerPage extends StatefulWidget {
  final Video video;
  final List<Video> queue;

  const PlayerPage({Key? key, required this.video, this.queue = const []})
      : super(key: key);

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PlayerProvider>().play(widget.video, queue: widget.queue);
    });
  }

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final v = player.current ?? widget.video;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down, size: 30),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('正在播放', style: TextStyle(fontSize: 15)),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz),
            onPressed: () => _showMore(context),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 2),
            // 封面（原 APK 为大图 + 轻微旋转/缩放）
            Hero(
              tag: 'cover_${v.audioId}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.62,
                  height: MediaQuery.of(context).size.width * 0.62,
                  color: AppTheme.card,
                  child: (v.cover != null && v.cover!.isNotEmpty)
                      ? Image.network(
                          v.cover!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              Image.asset('images/default.jpg', fit: BoxFit.cover),
                        )
                      : Image.asset('images/default.jpg', fit: BoxFit.cover),
                ),
              ),
            ),
            const SizedBox(height: 34),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Text(
                v.title ?? '未命名音频',
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              v.topicName != null ? '# ${v.topicName}' : (v.authorName ?? ''),
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
            const Spacer(),
            // 进度条
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SliderTheme(
                data: SliderThemeData(
                  trackShape: const ProgressSliderTrackShape(),
                  trackHeight: 3,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                  activeTrackColor: AppTheme.accent,
                  inactiveTrackColor: Colors.white24,
                  thumbColor: AppTheme.accent,
                ),
                child: Slider(
                  value: _progress(player),
                  onChanged: (val) {
                    final total = player.duration.inMilliseconds;
                    player.seek(Duration(milliseconds: (total * val).round()));
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_fmt(player.position),
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 11)),
                  Text(_fmt(player.duration),
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 11)),
                ],
              ),
            ),
            const SizedBox(height: 10),
            // 主控制区
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _iconBtn(
                  player.cycleMode == 1
                      ? 'logos/player/singlecycle.png'
                      : player.cycleMode == 2
                          ? 'logos/player/randomcycle.png'
                          : 'logos/player/cycle.png',
                  () => player.setCycleMode((player.cycleMode + 1) % 3),
                  size: 24,
                  color: AppTheme.textSecondary,
                ),
                _iconBtn('logos/player/previous.png', player.previous, size: 34),
                GestureDetector(
                  onTap: player.toggle,
                  child: Container(
                    width: 66,
                    height: 66,
                    decoration: const BoxDecoration(
                      color: AppTheme.accent,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      player.isPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.white,
                      size: 36,
                    ),
                  ),
                ),
                _iconBtn('logos/player/next.png', player.next, size: 34),
                _iconBtn('logos/player/speed.png', () => _showSpeed(context),
                    size: 24, color: AppTheme.textSecondary),
              ],
            ),
            const SizedBox(height: 18),
            // 底部操作
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _bottomAction(Icons.favorite_border, '收藏', () {}),
                _bottomAction(Icons.comment_outlined, '${v.commentCount ?? 0}',
                    () {}),
                _bottomAction(Icons.download_outlined, '下载', () {}),
                _bottomAction(Icons.timer_outlined, '定时', () => _showTimer(context)),
                _bottomAction(Icons.share_outlined, '分享', () {}),
              ],
            ),
            const SizedBox(height: 26),
          ],
        ),
      ),
    );
  }

  double _progress(PlayerProvider p) {
    final total = p.duration.inMilliseconds;
    if (total <= 0) return 0;
    return (p.position.inMilliseconds / total).clamp(0.0, 1.0);
  }

  String _fmt(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  Widget _iconBtn(String asset, VoidCallback onTap,
      {double size = 30, Color? color}) {
    return GestureDetector(
      onTap: onTap,
      child: Image.asset(asset, width: size, height: size, color: color),
    );
  }

  Widget _bottomAction(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppTheme.textPrimary, size: 22),
          const SizedBox(height: 5),
          Text(label,
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10)),
        ],
      ),
    );
  }

  void _showSpeed(BuildContext context) {
    final player = context.read<PlayerProvider>();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.card,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [0.5, 0.75, 1.0, 1.25, 1.5, 2.0]
              .map((s) => ListTile(
                    title: Text('${s}x',
                        style: const TextStyle(color: AppTheme.textPrimary)),
                    trailing: (player.speed / 100) == s
                        ? const Icon(Icons.check, color: AppTheme.accent)
                        : null,
                    onTap: () {
                      player.setSpeed((s * 100).round());
                      Navigator.pop(context);
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  void _showTimer(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.card,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [15, 30, 60, 90]
              .map((m) => ListTile(
                    title: Text('$m 分钟后关闭',
                        style: const TextStyle(color: AppTheme.textPrimary)),
                    onTap: () {
                      Global.setTimerClose(m * 60);
                      Navigator.pop(context);
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  void _showMore(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.card,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.info_outline, color: AppTheme.textPrimary),
              title: const Text('音频信息',
                  style: TextStyle(color: AppTheme.textPrimary)),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.share_outlined, color: AppTheme.textPrimary),
              title: const Text('分享', style: TextStyle(color: AppTheme.textPrimary)),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
