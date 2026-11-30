import 'package:flutter/foundation.dart';
import '../model/settings_data.dart';

/// 对应 package:ttasmr/providers/setting.dart。
class SettingProvider extends ChangeNotifier {
  SettingsData data = SettingsData();

  Future<void> load() async {
    // 源 APK 用 shared_preferences 存这些开关（键名取自 libapp.so：
    // allow_cellular / follow_system_theme / background 相关）。
    notifyListeners();
  }

  void setFollowSystemTheme(bool v) {
    data.followSystemTheme = v;
    notifyListeners();
  }

  void setAllowCellular(bool v) {
    data.allowCellular = v;
    notifyListeners();
  }

  void setAutoPlay(bool v) {
    data.autoPlay = v;
    notifyListeners();
  }

  void setPlaySpeed(int speed) {
    data.playSpeed = speed;
    notifyListeners();
  }

  void setBackgroundStable(bool v) {
    data.backgroundStable = v;
    notifyListeners();
  }

  void setTimerCloseMinutes(int minutes) {
    data.timerCloseMinutes = minutes;
    notifyListeners();
  }
}
