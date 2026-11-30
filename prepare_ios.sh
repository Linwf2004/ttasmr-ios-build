#!/usr/bin/env bash
# =============================================================================
# 生成 iOS 工程 + 叠加自定义文件（在 macOS / GitHub Actions 上执行）
#
# 为什么不直接提交 pbxproj：
#   project.pbxproj 对 Flutter / Xcode / CocoaPods 版本极敏感，手写或跨版本复用
#   很容易在 pod install / xcodebuild 阶段失败。
#   这里让 `flutter create` 生成官方 iOS 模板，再把本工程的自定义文件叠加进去。
#
# 关键点：flutter create . 会覆盖 lib/main.dart。所以先生成到临时目录，
#         只取其中的 ios/ 搬过来，lib/ 完全不动。
# =============================================================================
set -euo pipefail

cd "$(dirname "$0")"
ROOT="$(pwd)"

BUNDLE_ID="${BUNDLE_ID:-com.chen.ttasmr}"
DISPLAY_NAME="${DISPLAY_NAME:-天天静听}"
APP_ORG="${APP_ORG:-com.chen}"

echo "==> 1/6 备份 lib/ 与 pubspec.yaml（防止任何工具链误覆盖）"
BACKUP="$(mktemp -d)"
cp -R lib "$BACKUP/lib"
cp pubspec.yaml "$BACKUP/pubspec.yaml"
echo "    backup -> $BACKUP"

echo "==> 2/6 在临时目录生成官方 iOS 模板"
TMPGEN="$(mktemp -d)"
cd "$TMPGEN"
flutter create \
  --platforms=ios \
  --org "$APP_ORG" \
  --project-name ttasmr \
  --template=app \
  ttasmr
cd "$ROOT"

echo "==> 3/6 搬入 ios/（保留已有 ios_overlay）"
rm -rf ios
cp -R "$TMPGEN/ttasmr/ios" ./ios
rm -rf "$TMPGEN"

# 新版 flutter create 不生成 Podfile（推迟到首次 build），这里补一份标准的。
# 内容与 Flutter 官方模板一致，只把部署目标定成 12.0。
if [ ! -f ios/Podfile ]; then
  echo "    生成 Podfile"
  cat > ios/Podfile <<'PODFILE'
platform :ios, '12.0'

ENV['COCOAPODS_DISABLE_STATS'] = 'true'

project 'Runner', {
  'Debug' => :debug,
  'Profile' => :release,
  'Release' => :release,
}

def flutter_root
  generated_xcode_build_settings_path = File.expand_path(File.join('..', 'Flutter', 'Generated.xcconfig'), __FILE__)
  unless File.exist?(generated_xcode_build_settings_path)
    raise "#{generated_xcode_build_settings_path} must exist. Run flutter pub get first."
  end

  File.foreach(generated_xcode_build_settings_path) do |line|
    matches = line.match(/FLUTTER_ROOT\=(.*)/)
    return matches[1].strip if matches
  end
  raise "FLUTTER_ROOT not found in #{generated_xcode_build_settings_path}. Try deleting Generated.xcconfig, then run flutter pub get"
end

require File.expand_path(File.join('packages', 'flutter_tools', 'bin', 'podhelper'), flutter_root)

flutter_ios_podfile_setup

target 'Runner' do
  use_frameworks!

  flutter_install_all_ios_pods File.dirname(File.realpath(__FILE__))
end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '12.0'
      config.build_settings['ENABLE_BITCODE'] = 'NO'
    end
  end
end
PODFILE
fi

echo "==> 4/6 叠加自定义 Runner 源文件"
cp ios_overlay/Runner/AppDelegate.swift         ios/Runner/AppDelegate.swift
cp ios_overlay/Runner/AudioSessionManager.swift ios/Runner/AudioSessionManager.swift
cp ios_overlay/Runner/Info.plist                ios/Runner/Info.plist

# 注意：不要删 AppDelegate.h。Flutter 3.19 模板已不含该文件，但若模板仍引用它，
# 删除会导致 xcodebuild 找不到文件。让它自然存在或不存在。

