/// 对应 package:ttasmr/model/comment.dart。
class Comment {
  int? commentId;
  int? audioId;
  int? videoId;
  int? userId;
  String? userName;
  String? userAvatar;
  String? content;
  int? likes;
  bool? commentLikeValid;
  int? timeCreated;
  int? parentId;

  Comment({
    this.commentId,
    this.audioId,
    this.videoId,
    this.userId,
    this.userName,
    this.userAvatar,
    this.content,
    this.likes,
    this.commentLikeValid,
    this.timeCreated,
    this.parentId,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    int? i(String k) => json[k] is num ? (json[k] as num).toInt() : int.tryParse('${json[k]}');
    return Comment(
      commentId: i('comment_id'),
      audioId: i('audio_id'),
      videoId: i('video_id'),
      userId: i('user_id'),
      userName: json['user_name']?.toString(),
      userAvatar: json['user_avatar']?.toString(),
      content: json['content']?.toString(),
      likes: i('likes'),
      commentLikeValid: json['comment_like_valid'] == 1 ||
          json['comment_like_valid'] == true,
      timeCreated: i('time_created'),
      parentId: i('parent_id'),
    );
  }
}
