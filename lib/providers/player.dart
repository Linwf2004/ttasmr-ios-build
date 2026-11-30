import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:notification_audio_player/notification_audio_player.dart';
import '../model/video.dart';

/// 对应 package:ttasmr/providers/player.dart。
///
/// 播放内核：原 APK 走安卓侧 notification_audio_player（ExoPlayer/MediaPlayer +
/// 前台服务 + 媒体通知栏）。iOS 侧由本地插件同名实现
/// （AVAudioPlayer + MPNowPlayingInfoCenter + AVAudioSession.playback），
/// 因此这里调用方式与安卓完全一致。
class PlayerProvider extends ChangeNotifier {
  Video? current;
  bool isPlaying = false;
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
    if (event == 'progress') {
      position = Duration(milliseconds: _int(e['position']));
      final d = _int(e['duration']);
      if (d > 0) duration = Duration(milliseconds: d);
      isPlaying = e['isPlaying'] == true;
      notifyListeners();
    } else if (event == 'complete') {
      _onComplete();
    } else if (event == 'timer_close') {
      isPlaying = false;
      notifyListeners();
    }
  }

  int _int(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse('$v') ?? 0;
  }

  void _onComplete() {
    if (cycleMode == 1) {
      // 单曲循环
      _playCurrent();
    } else {
      next();
    }
  }

  Future<void> play(Video v, {List<Video>? queue}) async {
    current = v;
    duration = v.duration;
    position = Duration.zero;
    isPlaying = true;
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
    if (url.isEmpty) return;
    await NotificationAudioPlayer.play(
      url,
      title: v.title,
      author: v.authorName,
      cover: v.cover,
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

  /// 定时关闭（对应安卓 TimerCloseReceiver）。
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
