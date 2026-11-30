import UIKit
import Flutter

@main
@objc class AppDelegate: FlutterAppDelegate {
  private var channel: FlutterMethodChannel?
  private var eventChannel: FlutterEventChannel?
  private var eventSink: FlutterEventSink?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    // 注意：flutter create 生成的 Main.storyboard 里 rootViewController 就是
    // FlutterViewController，但首次启动时 window 可能尚未挂载，这里做安全解包，
    // 拿不到就不注册自定义通道（避免 as! 崩溃导致启动闪退）。
    guard let controller = window?.rootViewController as? FlutterViewController
      ?? (UIApplication.shared.delegate as? FlutterAppDelegate)?
           .window?.rootViewController as? FlutterViewController
    else {
      NSLog("[ttasmr] FlutterViewController unavailable, skip custom channels")
      return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    // 与安卓 MainApplication 注册的通道名完全一致（取自 libapp.so）
    let ch = FlutterMethodChannel(
      name: "ttasmr_platform_channel",
      binaryMessenger: controller.binaryMessenger
    )
    channel = ch
    ch.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result)
    }

    let ev = FlutterEventChannel(
      name: "ttasmr_platform_event_channel",
      binaryMessenger: controller.binaryMessenger
    )
    eventChannel = ev
    ev.setStreamHandler(self)

    AudioSessionManager.shared.configure()

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// 安卓 ttasmr_platform_channel 的方法在 iOS 侧的等价实现。
  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    switch call.method {

    case "getAppInfo":
      let info = Bundle.main.infoDictionary ?? [:]
      result([
        "app_name": info["CFBundleDisplayName"] as? String ?? "天天静听",
        "package_name": info["CFBundleIdentifier"] as? String ?? "",
        "version": info["CFBundleShortVersionString"] as? String ?? "4.3.3",
        "build_number": info["CFBundleVersion"] as? String ?? "380",
        "platform": "ios",
      ])

    case "getDownloadDir":
      let dir = FileManager.default
        .urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("TTDownload", isDirectory: true)
      try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
      result(dir.path)

    case "enableBackgroundPlay":
      AudioSessionManager.shared.setActive(args["enable"] as? Bool ?? true)
      result(true)

    case "setTimerClose":
      let seconds = args["seconds"] as? Int ?? 0
      TimerCloseManager.shared.schedule(seconds: seconds) { [weak self] in
        self?.eventSink?(["event": "timer_close"])
      }
      result(seconds)

    case "cancelTimerClose":
      TimerCloseManager.shared.cancel()
      result(true)

    case "showNotification", "show_notification":
      result(NotificationAudioPlayer.shared.show(with: args))

    case "hideNotification":
      NotificationAudioPlayer.shared.hide()
      result(true)

    case "open_file_from_notification":
      result(true)

    case "openVideoPreviewActivity", "show_help_native", "show_help_web":
      // 安卓专有页面，iOS 侧由 Dart 层直接 push Flutter 路由
      result(true)

    default:
      result(FlutterMethodNotImplemented)
    }
  }
}

extension AppDelegate: FlutterStreamHandler {
  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    eventSink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    eventSink = nil
    return nil
  }
}
