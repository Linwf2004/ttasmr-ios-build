import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/config.dart';
import '../services/content_repo.dart';
import 'author_page.dart';

/// 主播页：从 ContentRepo 的全量内容聚合作者，按作品数排序。
class AnchorPage extends StatefulWidget {
  const AnchorPage({Key? key}) : super(key: key);

  @override
  State<AnchorPage> createState() => _AnchorPageState();
}

class _AnchorPageState extends State<AnchorPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final repo = context.watch<ContentRepo>();
    final groups = repo.groupByAuthor();

    // 按作品数排序取前 100
    final authors = groups.entries.toList()
      ..sort((a, b) => b.value.length.compareTo(a.value.length));
    final top = authors.take(100).toList();

    if (top.isEmpty && repo.isLoading) {
      return const Center(
        child: CircularProgressIndicator(
            strokeWidth: 2, valueColor: AlwaysStoppedAnimation(AppTheme.accent)),
      );
    }
    if (top.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.person_search, size: 48, color: Colors.white24),
            const SizedBox(height: 12),
            const Text('正在聚合主播…',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => repo.loadInitial(),
              child: const Text('重新加载',
                  style: TextStyle(color: AppTheme.accent)),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => repo.loadInitial(),
      color: AppTheme.accent,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 100),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 14,
          crossAxisSpacing: 10,
          childAspectRatio: 0.78,
        ),
        itemCount: top.length,
        itemBuilder: (context, i) {
          final name = top[i].key;
          final videos = top[i].value;
          final cover = videos.isNotEmpty ? videos.first.cover : '';
          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AuthorPage(
                  mid: videos.isNotEmpty ? videos.first.authorMid : 0,
                  name: name,
                  avatar: cover,
                ),
              ),
            ),
            child: Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: cover.isEmpty
                        ? Container(
                            color: AppTheme.card,
                            child: Icon(Icons.person_outline,
                                color: Colors.white24, size: 32),
                          )
                        : Image.network(
                            cover,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorBuilder: (_, __, ___) =>
                                Container(color: AppTheme.card),
                          ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: AppTheme.textPrimary, fontSize: 12),
                ),
                Text(
                  '${videos.length} 个作品',
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 10),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
