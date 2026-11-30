import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/config.dart';
import '../model/video.dart';
import '../services/api_service.dart';
import '../providers/player.dart';
import '../widgets/square_radius_image.dart';
import '../widgets/liquid_glass.dart';

/// 播放页。
///
/// 数据链路（实测可用）：
///   video.videoId(bvid) → /x/web-interface/view → cid
///   → /x/player/playurl?bvid&cid&fnval=16 → dash.audio[0].baseUrl
///   → 带 Referer 下载到沙盒 → AVAudioPlayer 播放
class PlayerPage extends StatefulWidget {
  final Video video;
  final List<Video> queue;

  const PlayerPage({Key? key, required this.video, this.queue = const []})
      : super(key: key);

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  bool _resolving = true;
  String? _resolveError;
  String? _quality;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _resolveAndPlay());
  }

  Future<void> _resolveAndPlay() async {
    setState(() {
      _resolving = true;
      _resolveError = null;
    });

    final api = context.read<ApiService>();
    final player = context.read<PlayerProvider>();

    try {
      final bvid = widget.video.bvid;
      if (bvid == null || bvid.isEmpty) {
        throw Exception('缺少 bvid，无法解析播放地址');
      }

      // 1) 取 cid
      final detail = await api.bili.detail(bvid);
      // 2) 取音频流
      final streams =
          await api.bili.audioStreams(bvid: bvid, cid: detail.cid);
      if (streams.isEmpty) throw Exception('该视频没有可用音频流');

      final best = streams.first;
      _quality = best.qualityLabel;

      // 3) 组装成可播的 Video
      final playable = widget.video.copyWith(
        audioUrlHigh: best.baseUrl,
        durationMillis: detail.duration * 1000,
      );

      if (!mounted) return;
      setState(() => _resolving = false);
      await player.play(playable, queue: widget.queue);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _resolving = false;
        _resolveError = '$e';
      });
    }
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
          if (_quality != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: GlassPill(
                  label: _quality!,
                  selected: true,
                  accent: AppTheme.accent,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 1),
            LiquidGlass(
              radius: 26,
              blur: 8,
              borderWidth: 1.6,
              elevate: true,
              glowColor: AppTheme.accent,
              padding: const EdgeInsets.all(6),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SquareRadiusImage(
                  url: v.cover,
                  size: MediaQuery.of(context).size.width * 0.60,
                  radius: 20,
                ),
              ),
            ),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                v.title ?? '未命名',
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  height: 1.45,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              v.authorName ?? '',
              style:
                  const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
            const Spacer(),
            if (_resolveError != null) _errorBox(),
            if (player.errorMessage != null && _resolveError == null)
              _errorBox(msg: player.errorMessage),
            if (_resolving)
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2)),
                    SizedBox(width: 8),
                    Text('解析播放地址…',
                        style: TextStyle(
                            color: AppTheme.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
            _progressBar(player),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [],
            ),
            const SizedBox(height: 12),
            _controls(player),
            const SizedBox(height: 18),
            _bottomActions(context, v),
            const SizedBox(height: 26),
          ],
        ),
      ),
    );
  }

  Widget _errorBox({String? msg}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF3A1E24),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          msg ?? _resolveError ?? '播放失败',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFFEF8FA6), fontSize: 12),
        ),
      ),
    );
  }

  Widget _progressBar(PlayerProvider p) {
    final total = p.duration.inMilliseconds;
    final value = total <= 0
        ? 0.0
        : (p.position.inMilliseconds / total).clamp(0.0, 1.0);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: SliderTheme(
            data: SliderThemeData(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              activeTrackColor: AppTheme.accent,
              inactiveTrackColor: Colors.white24,
              thumbColor: AppTheme.accent,
            ),
            child: Slider(
              value: value.toDouble(),
              onChanged: (val) {
                p.seek(Duration(milliseconds: (total * val).round()));
              },
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_fmt(p.position),
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 11)),
              Text(_fmt(p.duration),
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 11)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _controls(PlayerProvider p) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _iconBtn(Icons.repeat, () => p.setCycleMode((p.cycleMode + 1) % 3),
            color: p.cycleMode == 0 ? AppTheme.textSecondary : AppTheme.accent),
        _iconBtn(Icons.skip_previous, p.previous, size: 34),
        GlassCircleButton(
          size: 72,
          accent: AppTheme.accent,
          onTap: p.isLoading ? null : p.toggle,
          child: p.isLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
              : Icon(p.isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.white, size: 38),
        ),
        _iconBtn(Icons.skip_next, p.next, size: 34),
        _iconBtn(Icons.speed, () => _showSpeed(context),
            color: AppTheme.textSecondary),
      ],
    );
  }

  Widget _bottomActions(BuildContext context, Video v) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: LiquidGlass(
        radius: 24,
        blur: 24,
        tintOpacity: 0.06,
        elevate: false,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _action(Icons.favorite_border, '收藏', () {}),
            _action(Icons.comment_outlined, '${v.commentCount ?? 0}', () {}),
            _action(Icons.download_outlined, '下载', () {}),
            _action(Icons.timer_outlined, '定时', () => _showTimer(context)),
            _action(Icons.share_outlined, '分享', () {}),
          ],
        ),
      ),
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap,
      {double size = 26, Color? color}) {
    return IconButton(
      icon: Icon(icon, size: size, color: color ?? AppTheme.textPrimary),
      onPressed: onTap,
    );
  }

  Widget _action(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppTheme.textPrimary, size: 22),
          const SizedBox(height: 5),
          Text(label,
              style:
                  const TextStyle(color: AppTheme.textSecondary, fontSize: 10)),
        ],
      ),
    );
  }

  String _fmt(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  void _showSpeed(BuildContext context) {
    final p = context.read<PlayerProvider>();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.card,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [0.5, 0.75, 1.0, 1.25, 1.5, 2.0]
              .map((s) => ListTile(
                    title: Text('${s}x',
                        style:
                            const TextStyle(color: AppTheme.textPrimary)),
                    trailing: (p.speed / 100) == s
                        ? const Icon(Icons.check, color: AppTheme.accent)
                        : null,
                    onTap: () {
                      p.setSpeed((s * 100).round());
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
                    title: Text('$m 分钟后停止',
                        style:
                            const TextStyle(color: AppTheme.textPrimary)),
                    onTap: () {
                      context.read<PlayerProvider>().setTimerClose(m);
                      Navigator.pop(context);
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }
}
