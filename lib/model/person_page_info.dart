/// 对应 package:ttasmr/model/person_page_info.dart。
class PersonPageInfo {
  int? userId;
  String? userName;
  String? userAvatar;
  int? sex;
  int? collectCount;
  int? downloadCount;
  int? historyCount;
  int? noAdDays;

  PersonPageInfo({
    this.userId,
    this.userName,
    this.userAvatar,
    this.sex,
    this.collectCount,
    this.downloadCount,
    this.historyCount,
    this.noAdDays,
  });

  factory PersonPageInfo.fromJson(Map<String, dynamic> json) {
    int? i(String k) =>
        json[k] is num ? (json[k] as num).toInt() : int.tryParse('${json[k]}');
    return PersonPageInfo(
      userId: i('user_id'),
      userName: json['user_name']?.toString(),
      userAvatar: json['user_avatar']?.toString(),
      sex: i('sex'),
      collectCount: i('collect_count'),
      downloadCount: i('download_count'),
      historyCount: i('history_count'),
      noAdDays: i('no_ad_days'),
    );
  }
}
