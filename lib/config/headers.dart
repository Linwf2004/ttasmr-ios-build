/// 对应 package:ttasmr/config/headers.dart。
/// 源 APK 的请求头集合（User-Agent 中的 ttmusic_app / ttasmr_app 标识、
/// token、device 信息均来自这里）。
class Headers {
  Headers._();

  /// 默认请求头。键名沿用 libapp.so 中出现的字符串。
  static Map<String, String> get base => {
        'User-Agent': 'ttasmr_app/4.3.3 (ios; flutter)',
        'Accept': 'application/json, text/plain, */*',
        'Accept-Language': 'zh-CN,zh;q=0.9',
      };

  /// 带 token 的请求头。
  static Map<String, String> withToken(String token) => {
        ...base,
        if (token.isNotEmpty) 'Authorization': 'Bearer $token',
        if (token.isNotEmpty) 'token': token,
      };

  /// 下载请求头（安卓端 flutter_downloader 用的同一套）。
  static Map<String, String> get download => {
        'User-Agent': 'ttasmr_app/4.3.3 (ios; flutter)',
        'Referer': 'https://www.bilibili.com',
      };
}
