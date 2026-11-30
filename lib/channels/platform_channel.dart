import 'package:flutter/services.dart';

/// 对应 package:ttasmr/channels/platform_channel.dart。
/// 通道名与安卓 MainApplication 注册的一致（取自 libapp.so）：
///   ttasmr_platform_channel
///   ttasmr_platform_event_channel
class PlatformChannel {
  static const MethodChannel _method = MethodChannel('ttasmr_platform_channel');
  static const EventChannel _event = EventChannel('ttasmr_platform_event_channel');

  static Future<Map<String, dynamic>?> getAppInfo() async {
    try {
      return await _method.invokeMapMethod<String, dynamic>('getAppInfo');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  static Future<String?> getDownloadDir() async {
    try {
      return await _method.invokeMethod<String>('getDownloadDir');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  static Future<void> enableBackgroundPlay(bool enable) async {
    try {
      await _method.invokeMethod('enableBackgroundPlay', {'enable': enable});
    } on PlatformException {
      // ignore
    } on MissingPluginException {
      // ignore
    }
  }

  static Future<void> setTimerClose(int seconds) async {
    try {
      await _method.invokeMethod('setTimerClose', {'seconds': seconds});
    } on PlatformException {
      // ignore
    } on MissingPluginException {
      // ignore
    }
  }

  static Future<void> showNotification(Map<String, dynamic> args) async {
    try {
      await _method.invokeMethod('showNotification', args);
    } on PlatformException {
      // ignore
    } on MissingPluginException {
      // ignore
    }
  }

  static Stream<dynamic> get events => _event.receiveBroadcastStream();
}
