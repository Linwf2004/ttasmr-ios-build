import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:notification_audio_player/notification_audio_player.dart';
import '../model/playing_track.dart';

/// 播放状态机。
///
/// 音频源：B 站 CDN（dash.audio，fMP4 分片）。
/// 播放内核：本地插件 notification_audio_player
///   → iOS 侧先用 URLSession（带 Referer）下载到沙盒，再 AVAudioPlayer 播放。
class PlayerProvider extends ChangeNotifier {
  PlayingTrack? current;
  bool isPlaying = false;
  bool isLoading = false;
  String? errorMessage;
  Duration position = Duration.zero;
  Duration duration = Duration.zero;
  int speed = 100;
  int cycleMode = 0; // 0 顺序 1 单曲 2 随机

  List<PlayingTrack> playlist = [];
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

  /// 直接播放已解析好的音频 URL（B 站 CDN 直链）。
  /// 插件内部会带上 Referer 下载到沙盒再播放。
  Future<void> playUrl({
    required String url,
    required String title,
    String author = '',
    String cover = '',
    int durationMillis = 0,
  }) async {
    current = PlayingTrack(
      url: url,
      title: title,
      author: author,
      cover: cover,
      durationMillis: durationMillis,
    );
    duration = Duration(milliseconds: durationMillis);
    position = Duration.zero;
    isPlaying = true;
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    await _playCurrent();
  }

  /// 播放一条音频。video.audioUrl 必须是已解析好的 B 站 CDN 直链。


  Future<void> _playCurrent() async {
    final t = current;
    if (t == null) return;
    if (t.url.isEmpty) {
      isLoading = false;
      errorMessage = '音频地址为空，请重新选择';
      notifyListeners();
      return;
    }
    await NotificationAudioPlayer.play(
      t.url,
      title: t.title,
      author: t.author,
      cover: t.cover,
      headers: const {'Referer': 'https://www.bilibili.com'},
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
    _switchTo(playlist[index]);
  }

  void previous() {
    if (playlist.isEmpty) return;
    index = (index - 1 + playlist.length) % playlist.length;
    _switchTo(playlist[index]);
  }

  void _switchTo(PlayingTrack t) {
    current = t;
    duration = t.duration;
    position = Duration.zero;
    isPlaying = true;
    isLoading = true;
    notifyListeners();
    _playCurrent();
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
