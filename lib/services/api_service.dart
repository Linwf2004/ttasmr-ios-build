import 'dart:convert';
import 'package:dio/dio.dart';
import '../config/service_url.dart';
import '../model/response_data.dart';

/// 对应源 APK 的 package:ttasmr/services/api_service.dart。
///
/// 请求头与参数命名按 libapp.so 中还原出的 JSON 键构造
/// （user_id / topic_id / category_id / audio_id / comment_id / page 等）。
class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: ServiceUrl.base,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: {
        'User-Agent': 'ttasmr/4.3.3 (flutter; ios)',
        'Accept': 'application/json',
      },
    ));
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        // 源 APK 使用明文 http + 未签名参数，这里保持同构
        handler.next(options);
      },
      onError: (e, handler) => handler.next(e),
    ));
  }

  Future<ResponseData> _post(String path, Map<String, dynamic> data) async {
    try {
      final res = await _dio.post(path, data: data);
      return ResponseData.fromJson(_asMap(res.data));
    } on DioError catch (e) {
      return ResponseData.error(e.message ?? '946');
    }
  }

  Map<String, dynamic> _asMap(dynamic raw) {
    if (raw is Map) return Map<String, dynamic>.from(raw);
    if (raw is String && raw.isNotEmpty) {
      final decoded = jsonDecode(raw);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    }
    return <String, dynamic>{};
  }

  // ---------------- 接口 ----------------

  Future<ResponseData> getAppConfig() =>
      _post(ServiceUrl.appConfig, {});

  Future<ResponseData> getRecommendList({int page = 1}) =>
      _post(ServiceUrl.getRecommendList, {'page': page});

  Future<ResponseData> getRecommendVideoList({int page = 1}) =>
      _post(ServiceUrl.getRecommendVideoList, {'page': page});

  Future<ResponseData> getRankList({int rankType = 0, int page = 1}) =>
      _post(ServiceUrl.getRankList, {'rankType': rankType, 'page': page});

  Future<ResponseData> getTopicList({int page = 1}) =>
      _post(ServiceUrl.getTopicList, {'page': page});

  Future<ResponseData> categoryTopicList({required int categoryId, int page = 1}) =>
      _post(ServiceUrl.categoryTopicList, {'category_id': categoryId, 'page': page});

  Future<ResponseData> categoryAudioList({required int categoryId, int page = 1}) =>
      _post(ServiceUrl.categoryAudioList, {'category_id': categoryId, 'page': page});

  Future<ResponseData> categoryDetailV2({required int categoryId}) =>
      _post(ServiceUrl.categoryDetailV2, {'category_id': categoryId});

  Future<ResponseData> authorVideoList({required int authorId, int page = 1}) =>
      _post(ServiceUrl.authorVideoList, {'author_id': authorId, 'page': page});

  Future<ResponseData> topicAudioList({required int topicId, int page = 1}) =>
      _post(ServiceUrl.topicAudioList, {'topic_id': topicId, 'page': page});

  Future<ResponseData> getCommentList({required int audioId, int page = 1}) =>
      _post(ServiceUrl.getCommentList, {'audio_id': audioId, 'page': page});

  Future<ResponseData> getVideoComments({required int videoId, int page = 1}) =>
      _post(ServiceUrl.getVideoComments, {'video_id': videoId, 'page': page});

  Future<ResponseData> sendVideoComment({
    required int videoId,
    required String content,
    required int userId,
  }) =>
      _post(ServiceUrl.sendVideoComment, {
        'video_id': videoId,
        'content': content,
        'user_id': userId,
      });

  Future<ResponseData> likeVideoComment({
    required int commentId,
    required int userId,
  }) =>
      _post(ServiceUrl.likeVideoComment, {
        'comment_id': commentId,
        'user_id': userId,
      });

  Future<ResponseData> getCollectList({required int userId, int page = 1}) =>
      _post(ServiceUrl.getCollectList, {'user_id': userId, 'page': page});

  Future<ResponseData> updateIsCollect({
    required int userId,
    required int audioId,
    required bool collect,
  }) =>
      _post(ServiceUrl.updateIsCollect, {
        'user_id': userId,
        'audio_id': audioId,
        'is_show': collect,
      });

  Future<ResponseData> verifyCheckCode({
    required String email,
    required String code,
  }) =>
      _post(ServiceUrl.verifyCheckCode, {'email': email, 'code': code});
}
