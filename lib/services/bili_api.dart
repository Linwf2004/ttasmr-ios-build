import 'dart:convert';
import 'package:dio/dio.dart';

/// B 站 API 封装。
///
/// 实测结论（2026-11-30，无需登录、无需 Cookie）：
///   1) 搜索      GET  /x/web-interface/search/all/v2?keyword=xxx      code=0
///   2) 视频详情  GET  /x/web-interface/view?bvid=BVxxx                 code=0 → 拿 cid
///   3) 播放地址  GET  /x/player/playurl?bvid=&cid=&fnval=16&fourk=1    code=0 → dash.audio
///   4) 音频流    返回标准 MP4(fMP4) 分片，Content-Type: video/mp4
///
/// 音频流需要带 Referer: https://www.bilibili.com，否则 403。
class BiliApi {
  BiliApi._();
  static final BiliApi instance = BiliApi._();

  static const String _base = 'https://api.bilibili.com';
  static const String referer = 'https://www.bilibili.com';
  static const String ua =
      'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) '
      'AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1';

  final Dio _dio = Dio(BaseOptions(
    baseUrl: _base,
    connectTimeout: 15000,
    receiveTimeout: 20000,
    headers: {
      'User-Agent': ua,
      'Referer': referer,
      'Accept': 'application/json',
    },
  ));

  /// 搜索视频（type=video），返回原始 video 列表。
  Future<List<BiliVideo>> search(String keyword, {int page = 1}) async {
    final res = await _dio.get('/x/web-interface/search/all/v2', queryParameters: {
      'keyword': keyword,
      'page': page,
    });
    final data = res.data;
    if (data is! Map || data['code'] != 0) {
      throw BiliException(data is Map ? (data['message'] ?? 'search failed') : 'search failed');
    }
    final result = (data['data']?['result'] as List?) ?? const [];
    final videos = <BiliVideo>[];
    for (final block in result) {
      if (block is Map && block['result_type'] == 'video') {
        final list = block['data'];
        if (list is List) {
          for (final item in list) {
            if (item is Map) {
              videos.add(BiliVideo.fromSearchJson(Map<String, dynamic>.from(item)));
            }
          }
        }
      }
    }
    return videos;
  }

  /// 取热门/推荐：用搜索兜底（B 站热门接口需要 wbi 签名，这里避开）。
  Future<List<BiliVideo>> recommend({int page = 1}) => search('ASMR 助眠', page: page);

  /// 视频详情：拿 cid（播放必需的参数）。
  Future<BiliDetail> detail(String bvid) async {
    final res = await _dio.get('/x/web-interface/view', queryParameters: {'bvid': bvid});
    final data = res.data;
    if (data is! Map || data['code'] != 0) {
      throw BiliException(data is Map ? (data['message'] ?? 'view failed') : 'view failed');
    }
    return BiliDetail.fromJson(Map<String, dynamic>.from(data['data']));
  }

  /// 播放地址：返回按码率降序的音频流列表。
  Future<List<BiliAudioStream>> audioStreams({
    required String bvid,
    required int cid,
  }) async {
    final res = await _dio.get('/x/player/playurl', queryParameters: {
      'bvid': bvid,
      'cid': cid,
      'fnval': 16,   // 请求 DASH 格式
      'fourk': 1,
    });
    final data = res.data;
    if (data is! Map || data['code'] != 0) {
      throw BiliException(data is Map ? (data['message'] ?? 'playurl failed') : 'playurl failed');
    }
    final dash = data['data']?['dash'];
    final audios = (dash?['audio'] as List?) ?? const [];
    final out = <BiliAudioStream>[];
    for (final a in audios) {
      if (a is Map) out.add(BiliAudioStream.fromJson(Map<String, dynamic>.from(a)));
    }
    out.sort((x, y) => y.bandwidth.compareTo(x.bandwidth));
    return out;
  }

  /// 一步到位：搜索 → 详情 → 音频流。
  Future<BiliPlayable> resolve(BiliVideo video) async {
    final d = await detail(video.bvid);
    final streams = await audioStreams(bvid: video.bvid, cid: d.cid);
    if (streams.isEmpty) throw BiliException('该视频没有可用的音频流');
    return BiliPlayable(video: video, detail: d, streams: streams);
  }
}

class BiliException implements Exception {
  final String message;
  BiliException(this.message);
  @override
  String toString() => message;
}

class BiliVideo {
  final String bvid;
  final int aid;
  final String title;
  final String cover;
  final String author;
  final int duration; // 秒
  final int play;
  final int danmaku;

