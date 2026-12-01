import Flutter
import UIKit
import AVFoundation
import MediaPlayer

/// iOS 实现：对应安卓 com.chen.notification_audio_player.NotificationAudioPlayerPlugin。
///
/// 关键：B 站音频流必须带 `Referer: https://www.bilibili.com`，
/// 否则 CDN 返回 403。AVAudioPlayer 无法直接设请求头，所以流程改为：
///   1) Dart 侧传入 url + headers
///   2) 这里用 URLSession 带 headers 下载到沙盒临时目录
///   3) 下载完成后用 AVAudioPlayer 播放本地文件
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
  private var downloadTask: URLSessionDownloadTask?

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "init":
      configureSession()
      result(true)

    case "play":
      guard let urlStr = args["audio_url"] as? String, !urlStr.isEmpty else {
        result(FlutterError(code: "bad_url", message: "audio_url is required", details: nil))
        return
      }
      let headers = args["headers"] as? [String: String] ?? [:]
      let title = args["title"] as? String ?? "天天静听"
      let author = args["author"] as? String ?? ""
      downloadAndPlay(urlStr: urlStr, headers: headers, title: title, author: author, result: result)

    case "pause":
      player?.pause()
      result(true)

    case "resume":
      player?.play()
      result(true)

    case "stop":
      downloadTask?.cancel()
      player?.pause()
      player?.currentTime = 0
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

    case "showNotification":
      // 实际播放由 just_audio 负责，这里只更新锁屏/通知栏元数据
      let title = args["title"] as? String ?? "天天静听"
      let author = args["author"] as? String ?? ""
      let durMs = args["duration_millis"] as? Int ?? 0
      var info: [String: Any] = [
        MPMediaItemPropertyTitle: title,
        MPMediaItemPropertyArtist: author.isEmpty ? "Bilibili" : author,
        MPNowPlayingInfoPropertyPlaybackRate: 1.0,
        MPNowPlayingInfoPropertyElapsedPlaybackTime: 0,
      ]
      if durMs > 0 {
        info[MPMediaItemPropertyPlaybackDuration] = Double(durMs) / 1000.0
      }
      if let cover = args["cover"] as? String, let url = URL(string: cover) {
        URLSession.shared.dataTask(with: url) { data, _, _ in
          guard let data = data, let img = UIImage(data: data) else { return }
          DispatchQueue.main.async {
            var i = MPNowPlayingInfoCenter.default().nowPlayingInfo ?? [:]
            i[MPMediaItemPropertyArtwork] = MPMediaItemArtwork(boundsSize: img.size) { _ in img }
            MPNowPlayingInfoCenter.default().nowPlayingInfo = i
          }
        }.resume()
      }
      MPNowPlayingInfoCenter.default().nowPlayingInfo = info
      result(true)

    case "setTimerClose":
      let seconds = args["seconds"] as? Int ?? 0
      closeTimer?.invalidate()
      guard seconds > 0 else { result(0); return }
      closeTimer = Timer.scheduledTimer(withTimeInterval: TimeInterval(seconds), repeats: false) { [weak self] _ in
        // 通知 Dart 层（just_audio）暂停
        self?.eventSink?(["event": "timer_close"])
      }
      result(seconds)

    case "dispose":
      downloadTask?.cancel()
      player?.stop()
      player = nil
      stopProgressTimer()
      closeTimer?.invalidate()
      result(true)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - 下载后播放（解决 Referer 问题）

  private func downloadAndPlay(urlStr: String, headers: [String: String],
                               title: String, author: String,
                               result: @escaping FlutterResult) {
    guard let url = URL(string: urlStr) else {
      result(FlutterError(code: "bad_url", message: "invalid url", details: nil))
      return
    }

    downloadTask?.cancel()

    var req = URLRequest(url: url)
    // B 站 CDN 必需
    req.setValue("https://www.bilibili.com", forHTTPHeaderField: "Referer")
    req.setValue(
      "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1",
      forHTTPHeaderField: "User-Agent"
    )
    for (k, v) in headers {
      req.setValue(v, forHTTPHeaderField: k)
    }

    eventSink?(["event": "loading", "message": "缓冲中…"])

    let session = URLSession(configuration: .default)
    downloadTask = session.downloadTask(with: req) { [weak self] tmpURL, response, error in
      guard let self = self else { return }

      if let error = error {
        DispatchQueue.main.async {
          self.eventSink?(["event": "error", "message": error.localizedDescription])
          result(FlutterError(code: "download_failed",
                              message: error.localizedDescription, details: nil))
        }
        return
      }

      if let http = response as? HTTPURLResponse, http.statusCode != 200 {
        DispatchQueue.main.async {
          self.eventSink?(["event": "error",
                           "message": "HTTP \(http.statusCode)"])
          result(FlutterError(code: "http_error",
                              message: "HTTP \(http.statusCode)", details: nil))
        }
        return
      }

      guard let tmpURL = tmpURL else {
        DispatchQueue.main.async {
          result(FlutterError(code: "no_file", message: "no downloaded file", details: nil))
        }
        return
      }

      // 移到沙盒，B 站音频是 fMP4 分片，AVAudioPlayer 可直接播 m4a/mp4
      let dir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
      let dst = dir.appendingPathComponent("bili_audio_cache.m4a")
      try? FileManager.default.removeItem(at: dst)
      do {
        try FileManager.default.moveItem(at: tmpURL, to: dst)
      } catch {
        DispatchQueue.main.async {
          result(FlutterError(code: "move_failed",
                              message: error.localizedDescription, details: nil))
        }
        return
      }

      DispatchQueue.main.async {
        do {
          try AVAudioSession.sharedInstance().setActive(true)
          self.player = try AVAudioPlayer(contentsOf: dst)
          self.player?.delegate = self
          self.player?.prepareToPlay()
          self.player?.play()
          self.updateNowPlaying(title: title, author: author,
                                duration: self.player?.duration ?? 0)
          self.startProgressTimer()
          result(true)
        } catch {
          self.eventSink?(["event": "error", "message": error.localizedDescription])
          result(FlutterError(code: "play_failed",
                              message: error.localizedDescription, details: nil))
        }
      }
    }
    downloadTask?.resume()
  }

  // MARK: - 会话 / 通知栏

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
    c.playCommand.addTarget { [weak self] _ in self?.player?.play(); return .success }
    c.pauseCommand.addTarget { [weak self] _ in self?.player?.pause(); return .success }
    c.togglePlayPauseCommand.addTarget { [weak self] _ in
      guard let p = self?.player else { return .commandFailed }
      if p.isPlaying { p.pause() } else { p.play() }
      return .success
    }
  }

  private func updateNowPlaying(title: String, author: String, duration: TimeInterval) {
    let info: [String: Any] = [
      MPMediaItemPropertyTitle: title,
      MPMediaItemPropertyArtist: author.isEmpty ? "Bilibili" : author,
      MPMediaItemPropertyPlaybackDuration: duration,
      MPNowPlayingInfoPropertyPlaybackRate: 1.0,
      MPNowPlayingInfoPropertyElapsedPlaybackTime: player?.currentTime ?? 0,
    ]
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
