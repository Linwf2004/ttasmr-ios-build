/// 对应源 APK 的 package:ttasmr/model/response_data.dart。
///
/// 字段名来自 libapp.so 的 JSON 键表：code / message / data / total 等。
class ResponseData {
  int? code;
  String? message;
  dynamic data;
  int? total;
  bool? success;

  ResponseData({this.code, this.message, this.data, this.total, this.success});

  factory ResponseData.fromJson(Map<String, dynamic> json) {
    return ResponseData(
      code: json['code'] is num ? (json['code'] as num).toInt() : null,
      message: json['message']?.toString() ?? json['msg']?.toString(),
      data: json['data'],
      total: json['total'] is num ? (json['total'] as num).toInt() : null,
      success: json['success'] is bool ? json['success'] as bool : null,
    );
  }

  factory ResponseData.error(String? msg) =>
      ResponseData(code: -1, message: msg ?? 'request_failed', success: false);

  bool get ok => success == true || code == 0 || code == 200;

  /// 从 data 里取列表并逐项映射，兼容 {list: []} 与直接数组两种返回。
  List<T> list<T>(T Function(Map<String, dynamic>) mapper) {
    dynamic raw = data;
    if (raw is Map && raw['list'] is List) raw = raw['list'];
    if (raw is! List) return <T>[];
    return raw
        .whereType<Map>()
        .map((e) => mapper(Map<String, dynamic>.from(e)))
        .toList();
  }
}