# 图标：模板自带 AppIcon；用还原的原图标覆盖
if [ -d ios_overlay/Runner/Assets.xcassets/AppIcon.appiconset ]; then
  cp -R ios_overlay/Runner/Assets.xcassets/AppIcon.appiconset/. \
        ios/Runner/Assets.xcassets/AppIcon.appiconset/
  echo "    app icons applied"
fi

echo "==> 5/6 用 xcodeproj 把 AudioSessionManager.swift 加入 Runner target"
if ! gem list -i xcodeproj >/dev/null 2>&1; then
  gem install xcodeproj --no-document
fi

ruby <<'RUBY'
require 'xcodeproj'

project_path = 'ios/Runner.xcodeproj'
project = Xcodeproj::Project.open(project_path)
target = project.targets.find { |t| t.name == 'Runner' }
raise 'Runner target not found' unless target

group = project.main_group['Runner']
raise 'Runner group not found' unless group

%w[AudioSessionManager.swift AppDelegate.swift].each do |file_name|
  next unless File.exist?(File.join('ios/Runner', file_name))
  existing = group.files.find { |f| f.path == file_name }
  if existing.nil?
    file_ref = group.new_reference(file_name)
    target.source_build_phase.add_file_reference(file_ref)
    puts "added #{file_name}"
  else
    # 已存在但可能未加入编译阶段
    unless target.source_build_phase.files_references.include?(existing)
      target.source_build_phase.add_file_reference(existing)
      puts "re-added #{file_name} to build phase"
    else
      puts "#{file_name} already in build phase"
    end
  end
end

project.save
puts 'pbxproj saved'
RUBY

echo "==> 6/6 写入 Bundle ID / 显示名 / 版本，并提升部署目标"
PLIST="ios/Runner/Info.plist"
pb_set() {
  /usr/libexec/PlistBuddy -c "Set :$1 $2" "$PLIST" 2>/dev/null \
    || /usr/libexec/PlistBuddy -c "Add :$1 string $2" "$PLIST"
}
pb_set CFBundleIdentifier "$BUNDLE_ID"
pb_set CFBundleShortVersionString "4.3.3"
pb_set CFBundleVersion "380"

# 中文显示名：GitHub Actions 的 env 传参会把中文转成 ????，
# 所以直接在本脚本内写 UTF-8 字面量（本文件是 UTF-8）。
DEFAULT_CN_NAME="天天静听"
if [ -z "${DISPLAY_NAME:-}" ] || [ "$DISPLAY_NAME" = "????" ]; then
  FINAL_NAME="$DEFAULT_CN_NAME"
else
  FINAL_NAME="$DISPLAY_NAME"
fi

cat > /tmp/set_display_name.py <<'PYEOF'
import plistlib, sys
path, name = sys.argv[1], sys.argv[2]
if not name or set(name) == {'?'}:
    name = '\u5929\u5929\u9759\u542c'
with open(path, 'rb') as f:
    d = plistlib.load(f)
d['CFBundleDisplayName'] = name
with open(path, 'wb') as f:
    plistlib.dump(d, f)
print('CFBundleDisplayName ->', name)
PYEOF

python3 /tmp/set_display_name.py "$PLIST" "$FINAL_NAME"

if [ -f ios/Podfile ]; then
  grep -n "platform :ios" ios/Podfile || true
fi

echo ""
echo "✅ iOS 工程准备完成"
echo "   Bundle ID : ${BUNDLE_ID}"
echo "   显示名    : ${FINAL_NAME}"
ls -la ios/Runner | head -n 20

# 双保险：确认 lib/main.dart 没被覆盖
echo "==> 校验 lib/main.dart"
if ! grep -q "TtasmrApp" lib/main.dart 2>/dev/null; then
  echo "!! lib/main.dart 被覆盖，从备份恢复"
  rm -rf lib
  cp -R "$BACKUP/lib" lib
  cp "$BACKUP/pubspec.yaml" pubspec.yaml
fi
grep -c "TtasmrApp" lib/main.dart || true
echo "完成"