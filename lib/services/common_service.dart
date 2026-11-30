import 'package:shared_preferences/shared_preferences.dart';
import '../common/global.dart';

/// 对应 package:ttasmr/services/common_service.dart。
/// 负责 shared_preferences 读写，键名沿用 libapp.so 中的字符串
/// （allow_cellular / follow_system_theme / background / user_id / token 等）。
class CommonService {
  static const kUserId = 'user_id';
  static const kToken = 'token';
  static const kUserName = 'user_name';
  static const kUserAvatar = 'user_avatar';
  static const kAllowCellular = 'allow_cellular';
  static const kFollowTheme = 'follow_system_theme';
  static const kBackground = 'background';
  static const kTaskGuide = 'task_guide';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get _p => _prefs!;

  static int get userId => _p.getInt(kUserId) ?? 0;
  static String get token => _p.getString(kToken) ?? '';
  static String get userName => _p.getString(kUserName) ?? '';
  static String get userAvatar => _p.getString(kUserAvatar) ?? '';

  static Future<void> saveUser(int id, String token, String name, String avatar) async {
    await _p.setInt(kUserId, id);
    await _p.setString(kToken, token);
    await _p.setString(kUserName, name);
    await _p.setString(kUserAvatar, avatar);
  }

  static Future<void> clearUser() async {
    await _p.remove(kUserId);
    await _p.remove(kToken);
    await _p.remove(kUserName);
    await _p.remove(kUserAvatar);
  }

  static bool get allowCellular => _p.getBool(kAllowCellular) ?? true;
  static Future<void> setAllowCellular(bool v) => _p.setBool(kAllowCellular, v);

  static bool get followTheme => _p.getBool(kFollowTheme) ?? true;
  static Future<void> setFollowTheme(bool v) => _p.setBool(kFollowTheme, v);

  static bool get backgroundStable => _p.getBool(kBackground) ?? true;

  static Future<void> setBackgroundStable(bool v) async {
    await _p.setBool(kBackground, v);
    await Global.setBackgroundPlay(v);
  }

  static bool get taskGuide => _p.getBool(kTaskGuide) ?? false;
  static Future<void> setTaskGuide(bool v) => _p.setBool(kTaskGuide, v);
}
