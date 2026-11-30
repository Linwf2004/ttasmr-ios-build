import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/config.dart';
import '../services/api_service.dart';
import '../services/bili_api.dart';
import 'player_page.dart';
import 'author_page.dart';

/// 主播页。截图：网格铺满头像 + 昵称，点击进主播主页。
class AnchorPage extends StatefulWidget {
  const AnchorPage({Key? key}) : super(key: key);

  @override
  State<AnchorPage> createState() => _AnchorPageState();
}

class _AnchorPageState extends State<AnchorPage>
    with AutomaticKeepAliveClientMixin {
  bool _loading = true;
  String? _error;
  List<BiliVideo> _list = [];

  @override
  bool get wantKeepAlive => true;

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
    try {
      final api = context.read<ApiService>();
      final list = await api.search('ASMR 助眠 主播', page: 1);
      if (!mounted) return;
      setState(() {
        _list = list;
        _loading = false;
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
    super.build(context);
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(
            strokeWidth: 2, valueColor: AlwaysStoppedAnimation(AppTheme.accent)),
      );
    }
    if (_error != null) {
      return Center(
        child: Text(_error!,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      color: AppTheme.accent,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 100),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 14,
          crossAxisSpacing: 10,
          childAspectRatio: 0.78,
        ),
        itemCount: _list.length,
        itemBuilder: (context, i) {
          final v = _list[i];
          return GestureDetector(
            onTap: () {
              if (v.authorMid > 0) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AuthorPage(
                      mid: v.authorMid,
                      name: v.author,
                      avatar: v.cover,
                    ),
                  ),
                );
              } else {
                Navigator.push(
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
                );
              }
            },
            child: Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: v.cover.isEmpty
                        ? Container(color: AppTheme.card)
                        : Image.network(
                            v.cover,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorBuilder: (_, __, ___) =>
                                Container(color: AppTheme.card),
                          ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  v.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: AppTheme.textPrimary, fontSize: 12),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
