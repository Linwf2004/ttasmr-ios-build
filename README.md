# 天天静听 iOS 重建工程

从 `天天静听-arm-v4.3.3.apk` 逆向还原的 Flutter 工程，目标是产出可用自有证书安装的 **未签名 `.ipa`**。

> **云端编译**：本工程已配好 GitHub Actions，推到 GitHub 点一下就能拿到真 ipa。见下方「三、云构建」。

---

## 一、源 APK 事实

| 项 | 值 | 来源 |
|---|---|---|
| 应用名 | 天天静听 | `resources.arsc` → `string/app_name` |
| 包名 | `com.chen.ttasmr` | `AndroidManifest.xml` |
| versionName / versionCode | `4.3.3` / `380` | `AndroidManifest.xml` |
| minSdk / targetSdk / compileSdk | 21 / 29 / 34 | `AndroidManifest.xml` |
| ABI | 仅 `arm64-v8a` | `lib/` |
| Flutter 引擎 | **2.18.6 (stable)**，2022-12-13 | `libflutter.so` 版本 banner |
| Dart 代码 | `libapp.so` 9,110,424 B，AOT 快照，**未混淆** | 快照字符串表 |
| 应用 Dart 文件 | 84 个，命名空间 `package:ttasmr/` | 快照字符串表 |
| 第三方 Dart 包 | 85 个 | 快照字符串表 |
| 后端 | `http://music.90us.net/ttasmr/`（明文 HTTP） | 快照字符串表 |
| 广告栈 | Pangle 穿山甲 + Google Mobile Ads | `libpangleflipped.so`、`meta-data` |
| 统计 / 崩溃 | Umeng `5f47b75d12981d3ca309c6f5` + Bugly | `meta-data`、`libBugly-ext.so` |
| 播放插件 | `com.chen.notification_audio_player`（私有） | Manifest service/receiver |

**关键结论**：`libapp.so` 符号表被剥离到只剩 5 个 Dart 快照符号，但**字符串表完整**——类名、方法名、JSON 键、接口名、中文文案、平台通道名都能逐条还原。

---

## 二、还原结果

### 平台通道（与安卓端完全一致）

```
ttasmr_platform_channel          MethodChannel
ttasmr_platform_event_channel    EventChannel
ttasmr.db                        本地 SQLite
```

### 目录结构（84 个原始文件已 1:1 落位）

```
lib/
├── main.dart
├── common/      app_config  db  global
├── config/      config  headers  service_url
├── channels/    platform_channel
├── dialog/      common_dialog  dialogs  set_timer_close_dialog  update_dialog
│                guide/push/sign_check/network_verify/modify_avatar/modify_user_name
├── extension/   extension
├── model/       video  topic  comment  user_info  response_data  model  person_page_info
├── pages/       24 个业务页
├── providers/   player  setting  view_data
├── services/    api_service  app_service  common_service  download  ad_service
├── utils/       db_client  enc_dec  util
└── widgets/     video_list_view  audio_list_view  common_app_bar  pull_refresh_list_view
                 pull_tab_refresh_list_view  square_radius_image
                 sticky_tabBar_delegate  progress_slider_track_shape  toast  Dialogs
```

### 接口清单（由方法名表还原）

`getRecommendList` `getRecommendVideoList` `getRankList` `getTopicList`
`getCollectList` `getCommentList` `get_video_comments` `send_video_comment`
`like_video_comment` `categoryTopicList` `categoryAudioList` `categoryDetailV2`
`authorVideoList` `topic_audio_list` `verifyCheckCode` `updateIsCollect` `app_config`

---

## 三、云构建（推荐）

### 为什么用云构建

iOS 的 `.ipa` 里必须是 Xcode 编译出的 ARM64 Mach-O 可执行文件。
Windows 上无论如何都产不出来——这是工具链的硬限制，不是权限问题。

GitHub Actions 的 `macos-14` runner 自带完整 Xcode + Flutter，免费额度足够。

### 步骤

```bash
cd flutter_rebuild
git init
git add -A
git commit -m "ttasmr ios rebuild"
git branch -M main
git remote add origin https://github.com/<你的用户名>/<仓库名>.git
git push -u origin main
```

然后：

1. 打开仓库 → **Actions** 标签
2. 左侧选 **Build iOS IPA**
3. 点 **Run workflow**
   - `bundle_id`：默认 `com.chen.ttasmr`，可改
   - `display_name`：默认 `天天静听`
4. 等约 8–15 分钟
5. 构建完成后，页面底部 **Artifacts** → 下载 `ttasmr-unsigned-ipa`

### 工作流做了什么

| 步骤 | 说明 |
|---|---|
| Setup Flutter 3.19.6 | 固定版本，避免版本漂移 |
| `flutter pub get` | 拉依赖 |
| `./prepare_ios.sh` | **关键**：`flutter create` 生成官方 iOS 模板到临时目录，只搬 `ios/` 过来；再叠加 `ios_overlay/` 的 AppDelegate / AudioSessionManager / Info.plist / 图标；用 `xcodeproj` gem 把 Swift 文件加进 Runner target |
| `pod install` | 装原生 pod |
| `flutter build ios --release --no-codesign` | 编译 |
| 打包 Payload → zip | 产出 ipa |
| upload-artifact | 上传产物 |

