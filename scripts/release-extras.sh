#!/usr/bin/env bash
# Build mobile artifacts (Android APK, iOS IPA) and the styled macOS DMG.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
version="${1:-${VERSION:-}}"
if [[ -z "$version" ]]; then
  version="$(git -C "$root" describe --tags --exact-match 2>/dev/null || git -C "$root" describe --tags --always 2>/dev/null || echo 0.1.0)"
fi
export VERSION="$version"

mkdir -p "$root/artifacts"
bash "$root/scripts/build-target.sh" android-arm64-apk "$root/artifacts/rterm-$version-android-arm64.apk"
bash "$root/scripts/build-target.sh" ios-arm64-ipa "$root/artifacts/rterm-$version-ios-arm64.ipa"
if [[ ! -f "$root/artifacts/rterm-$version.dmg" ]]; then
  VERSION="$version" bash "$root/scripts/package-dmg.sh"
fi
# bloody-apps stages temporary builds under <app>/dist; keep dist clean so
# GoReleaser can own it for the main build matrix.
rm -rf "$root/dist"
