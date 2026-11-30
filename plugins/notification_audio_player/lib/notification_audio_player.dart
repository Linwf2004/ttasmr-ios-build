import 'dart:async';
import 'package:flutter/services.dart';

/// 对应源 APK 里的私有 Android 插件 com.chen.notification_audio_player。
/// 通道名沿用 libapp.so 中出现的标识：notification_audio_player /
/// notification_audio_player_event。
class NotificationAudioPlayer {
  static const MethodChannel _channel =
      MethodChannel('notification_audio_player');
  static const EventChannel _event =
      EventChannel('notification_audio_player_event');

  static Stream<dynamic> get events => _event.receiveBroadcastStream();

  static Future<void> init({
    bool showNotification = true,
    bool autoPlay = false,
  }) async {
    await _invoke('init', {
      'show_notification': showNotification,
      'auto_play': autoPlay,
    });
  }

  static Future<void> play(String url, {String? title, String? author, String? cover}) async {
    await _invoke('play', {
      'audio_url': url,
      'title': title,
      'author': author,
      'cover': cover,
    });
  }

  static Future<void> pause() => _invoke('pause', {});

  static Future<void> resume() => _invoke('resume', {});

  static Future<void> stop() => _invoke('stop', {});

  static Future<void> seek(int milliseconds) =>
      _invoke('seek', {'duration_millis': milliseconds});

  static Future<void> setSpeed(double speed) =>
      _invoke('setSpeed', {'speed': speed});

  static Future<void> setTimerClose(int seconds) =>
      _invoke('setTimerClose', {'seconds': seconds});

  static Future<void> dispose() => _invoke('dispose', {});

  static Future<void> _invoke(String method, Map<String, dynamic> args) async {
    try {
      await _channel.invokeMethod(method, args);
    } on PlatformException {
      // 通道未实现时静默降级
    } on MissingPluginException {
      // 同上
    }
  }
}
