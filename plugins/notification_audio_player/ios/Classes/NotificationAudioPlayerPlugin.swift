import Flutter
import UIKit
import AVFoundation
import MediaPlayer

/// iOS 实现：对应安卓 com.chen.notification_audio_player.NotificationAudioPlayerPlugin。
/// 用 AVAudioPlayer 播放 + MPNowPlayingInfoCenter 媒体通知栏 + MPRemoteCommandCenter
/// 耳机线控，配合 AVAudioSession(.playback) 实现后台续播。
public class NotificationAudioPlayerPlugin: NSObject, FlutterPlugin, AVAudioPlayerDelegate {

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "notification_audio_player",
      binaryMessenger: registrar.messenger()
    )
    let instance = NotificationAudioPlayerPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)

    let eventChannel = FlutterEventChannel(
      name: "notification_audio_player_event",
      binaryMessenger: registrar.messenger()
    )
    eventChannel.setStreamHandler(instance)
  }

  private var player: AVAudioPlayer?
  private var progressTimer: Timer?
  private var closeTimer: Timer?
  private var eventSink: FlutterEventSink?

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "init":
      configureSession()
      result(true)

    case "play":
      guard let urlStr = args["audio_url"] as? String, let url = URL(string: urlStr) else {
        result(FlutterError(code: "bad_url", message: "audio_url is required", details: nil))
        return
      }
      do {
        player = try AVAudioPlayer(contentsOf: url)
        player?.delegate = self
        player?.prepareToPlay()
        player?.play()
        updateNowPlaying(
          title: args["title"] as? String ?? "天天静听",
          author: args["author"] as? String ?? "",
          duration: player?.duration ?? 0
        )
        startProgressTimer()
        result(true)
      } catch {
        result(FlutterError(code: "play_failed", message: error.localizedDescription, details: nil))
      }

    case "pause":
      player?.pause()
      result(true)

    case "resume":
      player?.play()
      result(true)

    case "stop":
      player?.stop()
      stopProgressTimer()
      MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
      result(true)

    case "seek":
      let ms = args["duration_millis"] as? Int ?? 0
      player?.currentTime = Double(ms) / 1000.0
      result(true)

    case "setSpeed":
      let speed = args["speed"] as? Double ?? 1.0
      player?.enableRate = true
      player?.rate = Float(speed)
      result(true)

    case "setTimerClose":
      let seconds = args["seconds"] as? Int ?? 0
      closeTimer?.invalidate()
      guard seconds > 0 else { result(0); return }
      closeTimer = Timer.scheduledTimer(withTimeInterval: TimeInterval(seconds), repeats: false) { [weak self] _ in
        self?.player?.stop()
        self?.eventSink?(["event": "timer_close"])
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
      }
      result(seconds)

    case "dispose":
      player?.stop()
      player = nil
      stopProgressTimer()
      closeTimer?.invalidate()
      result(true)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func configureSession() {
    do {
      try AVAudioSession.sharedInstance().setCategory(
        .playback,
        mode: .default,
        options: [.allowAirPlay, .allowBluetooth]
      )
      try AVAudioSession.sharedInstance().setActive(true)
    } catch {
      NSLog("[notification_audio_player] session error: \(error)")
    }
    setupRemoteCommands()
  }

  private func setupRemoteCommands() {
    let c = MPRemoteCommandCenter.shared()
    c.playCommand.addTarget { [weak self] _ in
      self?.player?.play(); return .success
    }
    c.pauseCommand.addTarget { [weak self] _ in
      self?.player?.pause(); return .success
    }
    c.togglePlayPauseCommand.addTarget { [weak self] _ in
      guard let p = self?.player else { return .commandFailed }
      if p.isPlaying { p.pause() } else { p.play() }
      return .success
    }
  }

  private func updateNowPlaying(title: String, author: String, duration: TimeInterval) {
    var info: [String: Any] = [
      MPMediaItemPropertyTitle: title,
      MPMediaItemPropertyArtist: author,
      MPMediaItemPropertyPlaybackDuration: duration,
      MPNowPlayingInfoPropertyPlaybackRate: 1.0,
    ]
    info[MPNowPlayingInfoPropertyElapsedPlaybackTime] = player?.currentTime ?? 0
    MPNowPlayingInfoCenter.default().nowPlayingInfo = info
  }

  private func startProgressTimer() {
    stopProgressTimer()
    progressTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
      guard let self = self, let p = self.player else { return }
      var info = MPNowPlayingInfoCenter.default().nowPlayingInfo ?? [:]
      info[MPNowPlayingInfoPropertyElapsedPlaybackTime] = p.currentTime
      info[MPNowPlayingInfoPropertyPlaybackRate] = p.isPlaying ? 1.0 : 0.0
      MPNowPlayingInfoCenter.default().nowPlayingInfo = info
      self.eventSink?([
        "event": "progress",
        "position": Int(p.currentTime * 1000),
        "duration": Int(p.duration * 1000),
        "isPlaying": p.isPlaying,
      ])
    }
  }

  private func stopProgressTimer() {
    progressTimer?.invalidate()
    progressTimer = nil
  }

  public func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
    eventSink?(["event": "complete"])
    stopProgressTimer()
  }
}

extension NotificationAudioPlayerPlugin: FlutterStreamHandler {
  public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    eventSink = events
    return nil
  }

  public func onCancel(withArguments arguments: Any?) -> FlutterError? {
    eventSink = nil
    return nil
  }
}
