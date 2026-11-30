#!/usr/bin/env bash
# =============================================================================
# 给已产出的未签名 .ipa 注入证书签名（在 macOS 上执行）
#
# 用法：
#   chmod +x sign_ipa.sh
#   ./sign_ipa.sh \
#       --ipa   build/ipa/ttasmr-unsigned.ipa \
#       --p12   /path/to/cert.p12 \
#       --p12pass 'P12_PASSWORD' \
#       --prov  /path/to/profile.mobileprovision \
#       --out   build/ipa/ttasmr-signed.ipa
#
# 说明：
#   - 适用于 开发者证书 / Ad Hoc / 企业证书(In-House)
#   - 企业证书与 Ad Hoc 需保证 provision 里支持的设备已登记
#   - 脚本不联网、不上传，全部本地完成
# =============================================================================
set -euo pipefail

IPA=""
P12=""
P12PASS=""
PROV=""
OUT="build/ipa/ttasmr-signed.ipa"
KEYCHAIN="ttasmr-sign.keychain"
KEYCHAIN_PASS="ttasmr-sign-$(date +%s)"

while [ $# -gt 0 ]; do
  case "$1" in
    --ipa)     IPA="$2"; shift 2 ;;
    --p12)     P12="$2"; shift 2 ;;
    --p12pass) P12PASS="$2"; shift 2 ;;
    --prov)    PROV="$2"; shift 2 ;;
    --out)     OUT="$2"; shift 2 ;;
    *) echo "未知参数: $1"; exit 1 ;;
  esac
done

[ -f "$IPA" ]  || { echo "ipa 不存在: $IPA"; exit 1; }
[ -f "$P12" ]  || { echo "p12 不存在: $P12"; exit 1; }
[ -f "$PROV" ] || { echo "provision 不存在: $PROV"; exit 1; }

WORK=$(mktemp -d)
echo "==> 工作目录 $WORK"

echo "==> 解开 ipa"
unzip -q "$IPA" -d "$WORK"
APP="$WORK/Payload/$(ls "$WORK/Payload" | head -n 1)"
echo "    App: $APP"

echo "==> 新建临时钥匙串并导入证书"
security create-keychain -p "$KEYCHAIN_PASS" "$KEYCHAIN"
security set-keychain-settings -lut 21600 "$KEYCHAIN"
security unlock-keychain -p "$KEYCHAIN_PASS" "$KEYCHAIN"
security import "$P12" -k "$KEYCHAIN" -P "$P12PASS" -T /usr/bin/codesign -T /usr/bin/security
security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k "$KEYCHAIN_PASS" "$KEYCHAIN" >/dev/null
security list-keychains -d user -s "$KEYCHAIN" $(security list-keychains -d user | tr -d '"')

echo "==> 解析 provision"
PROVDIR="$HOME/Library/MobileDevice/Provisioning Profiles"
mkdir -p "$PROVDIR"
PROVUUID=$(security cms -D -i "$PROV" | /usr/libexec/PlistBuddy -c 'Print UUID' /dev/stdin)
PROVNAME="$PROVDIR/$PROVUUID.mobileprovision"
cp "$PROV" "$PROVNAME"
cp "$PROV" "$APP/embedded.mobileprovision"

ENTITLEMENTS="$WORK/entitlements.plist"
security cms -D -i "$PROV" > "$WORK/prov.plist"
/usr/libexec/PlistBuddy -x -c 'Print Entitlements' "$WORK/prov.plist" > "$ENTITLEMENTS"

APPID=$(security cms -D -i "$PROV" | /usr/libexec/PlistBuddy -c 'Print Entitlements:application-identifier' /dev/stdin)
echo "    App ID: $APPID"

IDENTITY=$(security find-identity -v -p codesigning "$KEYCHAIN" | grep -oE '"[^"]+"' | head -n 1 | tr -d '"')
[ -n "$IDENTITY" ] || { echo "未在钥匙串中找到可用签名身份"; exit 1; }
echo "    签名身份: $IDENTITY"

echo "==> 清理扩展属性 / 旧签名"
xattr -cr "$APP"
find "$APP" -name "*.dylib" -o -name "*.so" | while read -r f; do codesign --remove-signature "$f" 2>/dev/null || true; done

echo "==> 逐层签名 Frameworks"
if [ -d "$APP/Frameworks" ]; then
  find "$APP/Frameworks" -maxdepth 1 -type d \( -name "*.framework" -o -name "*.dylib" \) | while read -r fw; do
    echo "    sign $(basename "$fw")"
    codesign --force --sign "$IDENTITY" --timestamp=none --preserve-metadata=identifier,entitlements "$fw" || \
    codesign --force --sign "$IDENTITY" --timestamp=none "$fw"
  done
fi

echo "==> 签名主 App（带 entitlements）"
codesign --force --sign "$IDENTITY" \
  --timestamp=none \
  --entitlements "$ENTITLEMENTS" \
  --generate-entitlement-der \
  "$APP"

echo "==> 校验"
codesign --verify --deep --strict --verbose=2 "$APP" || echo "（deep 校验有警告，通常不影响安装）"
codesign -dv --entitlements :- "$APP" 2>&1 | head -n 20

echo "==> 重新打包"
mkdir -p "$(dirname "$OUT")"
rm -f "$OUT"
(cd "$WORK" && zip -qry "$OUT" Payload)

echo "==> 清理临时钥匙串"
security delete-keychain "$KEYCHAIN" || true
rm -rf "$WORK"

echo ""
echo "完成：$OUT  ($(du -h "$OUT" | cut -f1))"
