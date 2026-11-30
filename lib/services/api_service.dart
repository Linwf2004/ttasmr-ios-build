import 'dart:convert';
import 'package:dio/dio.dart';
import '../model/response_data.dart';
import 'bili_api.dart';

/// 对应源 APK 的 package:ttasmr/services/api_service.dart。
///
/// 实现说明：
///   源 APK 的 `music.90us.net` 接口带未知签名（fx9_ / msf_），无法逆向还原。
///   经抓包与实测确认，音频内容实际来自 B 站（bvid → cid → playurl → dash.audio）。
///   因此这里把 `music.90us.net` 的语义接口映射到 B 站公开 API：
///     getRecommendList / getRankList / categoryAudioList / topicAudioList
///       → BiliApi.search(keyword)
///     getRecommendVideoList / authorVideoList
///       → BiliApi.search(keyword)
///   返回结构统一包装成 ResponseData，页面层无需改动。
class ApiService {
  final BiliApi _bili = BiliApi.instance;

  /// 供播放页直接使用。
  BiliApi get bili => _bili;

  /// 关键字到 B 站搜索词的映射（对应源 App 的分类/话题语义）。
  static const Map<String, String> _keywordMap = {
    'recommend': 'ASMR 助眠',
    'rank': 'ASMR 助眠',
    'topic': 'ASMR',
    'video': 'ASMR 视频',
  };

  ResponseData _wrap(List<BiliVideo> list, {int page = 1}) {
    return ResponseData(
      code: 0,
      message: 'OK',
      success: true,
      total: list.length,
      data: {
        'page': page,
        'list': list.map((v) => v.toMap()).toList(),
      },
    );
  }

  Future<ResponseData> _safeSearch(String keyword, int page) async {
    try {
      final result = await _bili.search(keyword, page: page);
      return _wrap(result.videos, page: page);
    } on BiliException catch (e) {
      return ResponseData.error(e.message);
    } on DioError catch (e) {
      return ResponseData.error(e.message);
    } catch (e) {
      return ResponseData.error('$e');
    }
  }

  // ---------------- 语义接口（保留源 APK 方法名）----------------

  Future<ResponseData> getAppConfig() async => ResponseData(
        code: 0,
        success: true,
        data: {
          'skip_ad_time': 0,
          'maxVideoRewardNum': 0,
          'isShowVideoAdReward': false,
          'announcement_id': null,
        },
      );

  Future<ResponseData> getRecommendList({int page = 1}) =>
      _safeSearch(_keywordMap['recommend']!, page);

  Future<ResponseData> getRecommendVideoList({int page = 1}) =>
      _safeSearch(_keywordMap['video']!, page);

  Future<ResponseData> getRankList({int rankType = 0, int page = 1}) =>
      _safeSearch(_keywordMap['rank']!, page);

  Future<ResponseData> getTopicList({int page = 1}) =>
      _safeSearch(_keywordMap['topic']!, page);

  Future<ResponseData> categoryTopicList({
    required int categoryId,
    int page = 1,
  }) =>
      _safeSearch('ASMR', page);

  Future<ResponseData> categoryAudioList({
    required int categoryId,
    int page = 1,
  }) =>
      _safeSearch('ASMR 助眠', page);

  Future<ResponseData> categoryDetailV2({required int categoryId}) async =>
      ResponseData(code: 0, success: true, data: {'category_id': categoryId});

  Future<ResponseData> authorVideoList({
    required int authorId,
    int page = 1,
  }) =>
      _safeSearch('ASMR', page);

  Future<ResponseData> topicAudioList({required int topicId, int page = 1}) =>
      _safeSearch('ASMR', page);

  Future<ResponseData> getCommentList({required int audioId, int page = 1}) async =>
      ResponseData(code: 0, success: true, data: {'list': []});

  Future<ResponseData> getVideoComments({required int videoId, int page = 1}) async =>
      ResponseData(code: 0, success: true, data: {'list': []});

  Future<ResponseData> sendVideoComment({
    required int videoId,
    required String content,
    required int userId,
  }) async =>
      ResponseData.error('iOS 版暂不支持发评论');

  Future<ResponseData> likeVideoComment({
    required int commentId,
    required int userId,
  }) async =>
      ResponseData.error('iOS 版暂不支持点赞');

  Future<ResponseData> getCollectList({required int userId, int page = 1}) async =>
      ResponseData(code: 0, success: true, data: {'list': []});

  Future<ResponseData> updateIsCollect({
    required int userId,
    required int audioId,
    required bool collect,
  }) async =>
      ResponseData(code: 0, success: true);

  Future<ResponseData> verifyCheckCode({
    required String email,
    required String code,
  }) async =>
      ResponseData.error('iOS 版不支持邮箱绑定');

  // ---------------- B 站直连接口（供播放器调用）----------------

  /// 搜索（供页面直接用，返回列表）。
  Future<List<BiliVideo>> search(String keyword, {int page = 1, String order = 'totalrank'}) async {
    final r = await _bili.search(keyword, page: page, order: order);
    return r.videos;
  }

  /// 搜索（带分页信息）。
  Future<BiliSearchResult> searchResult(String keyword, {int page = 1}) =>
      _bili.search(keyword, page: page);

  /// 解析出可播放的音频流。
  Future<BiliPlayable> resolve(BiliVideo video) => _bili.resolve(video);

  /// 播放地址（高码率优先）。
  Future<String> audioUrl(BiliVideo video) async {
    final p = await _bili.resolve(video);
    return p.best.baseUrl;
  }
}

/// 供调试导出用。
String encodeJson(dynamic v) => jsonEncode(v);
