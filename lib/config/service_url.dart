/// 后端服务地址。
///
/// 源串：libapp.so 内的 `http://music.90us.net/ttasmr/`、`https://img.kuaixiangwl.com`、
/// `http://p1.music.126.net` / `http://p2.music.126.net`（网易 CDN 兜底）。
class ServiceUrl {
  /// 主站 API 根（安卓端为明文 http，manifest 中 usesCleartextTraffic=true）。
  /// iOS 需在 Info.plist 中放开 ATS 例外，见 ios/Runner/Info.plist。
  static const String base = 'http://music.90us.net/ttasmr/';

  /// 图片 CDN。
  static const String imageHost = 'https://img.kuaixiangwl.com';

  /// 网易云音乐图片兜底。
  static const String neteaseImage1 = 'http://p1.music.126.net';
  static const String neteaseImage2 = 'http://p2.music.126.net';

  /// B 站视频解析（视频页里的 bilibili 播放源）。
  static const String bilibiliPlayUrl = 'http://api.bilibili.com/x/player/playurl?bvid=';
  static const String bilibiliWeb = 'https://www.bilibili.com';

  // ---------------- 接口路径（由方法表还原） ----------------

  static const String getRecommendList = 'getRecommendList';
  static const String getRecommendVideoList = 'getRecommendVideoList';
  static const String getRankList = 'getRankList';
  static const String getTopicList = 'getTopicList';
  static const String getCollectList = 'getCollectList';
  static const String getCommentList = 'getCommentList';
  static const String getVideoComments = 'get_video_comments';
  static const String sendVideoComment = 'send_video_comment';
  static const String likeVideoComment = 'like_video_comment';
  static const String categoryTopicList = 'categoryTopicList';
  static const String categoryAudioList = 'categoryAudioList';
  static const String categoryDetailV2 = 'categoryDetailV2';
  static const String authorVideoList = 'authorVideoList';
  static const String topicAudioList = 'topic_audio_list';
  static const String verifyCheckCode = 'verifyCheckCode';
  static const String updateIsCollect = 'updateIsCollect';
  static const String appConfig = 'app_config';
}
