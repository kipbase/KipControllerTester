#!/bin/bash
# 一键构建 KipControllerTester（Release）并签名到 dist/
set -euo pipefail

cd "$(dirname "$0")/.."

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "缺少 xcodegen，请先执行: brew install xcodegen" >&2
  exit 1
fi

echo "==> 生成 Xcode 工程"
xcodegen generate

PROJECT_VERSION="$(sed -n 's/^[[:space:]]*MARKETING_VERSION:[[:space:]]*\(.*\)$/\1/p' project.yml | head -1 | tr -d '"')"
PROJECT_BUILD_NUMBER="$(sed -n 's/^[[:space:]]*CURRENT_PROJECT_VERSION:[[:space:]]*\(.*\)$/\1/p' project.yml | head -1 | tr -d '"')"
VERSION="${KIPCONTROLLERTESTER_VERSION:-${PROJECT_VERSION:-0.1.3}}"
VERSION="${VERSION#v}"
BUILD_NUMBER="${KIPCONTROLLERTESTER_BUILD_NUMBER:-${PROJECT_BUILD_NUMBER:-4}}"

echo "==> 构建 Release（版本 ${VERSION}，构建号 ${BUILD_NUMBER}）"
xcodebuild \
  -project KipControllerTester.xcodeproj \
  -scheme KipControllerTester \
  -configuration Release \
  -derivedDataPath build/DerivedData \
  -clonedSourcePackagesDirPath build/SourcePackages \
  MARKETING_VERSION="$VERSION" \
  CURRENT_PROJECT_VERSION="$BUILD_NUMBER" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  build

echo "==> 拷贝到 dist/"
mkdir -p dist
rm -rf dist/KipControllerTester.app
cp -R build/DerivedData/Build/Products/Release/KipControllerTester.app dist/

echo "==> 签名"
IDENTITY="${KIPCONTROLLERTESTER_SIGN_IDENTITY:-}"
if [ -z "$IDENTITY" ]; then
  IDENTITY="$(security find-identity -v -p codesigning 2>/dev/null | sed -n '1s/^[^"]*"\([^"]*\)".*$/\1/p' || true)"
fi
if [ -n "$IDENTITY" ]; then
  codesign --force --deep --sign "$IDENTITY" --timestamp=none dist/KipControllerTester.app
else
  echo "未找到签名证书，使用 ad-hoc 签名"
  codesign --force --deep --sign - dist/KipControllerTester.app
fi
codesign --verify --deep --strict dist/KipControllerTester.app
echo "==> 签名通过: $(codesign -dv dist/KipControllerTester.app 2>&1 | grep '^Authority=' | head -1)"

VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' dist/KipControllerTester.app/Contents/Info.plist)"

echo "完成: dist/KipControllerTester.app（版本 ${VERSION}，不再压缩 zip）"
