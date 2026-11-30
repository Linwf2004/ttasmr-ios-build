/// 对应 package:ttasmr/model/video.dart。
///
/// 字段语义已对齐 B 站数据源：
///   video_id / bvid  → B 站视频 ID
///   audio_id         → aid（数字 ID）
///   audio_url_high   → playurl 解析出的 dash.audio[0].baseUrl
class Video {
  int? audioId;
  int? videoId;
  String? bvid;
  String? title;
  String? cover;
  String? audioUrl;
  String? audioUrlLow;
  String? audioUrlMedium;
  String? audioUrlHigh;
  String? videoUrl;
  int? durationMillis;
  int? audioType;
  int? topicId;
  String? topicName;
  int? categoryId;
  String? categoryName;
  int? authorId;
  String? authorName;
  String? authorAvatar;
  int? likeCount;
  int? commentCount;
  bool? isCollect;
  int? collectCount;
  int? playCount;
  int? timeCreated;

  Video({
    this.audioId,
    this.videoId,
    this.bvid,
    this.title,
    this.cover,
    this.audioUrl,
    this.audioUrlLow,
    this.audioUrlMedium,
    this.audioUrlHigh,
    this.videoUrl,
    this.durationMillis,
    this.audioType,
    this.topicId,
    this.topicName,
    this.categoryId,
    this.categoryName,
    this.authorId,
    this.authorName,
    this.authorAvatar,
    this.likeCount,
    this.commentCount,
    this.isCollect,
    this.collectCount,
    this.playCount,
    this.timeCreated,
  });

  factory Video.fromJson(Map<String, dynamic> json) {
    int? i(String k) {
      final v = json[k];
      if (v is num) return v.toInt();
      return int.tryParse('${v ?? ''}');
    }

    String? s(String k) => json[k]?.toString();

    return Video(
      audioId: i('audio_id'),
      videoId: i('video_id'),
      bvid: s('bvid'),
      title: s('title') ?? s('audio_name') ?? s('video_name'),
      cover: s('cover') ?? s('audio_cover'),
      audioUrl: s('audio_url'),
      audioUrlLow: s('audio_url_low'),
      audioUrlMedium: s('audio_url_medium'),
      audioUrlHigh: s('audio_url_high'),
      videoUrl: s('video_url'),
      durationMillis: i('duration_millis') ??
          ((i('duration') ?? 0) * 1000),
      audioType: i('audio_type'),
      topicId: i('topic_id'),
      topicName: s('topic_name'),
      categoryId: i('category_id'),
      categoryName: s('category_name'),
      authorId: i('author_id'),
      authorName: s('author_name'),
      authorAvatar: s('author_avatar'),
      likeCount: i('likes'),
      commentCount: i('comment_count') ?? i('danmaku'),
      isCollect: json['is_collect'] == 1 || json['is_collect'] == true,
      collectCount: i('collect_count'),
      playCount: i('play_count'),
      timeCreated: i('time_created'),
    );
  }

  Video copyWith({
    String? bvid,
    String? title,
    String? cover,
    String? audioUrlHigh,
    int? durationMillis,
    String? authorName,
  }) {
    return Video(
      audioId: audioId,
      videoId: videoId,
      bvid: bvid ?? this.bvid,
      title: title ?? this.title,
      cover: cover ?? this.cover,
      audioUrl: audioUrl,
      audioUrlLow: audioUrlLow,
      audioUrlMedium: audioUrlMedium,
      audioUrlHigh: audioUrlHigh ?? this.audioUrlHigh,
      videoUrl: videoUrl,
      durationMillis: durationMillis ?? this.durationMillis,
      audioType: audioType,
      topicId: topicId,
      topicName: topicName,
      categoryId: categoryId,
      categoryName: categoryName,
      authorId: authorId,
      authorName: authorName ?? this.authorName,
      authorAvatar: authorAvatar,
      likeCount: likeCount,
      commentCount: commentCount,
      isCollect: isCollect,
      collectCount: collectCount,
      playCount: playCount,
      timeCreated: timeCreated,
    );
  }

  /// 依可用性挑选音频地址（高码率优先）。
  String get bestAudioUrl {
    if (audioUrlHigh != null && audioUrlHigh!.isNotEmpty) return audioUrlHigh!;
    if (audioUrl != null && audioUrl!.isNotEmpty) return audioUrl!;
    if (audioUrlMedium != null && audioUrlMedium!.isNotEmpty) {
      return audioUrlMedium!;
    }
    return audioUrlLow ?? '';
  }

  Duration get duration => Duration(milliseconds: durationMillis ?? 0);
}
