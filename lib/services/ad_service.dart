/// 对应 package:ttasmr/services/ad_service.dart。
///
/// 安卓端广告栈：Pangle（穿山甲，lib/pangleflipped.so）+ Google Mobile Ads
/// （APPLICATION_ID ca-app-pub-3253629225201999~5523906762）。
/// Pangle 无 iOS SDK 对应实现；Google Mobile Ads 的 iOS 版需另接
/// google_mobile_ads 并配置 GADApplicationIdentifier。
///
/// 因此 iOS 重建版约定：广告位统一走 no-op 实现，直接按"已领取奖励"返回，
/// 保证免广告天数、任务引导等业务逻辑在 iOS 上不阻塞。
class AdService {
  static AdService? _instance;
  static AdService get instance => _instance ??= AdService._();
  AdService._();

  bool _inited = false;

  Future<void> init() async {
    _inited = true;
  }

  /// 激励视频：iOS 无 Pangle，直接回调成功。
  Future<bool> showRewardVideo({
    String? codeId,
    void Function(bool ok)? onResult,
  }) async {
    onResult?.call(true);
    return true;
  }

  /// 插屏 / 信息流 / 开屏：iOS 侧跳过。
  Future<void> showInterstitial() async {}

  Future<void> showSplashAd() async {}

  /// 下载页弹窗广告（对应 ad_dialog / skip_ad_time）。
  Future<void> showDialogAd() async {}

  bool get isReady => _inited;
}
