import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:notification_audio_player/notification_audio_player.dart';
import '../model/video.dart';

/// 播放状态机。
///
/// 音频源：B 站 CDN（dash.audio，fMP4 分片）。
/// 播放内核：本地插件 notification_audio_player
///   → iOS 侧先用 URLSession（带 Referer）下载到沙盒，再 AVAudioPlayer 播放。
class PlayerProvider extends ChangeNotifier {
  Video? current;
  bool isPlaying = false;
  bool isLoading = false;
  String? errorMessage;
  Duration position = Duration.zero;
  Duration duration = Duration.zero;
  int speed = 100;
  int cycleMode = 0; // 0 顺序 1 单曲 2 随机

  List<Video> playlist = [];
  int index = 0;

  StreamSubscription<dynamic>? _sub;

  PlayerProvider() {
    _sub = NotificationAudioPlayer.events.listen(_onEvent);
  }

  void _onEvent(dynamic e) {
    if (e is! Map) return;
    final event = e['event'];
    switch (event) {
      case 'progress':
        position = Duration(milliseconds: _int(e['position']));
        final d = _int(e['duration']);
        if (d > 0) duration = Duration(milliseconds: d);
        isPlaying = e['isPlaying'] == true;
        isLoading = false;
        notifyListeners();
        break;
      case 'loading':
        isLoading = true;
        errorMessage = null;
        notifyListeners();
        break;
      case 'error':
        isLoading = false;
        isPlaying = false;
        errorMessage = e['message']?.toString();
        notifyListeners();
        break;
      case 'complete':
        _onComplete();
        break;
      case 'timer_close':
        isPlaying = false;
        notifyListeners();
        break;
    }
  }

  int _int(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse('$v') ?? 0;
  }

  void _onComplete() {
    if (cycleMode == 1) {
      _playCurrent();
    } else {
      next();
    }
  }

  /// 播放一条音频。video.audioUrl 必须是已解析好的 B 站 CDN 直链。
  Future<void> play(Video v, {List<Video>? queue}) async {
    current = v;
    duration = v.duration;
    position = Duration.zero;
    isPlaying = true;
    isLoading = true;
    errorMessage = null;
    if (queue != null && queue.isNotEmpty) {
      playlist = queue;
      index = queue.indexWhere((e) => e.audioId == v.audioId);
      if (index < 0) index = 0;
    }
    notifyListeners();
    await _playCurrent();
  }

  Future<void> _playCurrent() async {
    final v = current;
    if (v == null) return;
    final url = v.bestAudioUrl;
    if (url.isEmpty) {
      isLoading = false;
      errorMessage = '音频地址为空，请重新选择';
      notifyListeners();
      return;
    }
    await NotificationAudioPlayer.play(
      url,
      title: v.title,
      author: v.authorName,
      cover: v.cover,
      headers: const {
        'Referer': 'https://www.bilibili.com',
      },
    );
    if (speed != 100) {
      await NotificationAudioPlayer.setSpeed(speed / 100.0);
    }
  }

  Future<void> toggle() async {
    if (isPlaying) {
      await NotificationAudioPlayer.pause();
      isPlaying = false;
    } else {
      await NotificationAudioPlayer.resume();
      isPlaying = true;
    }
    notifyListeners();
  }

  Future<void> pause() async {
    await NotificationAudioPlayer.pause();
    isPlaying = false;
    notifyListeners();
  }

  Future<void> seek(Duration p) async {
    position = p;
    notifyListeners();
    await NotificationAudioPlayer.seek(p.inMilliseconds);
  }

  Future<void> setSpeed(int s) async {
    speed = s;
    notifyListeners();
    await NotificationAudioPlayer.setSpeed(s / 100.0);
  }

  void setCycleMode(int m) {
    cycleMode = m;
    notifyListeners();
  }

  void next() {
    if (playlist.isEmpty) return;
    index = (index + 1) % playlist.length;
    play(playlist[index], queue: playlist);
  }

  void previous() {
    if (playlist.isEmpty) return;
    index = (index - 1 + playlist.length) % playlist.length;
    play(playlist[index], queue: playlist);
  }

  Future<void> setTimerClose(int minutes) async {
    await NotificationAudioPlayer.setTimerClose(minutes * 60);
  }

  @override
  void dispose() {
    _sub?.cancel();
    NotificationAudioPlayer.dispose();
    super.dispose();
  }
}
