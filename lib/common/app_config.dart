/// 应用全局配置。
///
/// 字段名与序列化键全部来自 libapp.so 的字符串表（app_config / help_config /
/// reward_ad / skip_ad_time / download_times 等），保持与安卓端后端契约一致。
class AppConfig {
  String? announcementId;
  int? skipAdTime;
  int? maxVideoRewardNum;
  int? downloadTimes;
  bool? isShowVideoAdReward;
  bool? isShowUrlRewardOne;
  bool? isShowUrlRewardTwo;
  String? urlRewardOneTitle;
  String? urlRewardOneContent;
  String? urlRewardOneUrl;
  String? urlRewardTwoTitle;
  String? urlRewardTwoContent;
  String? urlRewardTwoUrl;
  HelpConfig? helpConfig;
  String? qqGroup;
  String? webUrl;

  AppConfig({
    this.announcementId,
    this.skipAdTime,
    this.maxVideoRewardNum,
    this.downloadTimes,
    this.isShowVideoAdReward,
    this.isShowUrlRewardOne,
    this.isShowUrlRewardTwo,
    this.urlRewardOneTitle,
    this.urlRewardOneContent,
    this.urlRewardOneUrl,
    this.urlRewardTwoTitle,
    this.urlRewardTwoContent,
    this.urlRewardTwoUrl,
    this.helpConfig,
    this.qqGroup,
    this.webUrl,
  });

  factory AppConfig.fromJson(Map<String, dynamic> json) {
    return AppConfig(
      announcementId: json['announcement_id']?.toString(),
      skipAdTime: _JsonCast.toInt(json['skip_ad_time']),
      maxVideoRewardNum: _JsonCast.toInt(json['maxVideoRewardNum']),
      downloadTimes: _JsonCast.toInt(json['download_times']),
      isShowVideoAdReward: _JsonCast.toBool(json['isShowVideoAdReward']),
      isShowUrlRewardOne: _JsonCast.toBool(json['isShowUrlRewardOne']),
      isShowUrlRewardTwo: _JsonCast.toBool(json['isShowUrlRewardTwo']),
      urlRewardOneTitle: json['urlRewardOneTitle'],
      urlRewardOneContent: json['urlRewardOneContent'],
      urlRewardOneUrl: json['urlRewardOneUrl'],
      urlRewardTwoTitle: json['urlRewardTwoTitle'],
      urlRewardTwoContent: json['urlRewardTwoContent'],
      urlRewardTwoUrl: json['urlRewardTwoUrl'],
      helpConfig: json['help_config'] is Map
          ? HelpConfig.fromJson(Map<String, dynamic>.from(json['help_config']))
          : null,
      qqGroup: json['qq_group'],
      webUrl: json['ttasmr_web'],
    );
  }

  static AppConfig empty() => AppConfig(skipAdTime: 5, downloadTimes: 0);
}

class HelpConfig {
  String? helpImgUrl;
  bool? showHelpNative;
  bool? showHelpWeb;
  String? helpUrl;

  HelpConfig({this.helpImgUrl, this.showHelpNative, this.showHelpWeb, this.helpUrl});

  factory HelpConfig.fromJson(Map<String, dynamic> json) => HelpConfig(
        helpImgUrl: json['help_img_url'],
        showHelpNative: _JsonCast.toBool(json['show_help_native']),
        showHelpWeb: _JsonCast.toBool(json['show_help_web']),
        helpUrl: json['source_url'],
      );
}

/// 轻量类型转换（本文件内使用的私有辅助，避免与 utils/util.dart 的 Util 重名）。
class _JsonCast {
  static int? toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is double) return v.toInt();
    return int.tryParse(v.toString());
  }

  static bool? toBool(dynamic v) {
    if (v == null) return null;
    if (v is bool) return v;
    if (v is num) return v != 0;
    final s = v.toString().toLowerCase();
    if (s == 'true' || s == '1') return true;
    if (s == 'false' || s == '0') return false;
    return null;
  }
}
