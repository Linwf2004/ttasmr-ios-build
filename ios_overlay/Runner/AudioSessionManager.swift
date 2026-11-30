import AVFoundation
import MediaPlayer
import UIKit

/// 对应安卓端的 com.chen.notification_audio_player.AudioService
/// + androidx.media.session.MediaButtonReceiver（前台服务 + 媒体通知栏）。
///
/// iOS 等价能力：
///   AVAudioSession  -> 前台服务 + WAKE_LOCK（后台持续播放）
///   MPNowPlayingInfoCenter / MPRemoteCommandCenter -> 媒体通知栏与耳机线控
final class AudioSessionManager {
  static let shared = AudioSessionManager()

  private init() {}

  func configure() {
    let session = AVAudioSession.sharedInstance()
    do {
      try session.setCategory(.playback, mode: .default, options: [.allowAirPlay, .allowBluetooth])
      try session.setActive(true)
    } catch {
      NSLog("[AudioSession] configure failed: \(error)")
    }
    setupRemoteCommands()
  }

  func setActive(_ active: Bool) {
    do {
      try AVAudioSession.sharedInstance().setActive(active)
    } catch {
      NSLog("[AudioSession] setActive(\(active)) failed: \(error)")
    }
  }

  private func setupRemoteCommands() {
    let center = MPRemoteCommandCenter.shared()
    center.playCommand.isEnabled = true
    center.pauseCommand.isEnabled = true
    center.nextTrackCommand.isEnabled = true
    center.previousTrackCommand.isEnabled = true
    center.togglePlayPauseCommand.isEnabled = true

    // 事件通过 ttasmr_platform_event_channel 回传 Dart 层
    center.playCommand.addTarget { _ in
      NotificationCenter.default.post(name: .ttasmrRemoteCommand, object: nil, userInfo: ["action": "play"])
      return .success
    }
    center.pauseCommand.addTarget { _ in
      NotificationCenter.default.post(name: .ttasmrRemoteCommand, object: nil, userInfo: ["action": "pause"])
      return .success
    }
    center.nextTrackCommand.addTarget { _ in
      NotificationCenter.default.post(name: .ttasmrRemoteCommand, object: nil, userInfo: ["action": "next"])
      return .success
    }
    center.previousTrackCommand.addTarget { _ in
      NotificationCenter.default.post(name: .ttasmrRemoteCommand, object: nil, userInfo: ["action": "previous"])
      return .success
    }
    center.togglePlayPauseCommand.addTarget { _ in
      NotificationCenter.default.post(name: .ttasmrRemoteCommand, object: nil, userInfo: ["action": "toggle"])
      return .success
    }
  }
}

/// 对应安卓 TimerCloseReceiver（定时关闭）。
final class TimerCloseManager {
  static let shared = TimerCloseManager()
  private var timer: Timer?
  private var remaining: Int = 0
  private var onFire: (() -> Void)?
  private init() {}

  func schedule(seconds: Int, onFire: @escaping () -> Void) {
    cancel()
    guard seconds > 0 else { return }
    remaining = seconds
    self.onFire = onFire
    timer = Timer.scheduledTimer(withTimeInterval: TimeInterval(seconds), repeats: false) { [weak self] _ in
      self?.onFire?()
      self?.cancel()
    }
  }

  func cancel() {
    timer?.invalidate()
    timer = nil
    remaining = 0
  }
}

/// 对应安卓 NotificationAudioPlayer 的媒体元数据展示。
final class NotificationAudioPlayer {
  static let shared = NotificationAudioPlayer()
  private init() {}

  func show(with args: [String: Any]) -> Bool {
    var info: [String: Any] = [:]
    info[MPMediaItemPropertyTitle] = args["audio_title"] ?? args["title"] ?? "天天静听"
    info[MPMediaItemPropertyArtist] = args["audio_artist"] ?? args["author"] ?? ""
    info[MPNowPlayingInfoPropertyPlaybackRate] = 1.0
    if let duration = args["duration_millis"] as? Int {
      info[MPMediaItemPropertyPlaybackDuration] = Double(duration) / 1000.0
    }
    MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    return true
  }

  func hide() {
    MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
  }
}

extension Notification.Name {
  static let ttasmrRemoteCommand = Notification.Name("ttasmr_remote_command")
}
