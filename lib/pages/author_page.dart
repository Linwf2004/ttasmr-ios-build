import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/config.dart';
import '../services/api_service.dart';
import '../services/bili_api.dart';
import '../widgets/video_grid_card.dart';
import '../widgets/liquid_glass.dart';
import 'player_page.dart';

/// 主播主页：头像 + 昵称 + 签名 + 投稿网格。
class AuthorPage extends StatefulWidget {
  const AuthorPage({
    Key? key,
    required this.mid,
    required this.name,
    this.avatar = '',
  }) : super(key: key);

  final int mid;
  final String name;
  final String avatar;

  @override
  State<AuthorPage> createState() => _AuthorPageState();
}

class _AuthorPageState extends State<AuthorPage> {
  bool _loading = true;
  String? _error;
  BiliAuthor? _author;
  List<BiliVideo> _videos = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final api = context.read<ApiService>();
    try {
      // 并行取资料与投稿；任一失败则降级到搜索
      BiliAuthor? author;
      List<BiliVideo> videos = [];
      try {
        author = await api.bili.author(widget.mid);
      } catch (_) {}
      try {
        videos = await api.bili.authorVideos(widget.mid, page: 1);
      } catch (_) {
        try {
          videos = await api.search(widget.name, page: 1);
        } catch (_) {}
      }
      if (!mounted) return;
      setState(() {
        _author = author;
        _videos = videos;
        _loading = false;
        if (author == null && videos.isEmpty) _error = '无法获取该主播内容';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final avatar = _author?.face.isNotEmpty == true ? _author!.face : widget.avatar;
    final name = _author?.name.isNotEmpty == true ? _author!.name : widget.name;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(name, style: const TextStyle(fontSize: 15)),
        iconTheme: const IconThemeData(color: AppTheme.textPrimary),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(AppTheme.accent)),
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 100),
              children: [
                const SizedBox(height: 6),
                Center(
                  child: Column(
                    children: [
                      ClipOval(
                        child: SizedBox(
                          width: 84,
                          height: 84,
                          child: avatar.isEmpty
                              ? Container(color: AppTheme.card)
                              : Image.network(
                                  avatar,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      Container(color: AppTheme.card),
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(name,
                          style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.w600)),
                      if (_author != null && _author!.fans > 0) ...[
                        const SizedBox(height: 4),
                        Text('粉丝 ${_author!.fans}',
                            style: const TextStyle(
                                color: AppTheme.textSecondary, fontSize: 12)),
                      ],
                      if (_author != null && _author!.sign.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 30),
                          child: Text(
                            _author!.sign,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12,
                                height: 1.5),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: LiquidGlass(
                    radius: 14,
                    blur: 10,
                    tintOpacity: 0.10,
                    elevate: false,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _stat('${_videos.length}', '作品'),
                        _stat('${_author?.fans ?? 0}', '粉丝'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text('投稿 (${_videos.length})',
                      style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 10),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(_error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 12)),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.68,
                    ),
                    itemCount: _videos.length,
                    itemBuilder: (context, i) {
                      final v = _videos[i];
                      return VideoGridCard(
                        video: v,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PlayerPage(
                              bvid: v.bvid,
                              title: v.title,
                              cover: v.cover,
                              author: v.author,
                              durationSeconds: v.duration,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
    );
  }

  Widget _stat(String value, String label) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(label,
            style:
                const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
      ],
    );
  }
}
