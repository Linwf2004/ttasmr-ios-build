/// 当前正在播放的音轨。
///
/// 与 `Video`（列表项数据）解耦：列表项来自搜索结果，
/// 播放需要的是已解析出的 CDN 直链和展示信息。
class PlayingTrack {
  final String url;
  final String title;
  final String author;
  final String cover;
  final int durationMillis;

  PlayingTrack({
    required this.url,
    required this.title,
    this.author = '',
    this.cover = '',
    this.durationMillis = 0,
  });

  Duration get duration => Duration(milliseconds: durationMillis);

  /// 兼容旧字段名。
  String get authorName => author;
  String get coverUrl => cover;
  String get titleText => title;

  PlayingTrack copyWith({
    String? url,
    String? title,
    String? author,
    String? cover,
    int? durationMillis,
  }) {
    return PlayingTrack(
      url: url ?? this.url,
      title: title ?? this.title,
      author: author ?? this.author,
      cover: cover ?? this.cover,
      durationMillis: durationMillis ?? this.durationMillis,
    );
  }
}
