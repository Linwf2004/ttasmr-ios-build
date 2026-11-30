/// 对应 package:ttasmr/model/collect.dart + settings_data.dart + message.dart。
class Collect {
  int? collectId;
  int? audioId;
  String? title;
  String? cover;
  int? timeCreated;

  Collect({this.collectId, this.audioId, this.title, this.cover, this.timeCreated});

  factory Collect.fromJson(Map<String, dynamic> json) => Collect(
        collectId: json['collect_id'] is num ? (json['collect_id'] as num).toInt() : null,
        audioId: json['audio_id'] is num ? (json['audio_id'] as num).toInt() : null,
        title: json['title']?.toString(),
        cover: json['cover']?.toString(),
        timeCreated:
            json['time_created'] is num ? (json['time_created'] as num).toInt() : null,
      );
}

/// 对应 package:ttasmr/model/settings_data.dart。
class SettingsData {
  bool followSystemTheme;
  bool allowCellular;
  bool autoPlay;
  int playSpeed;
  bool backgroundStable;
  int timerCloseMinutes;

  SettingsData({
    this.followSystemTheme = true,
    this.allowCellular = true,
    this.autoPlay = true,
    this.playSpeed = 100,
    this.backgroundStable = true,
    this.timerCloseMinutes = 0,
  });
}

/// 对应 package:ttasmr/model/message.dart。
class Message {
  int? messageId;
  String? title;
  String? content;
  int? timeCreated;
  bool? isRead;

  Message({this.messageId, this.title, this.content, this.timeCreated, this.isRead});

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        messageId:
            json['message_id'] is num ? (json['message_id'] as num).toInt() : null,
        title: json['title']?.toString(),
        content: json['content']?.toString(),
        timeCreated:
            json['time_created'] is num ? (json['time_created'] as num).toInt() : null,
        isRead: json['is_read'] == 1 || json['is_read'] == true,
      );
}

/// 对应 package:ttasmr/model/ad_reward_res.dart + ad_callback.dart。
class AdRewardRes {
  bool? onReward;
  int? rewardTime;
  String? message;

  AdRewardRes({this.onReward, this.rewardTime, this.message});

  factory AdRewardRes.fromJson(Map<String, dynamic> json) => AdRewardRes(
        onReward: json['onReward'] == true || json['onReward'] == 1,
        rewardTime: json['rewardTime'] is num ? (json['rewardTime'] as num).toInt() : null,
        message: json['message']?.toString(),
      );
}

/// 对应 package:ttasmr/model/download_status.dart。
class DownloadStatus {
  int? taskId;
  String? fileName;
  String? savedDir;
  int? progress;
  String? status;

  DownloadStatus({this.taskId, this.fileName, this.savedDir, this.progress, this.status});
}

/// 对应 package:ttasmr/model/verify_check_code.dart。
class VerifyCheckCode {
  bool? ok;
  String? message;
  String? token;

  VerifyCheckCode({this.ok, this.message, this.token});

  factory VerifyCheckCode.fromJson(Map<String, dynamic> json) => VerifyCheckCode(
        ok: json['ok'] == true || json['code'] == 0,
        message: json['message']?.toString(),
        token: json['token']?.toString(),
      );
}
