#!/usr/bin/env bash
# =============================================================================
# 本地一键构建（macOS）——同样走 prepare_ios.sh 的生成流程
# =============================================================================
set -euo pipefail
cd "$(dirname "$0")"

BUNDLE_ID="${BUNDLE_ID:-com.chen.ttasmr}"
DISPLAY_NAME="${DISPLAY_NAME:-天天静听}"
OUT_DIR="${OUT_DIR:-build/ipa}"
IPA_NAME="${IPA_NAME:-ttasmr-unsigned.ipa}"

echo "==> 环境检查"
command -v flutter     >/dev/null || { echo "缺少 flutter";     exit 1; }
command -v pod         >/dev/null || { echo "缺少 CocoaPods";   exit 1; }
command -v xcodebuild  >/dev/null || { echo "缺少 xcodebuild";  exit 1; }

flutter --version
xcodebuild -version

echo "==> 拉取 Dart 依赖"
flutter pub get

echo "==> 生成 iOS 工程并叠加自定义文件"
chmod +x prepare_ios.sh
BUNDLE_ID="$BUNDLE_ID" DISPLAY_NAME="$DISPLAY_NAME" ./prepare_ios.sh

echo "==> CocoaPods"
( cd ios && pod repo update || true; pod install --deployment=false )

echo "==> 编译 Release（不签名）"
flutter build ios --release --no-codesign \
  --build-name=4.3.3 --build-number=380

APP_PATH="build/ios/iphoneos/Runner.app"
[ -d "$APP_PATH" ] || { echo "未生成 $APP_PATH"; exit 1; }

echo "==> 组装 ipa"
rm -rf build/ipa_payload
mkdir -p build/ipa_payload/Payload "$OUT_DIR"
cp -R "$APP_PATH" build/ipa_payload/Payload/
( cd build/ipa_payload && zip -qry "$IPA_NAME" Payload )
mv "build/ipa_payload/$IPA_NAME" "$OUT_DIR/$IPA_NAME"

echo "==> 校验"
file  "$APP_PATH/Runner"
lipo -archs "$APP_PATH/Runner" || true
unzip -l "$OUT_DIR/$IPA_NAME" | head -n 8

echo ""
echo "完成：$OUT_DIR/$IPA_NAME  ($(du -h "$OUT_DIR/$IPA_NAME" | cut -f1))"
echo "签名：./sign_ipa.sh --ipa $OUT_DIR/$IPA_NAME --p12 证书.p12 --p12pass '密码' --prov 描述文件.mobileprovision"
