import 'package:flutter/material.dart';
import '../common/app_config.dart';
import '../services/api_service.dart';
import '../model/response_data.dart';

/// 对应 package:ttasmr/services/app_service.dart。
/// 负责 app_config 拉取、版本检查、任务引导与免广告状态，对应安卓侧
/// Umeng/Pangle 初始化之外的应用级逻辑。
class AppService {
  static AppConfig config = AppConfig.empty();
  static bool taskGuideEnabled = false;

  final ApiService _api = ApiService();

  Future<void> loadConfig() async {
    try {
      final ResponseData res = await _api.getAppConfig();
      if (res.data is Map) {
        config = AppConfig.fromJson(Map<String, dynamic>.from(res.data));
      }
    } catch (_) {
      config = AppConfig.empty();
    }
  }
}

/// 供 main() 直接使用的加载入口（对应 lib/app_config.dart 的用法）。
class AppConfigLoader {
  static Future<void> load() => AppService().loadConfig();
}
