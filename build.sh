#!/usr/bin/env bash
# 在 Mac 上一键出「未签名 IPA」（巨魔 / TrollStore 直接装）
# 需要：Xcode、Homebrew、xcodegen（brew install xcodegen）
set -euo pipefail
cd "$(dirname "$0")"

command -v xcodegen >/dev/null 2>&1 || {
  echo "缺少 xcodegen，先执行： brew install xcodegen"
  exit 1
}

xcodegen generate

xcodebuild \
  -project TieGuan.xcodeproj \
  -scheme TieGuan \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  build

APP=$(find build/Build/Products/Release-iphoneos -maxdepth 1 -name "*.app" | head -n 1)
echo "App: $APP"

rm -rf Payload TieGuan-unsigned.ipa
mkdir -p Payload
cp -R "$APP" Payload/
rm -rf Payload/*.app/_CodeSignature Payload/*.app/embedded.mobileprovision 2>/dev/null || true
zip -qry TieGuan-unsigned.ipa Payload

echo ""
echo "✅ 已生成未签名 IPA："
echo "   $(pwd)/TieGuan-unsigned.ipa"