  BiliVideo({
    required this.bvid,
    required this.aid,
    required this.title,
    required this.cover,
    required this.author,
    required this.duration,
    required this.play,
    required this.danmaku,
  });

  /// 搜索接口的字段：title 里含 <em> 高亮标签，需要清洗；arcurl 是跳转链接。
  factory BiliVideo.fromSearchJson(Map<String, dynamic> j) {
    int i(dynamic v) => v is int ? v : int.tryParse('$v') ?? 0;
    return BiliVideo(
      bvid: j['bvid']?.toString() ?? '',
      aid: i(j['aid']),
      title: _clean(j['title']?.toString() ?? ''),
      cover: _fixUrl(j['pic']?.toString() ?? ''),
      author: j['author']?.toString() ?? '',
      duration: _parseDuration(j['duration']?.toString() ?? ''),
      play: i(j['play']),
      danmaku: i(j['video_review']),
    );
  }

  /// 转成页面层通用的字段名（与源 APK 的 JSON 键保持一致语义）。
  Map<String, dynamic> toMap() => {
        'bvid': bvid,
        'aid': aid,
        'video_id': aid,
        'audio_id': aid,
        'title': title,
        'cover': cover,
        'author_name': author,
        'duration': duration,
        'duration_millis': duration * 1000,
        'play_count': play,
        'comment_count': danmaku,
        'source': 'bilibili',
      };

  static String _clean(String s) => s
      .replaceAll(RegExp(r'<[^>]+>'), '')
      .replaceAll('&quot;', '"')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>');

  static String _fixUrl(String s) =>
      s.startsWith('//') ? 'https:$s' : s;

  static int _parseDuration(String s) {
    if (s.contains(':')) {
      final parts = s.split(':').map((e) => int.tryParse(e) ?? 0).toList();
      if (parts.length == 2) return parts[0] * 60 + parts[1];
      if (parts.length == 3) return parts[0] * 3600 + parts[1] * 60 + parts[2];
    }
    return int.tryParse(s) ?? 0;
  }
}

class BiliDetail {
  final String bvid;
  final int aid;
  final int cid;
  final String title;
  final String desc;
  final String pic;
  final String owner;
  final int duration;

  BiliDetail({
    required this.bvid,
    required this.aid,
    required this.cid,
    required this.title,
    required this.desc,
    required this.pic,
    required this.owner,
    required this.duration,
  });

  factory BiliDetail.fromJson(Map<String, dynamic> j) {
    int i(dynamic v) => v is int ? v : int.tryParse('$v') ?? 0;
    return BiliDetail(
      bvid: j['bvid']?.toString() ?? '',
      aid: i(j['aid']),
      cid: i(j['cid']),
      title: j['title']?.toString() ?? '',
      desc: j['desc']?.toString() ?? '',
      pic: BiliVideo._fixUrl(j['pic']?.toString() ?? ''),
      owner: (j['owner'] as Map?)?['name']?.toString() ?? '',
      duration: i(j['duration']),
    );
  }
}

class BiliAudioStream {
  final int id;          // 30216=64K 30232=132K 30280=192K
  final int bandwidth;
  final String codecs;
  final String baseUrl;
  final List<String> backupUrls;

  BiliAudioStream({
    required this.id,
    required this.bandwidth,
    required this.codecs,
    required this.baseUrl,
    required this.backupUrls,
  });

  /// 30216=64K / 30232=132K / 30280=192K
  String get qualityLabel {
    switch (id) {
      case 30216:
        return '64K';
      case 30232:
        return '132K';
      case 30280:
        return '192K';
      default:
        return '${(bandwidth / 1000).round()}K';
    }
  }

  factory BiliAudioStream.fromJson(Map<String, dynamic> j) {
    int i(dynamic v) => v is int ? v : int.tryParse('$v') ?? 0;
    final backup = (j['backupUrl'] as List?)?.map((e) => e.toString()).toList() ?? <String>[];
    return BiliAudioStream(
      id: i(j['id']),
      bandwidth: i(j['bandwidth']),
      codecs: j['codecs']?.toString() ?? '',
      baseUrl: j['baseUrl']?.toString() ?? j['base_url']?.toString() ?? '',
      backupUrls: backup,
    );
  }
}

class BiliPlayable {
  final BiliVideo video;
  final BiliDetail detail;
  final List<BiliAudioStream> streams;

  BiliPlayable({required this.video, required this.detail, required this.streams});

  BiliAudioStream get best => streams.first;
}

/// 调试用：把 JSON 打成字符串。
String prettyJson(dynamic v) => const JsonEncoder.withIndent('  ').convert(v);
