import 'package:flutter/material.dart';
import '../config/config.dart';
import '../services/bili_api.dart';

/// 视频网格卡片（截图里推荐/视频/主播页的通用单元）。
///   - 封面 + 右下角时长黑底角标
///   - 下方两行标题
///   - 可选作者行
class VideoGridCard extends StatelessWidget {
  const VideoGridCard({
    Key? key,
    required this.video,
    this.showDuration = true,
    this.showAuthor = false,
    this.onTap,
    this.onAuthorTap,
    this.radius = 10,
  }) : super(key: key);

  final BiliVideo video;
  final bool showDuration;
  final bool showAuthor;
  final VoidCallback? onTap;
  final VoidCallback? onAuthorTap;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(radius),
                    child: video.cover.isEmpty
                        ? Container(
                            color: AppTheme.card,
                            child: const Icon(Icons.image_outlined,
                                color: Colors.white24, size: 26),
                          )
                        : Image.network(
                            video.cover,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: AppTheme.card,
                              child: const Icon(Icons.broken_image_outlined,
                                  color: Colors.white24, size: 26),
                            ),
                            loadingBuilder: (ctx, child, progress) {
                              if (progress == null) return child;
                              return Container(color: AppTheme.card);
                            },
                          ),
                  ),
                ),
                if (showDuration && video.durationText.isNotEmpty)
                  Positioned(
                    right: 5,
                    bottom: 5,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.62),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        video.durationText,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 10),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            video.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 12,
              height: 1.35,
            ),
          ),
          if (showAuthor) ...[
            const SizedBox(height: 3),
            GestureDetector(
              onTap: onAuthorTap,
              child: Text(
                video.author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 主播/作者卡片：圆形头像 + 昵称 + 粉丝数（截图排行页样式）。
class AuthorListTile extends StatelessWidget {
  const AuthorListTile({
    Key? key,
    required this.rank,
    required this.name,
    required this.avatar,
    required this.fans,
    this.onTap,
  }) : super(key: key);

  final int rank;
  final String name;
  final String avatar;
  final int fans;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            SizedBox(
              width: 26,
              child: Text(
                '$rank',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 76,
                height: 76,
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
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '粉丝 $fans',
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
