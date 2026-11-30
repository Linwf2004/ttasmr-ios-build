/// 对应 package:ttasmr/model/user_info.dart。
class UserInfo {
  int? userId;
  String? userName;
  String? userAvatar;
  int? sex;
  String? email;
  String? token;
  int? vipLevel;
  int? noAdDays;

  UserInfo({
    this.userId,
    this.userName,
    this.userAvatar,
    this.sex,
    this.email,
    this.token,
    this.vipLevel,
    this.noAdDays,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    int? i(String k) => json[k] is num ? (json[k] as num).toInt() : int.tryParse('${json[k]}');
    return UserInfo(
      userId: i('user_id'),
      userName: json['user_name']?.toString(),
      userAvatar: json['user_avatar']?.toString(),
      sex: i('sex'),
      email: json['email']?.toString(),
      token: json['token']?.toString(),
      vipLevel: i('vip_level'),
      noAdDays: i('no_ad_days'),
    );
  }

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'user_name': userName,
        'user_avatar': userAvatar,
        'sex': sex,
        'email': email,
        'token': token,
      };
}
