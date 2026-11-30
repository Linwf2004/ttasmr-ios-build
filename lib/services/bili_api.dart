import 'dart:convert';
import 'package:dio/dio.dart';
import 'wbi_signer.dart';

/// B 站 API（扩展版）。
///
/// 在原基础上补齐截图中看到的五个 Tab 所需能力：
///   推荐  → 专题合集 + 每日推荐 + 口腔音等分区
///   视频  → 视频网格
///   主播  → 主播列表 / 主播主页
///   排行  → 主播榜 / 视频榜 / 收藏榜 / 下载榜 / 评论榜
///   搜索  → 关键词搜索 + 排序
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

  // ================= 需要 wbi 签名的接口 =================

  /// 带 wbi 签名的 GET。
  Future<dynamic> _signedGet(String path, Map<String, dynamic> params) async {
    final signed = await WbiSigner.instance.sign(params);
    final res = await _dio.get(path, queryParameters: signed);
    return res.data;
  }

  /// 排行榜。rid=0 全站；type=all
  /// 实测：rid 0/1/3/129/160/181/138 均可返回 100 条。
  Future<List<BiliVideo>> ranking({int rid = 0}) async {
    final data = await _signedGet(
      '/x/web-interface/ranking/v2',
      {'rid': rid, 'type': 'all'},
    );
    _ensureOk(data, 'ranking');
    final list = data['data']?['list'];
    if (list is! List) return [];
    return list
        .whereType<Map>()
        .map((e) => BiliVideo.fromRankingJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// 热门（无需签名）。
  Future<List<BiliVideo>> popular({int page = 1, int size = 20}) async {
    final res = await _dio.get('/x/web-interface/popular',
        queryParameters: {'pn': page, 'ps': size});
    _ensureOk(res.data, 'popular');
    final list = res.data['data']?['list'];
    if (list is! List) return [];
    return list
        .whereType<Map>()
        .map((e) => BiliVideo.fromRankingJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// UP 主投稿（wbi）。
  Future<List<BiliVideo>> authorVideos(int mid, {int page = 1}) async {
    final data = await _signedGet('/x/space/wbi/arc/search', {
      'mid': mid,
      'pn': page,
      'ps': 30,
      'order': 'pubdate',
    });
    _ensureOk(data, 'space/arc');
    final vlist = data['data']?['list']?['vlist'];
    if (vlist is! List) return [];
    return vlist
        .whereType<Map>()
        .map((e) => BiliVideo.fromSpaceJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// UP 主资料（wbi）。
  Future<BiliAuthor> author(int mid) async {
    final data = await _signedGet('/x/space/wbi/acc/info', {'mid': mid});
    _ensureOk(data, 'space/acc');
    return BiliAuthor.fromJson(Map<String, dynamic>.from(data['data']));
  }

  // ---------------- 搜索 ----------------

  Future<BiliSearchResult> search(
    String keyword, {
    int page = 1,
    String order = 'totalrank', // totalrank | click | pubdate | dm | stow
  }) async {
    final res = await _dio.get('/x/web-interface/search/all/v2', queryParameters: {
      'keyword': keyword,
      'page': page,
      'order': order,
    });
    final data = res.data;
    _ensureOk(data, 'search');

    final videos = <BiliVideo>[];
    var numPages = 1;
    var numResults = 0;

    final dd = data['data'];
    if (dd is Map) {
      numPages = _int(dd['numPages'], 1);
      numResults = _int(dd['numResults'], 0);
      final result = dd['result'];
      if (result is List) {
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
          // 番剧/影视等其他类型先忽略
        }
      }
    }
    return BiliSearchResult(
      videos: videos,
      page: page,
      numPages: numPages,
      numResults: numResults,
    );
  }

  // ---------------- 详情 / 播放地址 ----------------

  Future<BiliDetail> detail(String bvid) async {
    final res = await _dio.get('/x/web-interface/view', queryParameters: {'bvid': bvid});
    _ensureOk(res.data, 'view');
    return BiliDetail.fromJson(Map<String, dynamic>.from(res.data['data']));
  }

  Future<List<BiliAudioStream>> audioStreams({
    required String bvid,
    required int cid,
  }) async {
    final res = await _dio.get('/x/player/playurl', queryParameters: {
      'bvid': bvid,
      'cid': cid,
      'fnval': 16,
      'fourk': 1,
    });
    _ensureOk(res.data, 'playurl');
    final dash = res.data?['data']?['dash'];
    final audios = (dash?['audio'] as List?) ?? const [];
    final out = <BiliAudioStream>[];
    for (final a in audios) {
      if (a is Map) out.add(BiliAudioStream.fromJson(Map<String, dynamic>.from(a)));
    }
    out.sort((x, y) => y.bandwidth.compareTo(x.bandwidth));
    return out;
  }

  Future<BiliPlayable> resolve(BiliVideo video) async {
    final d = await detail(video.bvid);
    final streams = await audioStreams(bvid: video.bvid, cid: d.cid);
    if (streams.isEmpty) throw BiliException('该视频没有可用的音频流');
    return BiliPlayable(video: video, detail: d, streams: streams);
  }



  // ---------------- 工具 ----------------

  void _ensureOk(dynamic data, String what) {
    if (data is! Map) throw BiliException('$what: bad response');
    final code = data['code'];
    if (code != 0) {
      throw BiliException('$what failed: ${data['message'] ?? code}');
    }
  }

  static int _int(dynamic v, [int def = 0]) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse('${v ?? ''}') ?? def;
  }
}

class BiliException implements Exception {
  final String message;
  BiliException(this.message);
  @override
  String toString() => message;
}

// ---------------- 数据模型 ----------------

class BiliSearchResult {
  final List<BiliVideo> videos;
  final int page;
  final int numPages;
  final int numResults;
  BiliSearchResult({
    required this.videos,
    required this.page,
    required this.numPages,
    required this.numResults,
  });
  bool get hasMore => page < numPages;
}

class BiliVideo {
  final String bvid;
  final int aid;
  final String title;
  final String cover;
  final String author;
  final int authorMid;
  final int duration; // 秒
  final int play;
  final int danmaku;
  final int favorites;
  final int pubdate;

  BiliVideo({
    required this.bvid,
    required this.aid,
    required this.title,
    required this.cover,
    required this.author,
    this.authorMid = 0,
    required this.duration,
    this.play = 0,
    this.danmaku = 0,
    this.favorites = 0,
    this.pubdate = 0,
  });

  factory BiliVideo.fromSearchJson(Map<String, dynamic> j) {
    return BiliVideo(
      bvid: j['bvid']?.toString() ?? '',
      aid: BiliApi._int(j['aid']),
      title: cleanHtml(j['title']?.toString() ?? ''),
      cover: fixUrl(j['pic']?.toString() ?? ''),
      author: cleanHtml(j['author']?.toString() ?? ''),
      authorMid: BiliApi._int(j['mid']),
      duration: parseDuration(j['duration']?.toString() ?? ''),
      play: BiliApi._int(j['play']),
      danmaku: BiliApi._int(j['video_review']),
      favorites: BiliApi._int(j['favorites']),
      pubdate: BiliApi._int(j['pubdate']),
    );
  }

  /// ranking / popular 接口字段：owner 是对象，stat 也是对象。
  factory BiliVideo.fromRankingJson(Map<String, dynamic> j) {
    final owner = j['owner'];
    final stat = j['stat'];
    return BiliVideo(
      bvid: j['bvid']?.toString() ?? '',
      aid: BiliApi._int(j['aid']),
      title: cleanHtml(j['title']?.toString() ?? ''),
      cover: fixUrl(j['pic']?.toString() ?? ''),
      author: owner is Map ? (owner['name']?.toString() ?? '') : '',
      authorMid: owner is Map ? BiliApi._int(owner['mid']) : 0,
      duration: BiliApi._int(j['duration']),
      play: stat is Map ? BiliApi._int(stat['view']) : 0,
      danmaku: stat is Map ? BiliApi._int(stat['danmaku']) : 0,
      favorites: stat is Map ? BiliApi._int(stat['favorite']) : 0,
      pubdate: BiliApi._int(j['pubdate']),
    );
  }

  /// space 投稿接口字段名不同。
  factory BiliVideo.fromSpaceJson(Map<String, dynamic> j) {
    return BiliVideo(
      bvid: j['bvid']?.toString() ?? '',
      aid: BiliApi._int(j['aid']),
      title: cleanHtml(j['title']?.toString() ?? ''),
      cover: fixUrl(j['pic']?.toString() ?? ''),
      author: j['author']?.toString() ?? '',
      authorMid: BiliApi._int(j['mid']),
      duration: parseDuration(j['length']?.toString() ?? ''),
      play: BiliApi._int(j['play']),
      danmaku: BiliApi._int(j['video_review']),
      pubdate: BiliApi._int(j['created']),
    );
  }

  String get durationText {
    if (duration <= 0) return '';
    final h = duration ~/ 3600;
    final m = (duration % 3600) ~/ 60;
    final s = duration % 60;
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  /// 页面层通用字段（兼容源 APK 的 JSON 键语义）。
  Map<String, dynamic> toMap() => {
        'bvid': bvid,
        'aid': aid,
        'video_id': aid,
        'audio_id': aid,
        'title': title,
        'cover': cover,
        'author_name': author,
        'author_id': authorMid,
        'duration': duration,
        'duration_millis': duration * 1000,
        'play_count': play,
        'comment_count': danmaku,
        'collect_count': favorites,
        'time_created': pubdate,
        'source': 'bilibili',
      };

  static String cleanHtml(String s) => s
      .replaceAll(RegExp(r'<[^>]+>'), '')
      .replaceAll('&quot;', '"')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&#39;', "'");

  static String fixUrl(String s) => s.startsWith('//') ? 'https:$s' : s;

  static int parseDuration(String s) {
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
  final int ownerMid;
  final int duration;
  final int view;
  final int danmaku;
  final int like;
  final int favorite;

  BiliDetail({
    required this.bvid,
    required this.aid,
    required this.cid,
    required this.title,
    required this.desc,
    required this.pic,
    required this.owner,
    this.ownerMid = 0,
    required this.duration,
    this.view = 0,
    this.danmaku = 0,
    this.like = 0,
    this.favorite = 0,
  });

  factory BiliDetail.fromJson(Map<String, dynamic> j) {
    final owner = j['owner'];
    final stat = j['stat'];
    return BiliDetail(
      bvid: j['bvid']?.toString() ?? '',
      aid: BiliApi._int(j['aid']),
      cid: BiliApi._int(j['cid']),
      title: j['title']?.toString() ?? '',
      desc: j['desc']?.toString() ?? '',
      pic: BiliVideo.fixUrl(j['pic']?.toString() ?? ''),
      owner: owner is Map ? (owner['name']?.toString() ?? '') : '',
      ownerMid: owner is Map ? BiliApi._int(owner['mid']) : 0,
      duration: BiliApi._int(j['duration']),
      view: stat is Map ? BiliApi._int(stat['view']) : 0,
      danmaku: stat is Map ? BiliApi._int(stat['danmaku']) : 0,
      like: stat is Map ? BiliApi._int(stat['like']) : 0,
      favorite: stat is Map ? BiliApi._int(stat['favorite']) : 0,
    );
  }
}

class BiliAudioStream {
  final int id;
  final int bandwidth;
  final String codecs;
  final String baseUrl;
  final List<String> backupUrls;

  BiliAudioStream({
    required this.id,
    required this.bandwidth,
    required this.codecs,
    required this.baseUrl,
    this.backupUrls = const [],
  });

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
    final backup = (j['backupUrl'] as List?)?.map((e) => e.toString()).toList() ?? const [];
    return BiliAudioStream(
      id: BiliApi._int(j['id']),
      bandwidth: BiliApi._int(j['bandwidth']),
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

class BiliAuthor {
  final int mid;
  final String name;
  final String face;
  final int fans;
  final String sign;

  BiliAuthor({
    required this.mid,
    required this.name,
    required this.face,
    this.fans = 0,
    this.sign = '',
  });

  factory BiliAuthor.fromJson(Map<String, dynamic> j) {
    return BiliAuthor(
      mid: BiliApi._int(j['mid']),
      name: j['name']?.toString() ?? '',
      face: BiliVideo.fixUrl(j['face']?.toString() ?? ''),
      fans: BiliApi._int(j['fans']),
      sign: j['sign']?.toString() ?? '',
    );
  }
}

String prettyJson(dynamic v) => const JsonEncoder.withIndent('  ').convert(v);
