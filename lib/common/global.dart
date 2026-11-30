import 'dart:io';
import 'package:flutter/services.dart';

/// 全局运行时上下文。对应源 APK 中的 package:ttasmr/common/global.dart。
class Global {
  static late final String appVersion;
  static late final String buildNumber;
  static late final String packageName;

  /// 平台方法通道，名称取自 libapp.so：ttasmr_platform_channel
  static const MethodChannel platform =
      MethodChannel('ttasmr_platform_channel');

  /// 事件通道：ttasmr_platform_event_channel
  static const EventChannel platformEvent =
      EventChannel('ttasmr_platform_event_channel');

  /// 本地数据库名（源 APK 为 ttasmr.db）。
  static const String dbName = 'ttasmr.db';

  /// 首页底部 tab 缓存（对应 MainActivity 的 launchMode=singleTask + configChanges）。
  static bool isForeground = true;

  static Future<void> init() async {
    try {
      final info = await platform.invokeMapMethod<String, dynamic>('getAppInfo');
      appVersion = info?['version']?.toString() ?? '4.3.3';
      buildNumber = info?['buildNumber']?.toString() ?? '380';
      packageName = info?['packageName']?.toString() ?? 'com.chen.ttasmr';
    } on PlatformException {
      appVersion = '4.3.3';
      buildNumber = '380';
      packageName = Platform.isIOS ? 'com.chen.ttasmr' : 'com.chen.ttasmr';
    } on MissingPluginException {
      appVersion = '4.3.3';
      buildNumber = '380';
      packageName = 'com.chen.ttasmr';
    }
  }

  /// 下载目录：安卓为 /sdcard/Android/data/com.chen.ttasmr/files/TTDownload/，
  /// iOS 由原生侧返回沙盒 Documents/TTDownload。
  static Future<String> downloadDir() async {
    try {
      final dir = await platform.invokeMethod<String>('getDownloadDir');
      return dir ?? '';
    } on PlatformException {
      return '';
    } on MissingPluginException {
      return '';
    }
  }

  /// 后台稳定播放开关（安卓：前台服务；iOS：AVAudioSession）。
  static Future<void> setBackgroundPlay(bool enable) async {
    try {
      await platform.invokeMethod('enableBackgroundPlay', {'enable': enable});
    } on PlatformException {
      // 通道不可用时静默降级
    } on MissingPluginException {
      // 同上
    }
  }

  /// 定时关闭（安卓 TimerCloseReceiver）。
  static Future<void> setTimerClose(int seconds) async {
    try {
      await platform.invokeMethod('setTimerClose', {'seconds': seconds});
    } on PlatformException {
      // 忽略
    } on MissingPluginException {
      // 忽略
    }
  }
}