> **为什么不提交 pbxproj**：`project.pbxproj` 对 Flutter / Xcode / CocoaPods 版本极其敏感，
> 手写或跨版本复用极容易在 `pod install` / `xcodebuild` 阶段炸掉。
> 让 `flutter create` 生成官方模板再叠加自定义文件，是云构建最稳的路径。

---

## 四、本地构建（有 Mac 时）

```bash
chmod +x build_ipa.sh sign_ipa.sh prepare_ios.sh
./build_ipa.sh
# → build/ipa/ttasmr-unsigned.ipa
```

## 五、签名

```bash
./sign_ipa.sh \
  --ipa     build/ipa/ttasmr-unsigned.ipa \
  --p12     /path/cert.p12 \
  --p12pass 'P12_PASSWORD' \
  --prov    /path/profile.mobileprovision \
  --out     build/ipa/ttasmr-signed.ipa
```

或直接用 **Sideloadly / AltStore / 爱思助手 / 企业证书分发平台** 安装未签名 ipa。

---

## 六、iOS 侧等价替换

| 安卓能力 | iOS 实现 | 位置 |
|---|---|---|
| 前台服务 + WAKE_LOCK（后台播放） | `AVAudioSession(.playback)` + `UIBackgroundModes: audio` | `ios_overlay/Runner/AudioSessionManager.swift` |
| `NotificationAudioPlayer` 媒体通知栏 | `MPNowPlayingInfoCenter` + `MPRemoteCommandCenter` | `plugins/notification_audio_player/ios/` |
| `TimerCloseReceiver` 定时关闭 | `Timer` | 同上 |
| `flutter_downloader`（前台服务） | `dio.download` → 沙盒 `Documents/TTDownload/` | `lib/services/download.dart` |
| Pangle 激励视频 | no-op，直接判定奖励到手 | `lib/services/ad_service.dart` |
| Umeng / Bugly | 不接入 | — |
| `VideoPreviewActivity` | Flutter 路由 `VideoPage` | `lib/pages/video_page.dart` |

### 权限映射

| AndroidManifest 权限 | iOS 对应 |
|---|---|
| `INTERNET` / `ACCESS_NETWORK_STATE` | 系统默认，无需声明 |
| `FOREGROUND_SERVICE` / `WAKE_LOCK` | `UIBackgroundModes: audio` |
| `POST_NOTIFICATIONS` | 运行时授权 |
| `WRITE/READ_EXTERNAL_STORAGE` | `NSPhotoLibrary*UsageDescription` |
| `ACCESS_FINE_LOCATION` | 不声明（广告 SDK 未接入） |
| `REQUEST_INSTALL_PACKAGES` | iOS 不适用 |
| `READ_LOGS` / `QUERY_ALL_PACKAGES` / `SYSTEM_ALERT_WINDOW` | iOS 无对应 |

**ATS**：源 APK 开了 `usesCleartextTraffic="true"`。这里没有整体关闭 ATS，
而是按域名精确放行 `music.90us.net`、`p1/p2.music.126.net`、`api.bilibili.com`。

---

## 七、已知限制

1. **Dart 业务逻辑是结构级还原，不是逐行等价。**
   AOT 快照里没有源码。已还原：全部文件路径、类名、方法名、JSON 键、接口名、
   平台通道名、267 条中文 UI 文案、页面结构与导航关系。
   未还原：具体算法实现细节。建议把 `lib/services/api_service.dart` 与真实后端抓包比对一次。

2. **Pangle 没有 iOS 版**，Umeng/Bugly 未接入。
   `AdService` 统一返回成功，免广告天数、任务引导等业务不被阻塞。

3. **Flutter 版本差异**：源为 2.18.6，云构建用 3.19.6。
   已在 `ios_overlay` 层做了适配（`AppDelegate` 安全解包 rootViewController）。

4. **明文 HTTP**：若后端已上 HTTPS，改 `lib/config/service_url.dart` 的 `base`
   并删掉 `Info.plist` 里对应的 `NSExceptionDomains`。

---

## 八、目录说明

```
flutter_rebuild/
├── .github/workflows/build-ios.yml   云构建工作流
├── lib/                              86 个 Dart 文件（84 原始 + 2 新增）
├── assets/                           APK 还原的全部 Flutter 资源
├── plugins/notification_audio_player/ 本地插件（iOS 播放实现）
├── ios_overlay/                      CI 要叠加进生成工程的文件
│   └── Runner/
│       ├── AppDelegate.swift
│       ├── AudioSessionManager.swift
│       ├── Info.plist
│       └── Assets.xcassets/AppIcon.appiconset/   原图标还原的 15 个尺寸
├── prepare_ios.sh                    生成 iOS 工程 + 叠加（CI 核心）
├── build_ipa.sh                      本地一键构建
├── sign_ipa.sh                       证书签名
└── analysis/                         逆向证据（字符串表、Manifest、API 清单）
```
