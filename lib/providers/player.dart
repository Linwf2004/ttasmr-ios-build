import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:notification_audio_player/notification_audio_player.dart';
import '../model/playing_track.dart';

/// 播放状态机（流式播放版）。
///
/// 音频源：B 站 CDN（dash.audio，fMP4/AAC 流）。
/// 播放内核：just_audio（iOS = AVPlayer）流式播放，支持自定义 headers（Referer），
///   点开即播，不再需要等整段下载完成。
/// 媒体通知栏：本地插件 notification_audio_player 提供 MPNowPlayingInfoCenter。
class PlayerProvider extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();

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

  StreamSubscription<dynamic>? _eventSub;
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration?>? _durSub;

  PlayerProvider() {
    _eventSub = NotificationAudioPlayer.events.listen(_onPluginEvent);
    _stateSub = _player.playerStateStream.listen(_onPlayerState);
    _posSub = _player.positionStream.listen((p) {
      position = p;
      notifyListeners();
    });
    _durSub = _player.durationStream.listen((d) {
      if (d != null) duration = d;
      notifyListeners();
    });
  }

  void _onPluginEvent(dynamic e) {
    if (e is! Map) return;
    if (e['event'] == 'timer_close') {
      pause();
    }
  }

  void _onPlayerState(PlayerState st) {
    isPlaying = st.playing;
    if (st.processingState == ProcessingState.loading ||
        st.processingState == ProcessingState.buffering) {
      isLoading = true;
    } else {
      isLoading = false;
    }
    if (st.processingState == ProcessingState.completed) {
      _onComplete();
    }
    notifyListeners();
  }

  void _onComplete() {
    if (cycleMode == 1) {
      _player.seek(Duration.zero);
      _player.play();
    } else {
      next();
    }
  }

  /// 直接播放已解析好的音频 URL（B 站 CDN 直链）。
  /// just_audio 流式播放，带 Referer，点开即播。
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
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _player.setAudioSource(
        AudioSource.uri(
          Uri.parse(url),
          headers: const {'Referer': 'https://www.bilibili.com'},
        ),
      );
      await _player.setSpeed(speed / 100.0);
      await _player.play();
      // 媒体通知栏
      NotificationAudioPlayer.showNotification({
        'title': title,
        'author': author,
        'cover': cover,
        'duration_millis': durationMillis,
      });
    } catch (e) {
      errorMessage = '播放失败: $e';
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggle() async {
    if (isPlaying) {
      await _player.pause();
    } else {
      await _player.play();
    }
    notifyListeners();
  }

  Future<void> pause() async {
    await _player.pause();
    notifyListeners();
  }

  Future<void> seek(Duration p) async {
    position = p;
    notifyListeners();
    await _player.seek(p);
  }

  Future<void> setSpeed(int s) async {
    speed = s;
    notifyListeners();
    await _player.setSpeed(s / 100.0);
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
    playUrl(
      url: t.url,
      title: t.title,
      author: t.author,
      cover: t.cover,
      durationMillis: t.durationMillis,
    );
  }

  Future<void> setTimerClose(int minutes) async {
    await NotificationAudioPlayer.setTimerClose(minutes * 60);
  }

  @override
  void dispose() {
    _eventSub?.cancel();
    _stateSub?.cancel();
    _posSub?.cancel();
    _durSub?.cancel();
    _player.dispose();
    super.dispose();
  }
}
