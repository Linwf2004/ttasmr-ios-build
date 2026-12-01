import 'dart:async';
import 'package:flutter/services.dart';

/// 对应源 APK 里的私有 Android 插件 com.chen.notification_audio_player。
/// 通道名沿用 libapp.so 中出现的标识：
///   notification_audio_player / notification_audio_player_event
///
/// iOS 侧实现要点：音频流需要 Referer 头，插件内部用 URLSession
/// 带 headers 下载到沙盒后再 AVAudioPlayer 播放。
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

  /// [headers] 会随下载请求一起发送（B 站 CDN 必需 Referer）。
  static Future<void> play(
    String url, {
    String? title,
    String? author,
    String? cover,
    Map<String, String>? headers,
  }) async {
    await _invoke('play', {
      'audio_url': url,
      'title': title,
      'author': author,
      'cover': cover,
      'headers': headers ?? const <String, String>{},
    });
  }

  /// 更新媒体通知栏（MPNowPlayingInfoCenter）。
  /// just_audio 负责实际播放，这里只同步锁屏/通知栏的标题、作者、封面、时长。
  static Future<void> showNotification(Map<String, dynamic> args) =>
      _invoke('showNotification', args);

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
