/// 对应 package:ttasmr/model/video.dart。
/// 字段名取自 libapp.so JSON 键表：audio_id / audio_url / audio_url_high /
/// audio_url_low / audio_url_medium / audio_type / video_url / video_id /
/// duration_millis / author_id / author_name / author_avatar / topic_id 等。
class Video {
  int? audioId;
  int? videoId;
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
    int? i(String k) => json[k] is num ? (json[k] as num).toInt() : int.tryParse('${json[k]}');
    String? s(String k) => json[k]?.toString();
    bool? b(String k) => json[k] is bool ? json[k] as bool : (json[k] == 1 || json[k] == '1');

    return Video(
      audioId: i('audio_id'),
      videoId: i('video_id'),
      title: s('title') ?? s('audio_name') ?? s('video_name'),
      cover: s('cover') ?? s('audio_cover'),
      audioUrl: s('audio_url'),
      audioUrlLow: s('audio_url_low'),
      audioUrlMedium: s('audio_url_medium'),
      audioUrlHigh: s('audio_url_high'),
      videoUrl: s('video_url'),
      durationMillis: i('duration_millis'),
      audioType: i('audio_type'),
      topicId: i('topic_id'),
      topicName: s('topic_name'),
      categoryId: i('category_id'),
      categoryName: s('category_name'),
      authorId: i('author_id'),
      authorName: s('author_name'),
      authorAvatar: s('author_avatar'),
      likeCount: i('likes'),
      commentCount: i('comment_count'),
      isCollect: b('is_collect'),
      collectCount: i('collect_count'),
      playCount: i('play_count'),
      timeCreated: i('time_created'),
    );
  }

  /// 依网络情况挑选合适的音频地址（原 APK 有 低/中/高 三档）。
  String get bestAudioUrl {
    if (audioUrlHigh != null && audioUrlHigh!.isNotEmpty) return audioUrlHigh!;
    if (audioUrl != null && audioUrl!.isNotEmpty) return audioUrl!;
    if (audioUrlMedium != null && audioUrlMedium!.isNotEmpty) return audioUrlMedium!;
    return audioUrlLow ?? '';
  }

  Duration get duration => Duration(milliseconds: durationMillis ?? 0);
}
