import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';

/// B 站 WBI 签名。
///
/// 背景：`/x/web-interface/ranking/v2`、`/x/space/wbi/*` 等接口会校验
/// w_rid 参数，缺失即返回 -352（风控）。签名流程：
///   1) GET /x/web-interface/nav 取 wbi_img.img_url / sub_url
///   2) 从 URL 文件名截取 img_key / sub_key（各 32 hex）
///   3) 拼成 64 字符后用固定混排表重排，取前 32 位得 mixin_key
///   4) 参数加 wts=秒级时间戳，按 key 排序，过滤 "!'()*" 后 urlencode
///   5) w_rid = md5(query + mixin_key)
class WbiSigner {
  WbiSigner._();
  static final WbiSigner instance = WbiSigner._();

  static const String _navUrl = 'https://api.bilibili.com/x/web-interface/nav';
  static const String ua =
      'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) '
      'AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1';

  static const List<int> _mixinKeyEncTab = [
    46, 47, 18, 2, 53, 8, 23, 32, 15, 50, 10, 31, 58, 3, 45, 35, 27, 43, 5, 49,
    33, 9, 42, 19, 29, 28, 14, 39, 12, 38, 41, 13, 37, 48, 7, 16, 24, 55, 40,
    61, 26, 17, 0, 1, 60, 51, 30, 4, 22, 25, 54, 21, 56, 59, 6, 63, 57, 62, 11,
    36, 20, 34, 44, 52,
  ];

  String? _imgKey;
  String? _subKey;
  String? _mixinKey;
  DateTime? _fetchedAt;

  final Dio _dio = Dio(BaseOptions(
    connectTimeout: 15000,
    receiveTimeout: 15000,
    headers: {'User-Agent': ua, 'Referer': 'https://www.bilibili.com'},
  ));

  /// key 每 24h 轮换，这里 6 小时刷新一次。
  bool get _stale {
    final t = _fetchedAt;
    if (t == null) return true;
    return DateTime.now().difference(t).inHours >= 6;
  }

  Future<void> _refresh() async {
    final res = await _dio.get(_navUrl);
    final data = res.data;
    if (data is! Map || data['code'] != 0) {
      throw Exception('wbi nav failed: ${data is Map ? data['message'] : 'null'}');
    }
    final wbi = data['data']?['wbi_img'];
    final imgUrl = wbi?['img_url']?.toString() ?? '';
    final subUrl = wbi?['sub_url']?.toString() ?? '';
    if (imgUrl.isEmpty || subUrl.isEmpty) {
      throw Exception('wbi_img missing');
    }
    _imgKey = _keyFromUrl(imgUrl);
    _subKey = _keyFromUrl(subUrl);
    _mixinKey = _mixKey('$_imgKey$_subKey');
    _fetchedAt = DateTime.now();
  }

  static String _keyFromUrl(String url) {
    final name = url.split('/').last.split('.').first;
    return name;
  }

  static String _mixKey(String raw) {
    final sb = StringBuffer();
    for (final i in _mixinKeyEncTab) {
      if (i < raw.length) sb.write(raw[i]);
    }
    final s = sb.toString();
    return s.length > 32 ? s.substring(0, 32) : s;
  }

  /// 给参数加上 wts 与 w_rid，返回可直接拼到 query 的 Map。
  Future<Map<String, String>> sign(Map<String, dynamic> params) async {
    if (_stale || _mixinKey == null) {
      await _refresh();
    }
    final p = <String, String>{};
    params.forEach((k, v) {
      p[k] = v?.toString() ?? '';
    });
    p['wts'] = '${DateTime.now().millisecondsSinceEpoch ~/ 1000}';

    final keys = p.keys.toList()..sort();
    final filtered = <String, String>{};
    for (final k in keys) {
      // 官方要求过滤 "!'()*" 这几个字符
      filtered[k] = p[k]!.replaceAll(RegExp(r"[!'()*]"), '');
    }

    final query = filtered.entries
        .map((e) => '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(e.value)}')
        .join('&');

    final wRid = md5.convert(utf8.encode('$query$_mixinKey')).toString();
    filtered['w_rid'] = wRid;
    return filtered;
  }

  /// 调试：导出当前 mixin key。
  String? get mixinKey => _mixinKey;
}
