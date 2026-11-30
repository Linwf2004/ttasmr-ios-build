import 'package:flutter/material.dart';
import '../config/config.dart';

/// 对应 package:ttasmr/widgets/audio_list_view.dart。
/// 播放列表（当前队列）视图，展示序号 / 标题 / 作者 / 时长 / 正在播放标识。
class AudioListView extends StatelessWidget {
  final List<dynamic> list;
  final int? currentIndex;
  final ValueChanged<int>? onTap;

  const AudioListView({
    Key? key,
    required this.list,
    this.currentIndex,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: list.length,
      separatorBuilder: (_, __) => const Divider(
        height: 1,
        color: Colors.white10,
      ),
      itemBuilder: (context, i) {
        final active = i == currentIndex;
        final title = (list[i].title as String?) ?? '未命名';
        final author = (list[i].authorName as String?) ?? '';
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: SizedBox(
            width: 24,
            child: active
                ? const Icon(Icons.graphic_eq, color: AppTheme.accent, size: 18)
                : Text('${i + 1}',
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 13)),
          ),
          title: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: active ? AppTheme.accent : AppTheme.textPrimary,
              fontSize: 14,
            ),
          ),
          subtitle: author.isEmpty
              ? null
              : Text(author,
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 11)),
          onTap: onTap == null ? null : () => onTap!(i),
        );
      },
    );
  }
}
