import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/config.dart';
import '../services/api_service.dart';
import '../providers/player.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/liquid_glass_shader.dart';

/// 播放页。
///
/// 数据链路（实测可用，无需登录）：
///   bvid → /x/web-interface/view → cid
///        → /x/player/playurl?bvid&cid&fnval=16 → dash.audio[].baseUrl
///        → 带 Referer 下载到沙盒 → AVAudioPlayer 播放
class PlayerPage extends StatefulWidget {
  const PlayerPage({
    Key? key,
    required this.bvid,
    required this.title,
    this.cover = '',
    this.author = '',
    this.durationSeconds = 0,
    this.queue = const [],
  }) : super(key: key);

  final String bvid;
  final String title;
  final String cover;
  final String author;
  final int durationSeconds;
  final List<String> queue; // 预留：同列表 bvid

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  bool _resolving = true;
  String? _error;
  String? _quality;
  int _duration = 0;

  @override
  void initState() {
    super.initState();
    _duration = widget.durationSeconds;
    WidgetsBinding.instance.addPostFrameCallback((_) => _resolve());
  }

  Future<void> _resolve() async {
    if (!mounted) return;
    setState(() {
      _resolving = true;
      _error = null;
    });

    final api = context.read<ApiService>();
    final player = context.read<PlayerProvider>();

    try {
      if (widget.bvid.isEmpty) throw Exception('缺少 bvid');

      final detail = await api.bili.detail(widget.bvid);
      final streams =
          await api.bili.audioStreams(bvid: widget.bvid, cid: detail.cid);
      if (streams.isEmpty) throw Exception('该视频没有可用音频流');

      final best = streams.first;
      _quality = best.qualityLabel;
      _duration = detail.duration;

      if (!mounted) return;
      setState(() => _resolving = false);

      await player.playUrl(
        url: best.baseUrl,
        title: detail.title,
        author: detail.owner,
        cover: detail.pic,
        durationMillis: detail.duration * 1000,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _resolving = false;
        _error = '$e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final total = player.duration.inMilliseconds > 0
        ? player.duration
        : Duration(seconds: _duration);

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
            const Spacer(),
            // shader 版液态玻璃：封面作为背景，玻璃边缘产生透镜折射
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.64,
              height: MediaQuery.of(context).size.width * 0.64,
              child: GlassSurface(
                radius: 26,
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    widget.cover.isEmpty
                        ? Container(color: AppTheme.card)
                        : Image.network(
                            widget.cover,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                Container(color: AppTheme.card),
                          ),
                    // 顶部叠一层渐变，让玻璃有可折射的内容
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppTheme.accent.withOpacity(0.38),
                            Colors.transparent,
                            Colors.black.withOpacity(0.30),
                          ],
                          stops: const [0.0, 0.5, 1.0],
                        ),
                      ),
                    ),
                  ],
                ),
                glassChild: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Text(
                      _quality == null ? '解析中' : '音频 $_quality',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        shadows: [
                          Shadow(blurRadius: 6, color: Colors.black54)
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 26),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                player.current?.title ?? widget.title,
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
              player.current?.authorName ?? widget.author,
              style:
                  const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
            const Spacer(),
            if (_error != null) _errorBox(_error!),
            if (player.errorMessage != null && _error == null)
              _errorBox(player.errorMessage!),
            if (_resolving)
              const Padding(
                padding: EdgeInsets.only(bottom: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                        width: 13,
                        height: 13,
                        child: CircularProgressIndicator(strokeWidth: 2)),
                    SizedBox(width: 8),
                    Text('解析播放地址…',
                        style: TextStyle(
                            color: AppTheme.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
            _progress(player, total),
            const SizedBox(height: 10),
            _controls(player),
            const SizedBox(height: 18),
            _bottomActions(context),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _errorBox(String msg) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF3A1E24),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          msg,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFFEF8FA6), fontSize: 12),
        ),
      ),
    );
  }

  Widget _progress(PlayerProvider p, Duration total) {
    final ms = total.inMilliseconds;
    final value =
        ms <= 0 ? 0.0 : (p.position.inMilliseconds / ms).clamp(0.0, 1.0);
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
                p.seek(Duration(milliseconds: (ms * val).round()));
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
              Text(_fmt(total),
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
        IconButton(
          icon: Icon(Icons.repeat,
              size: 26,
              color: p.cycleMode == 0
                  ? AppTheme.textSecondary
                  : AppTheme.accent),
          onPressed: () => p.setCycleMode((p.cycleMode + 1) % 3),
        ),
        IconButton(
          icon: const Icon(Icons.skip_previous,
              size: 34, color: AppTheme.textPrimary),
          onPressed: p.previous,
        ),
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
        IconButton(
          icon: const Icon(Icons.skip_next,
              size: 34, color: AppTheme.textPrimary),
          onPressed: p.next,
        ),
        IconButton(
          icon: const Icon(Icons.speed,
              size: 26, color: AppTheme.textSecondary),
          onPressed: () => _showSpeed(context),
        ),
      ],
    );
  }

  Widget _bottomActions(BuildContext context) {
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
            _action(Icons.comment_outlined, '评论', () {}),
            _action(Icons.download_outlined, '下载', () {}),
            _action(Icons.timer_outlined, '定时', () => _showTimer(context)),
            _action(Icons.share_outlined, '分享', () {}),
          ],
        ),
      ),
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
    final h = d.inHours;
    final m = d.inMinutes % 60;
    final s = d.inSeconds % 60;
    if (h > 0) {
      return '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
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
