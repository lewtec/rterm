#!/usr/bin/env bash
# Build the universal rterm.app and wrap it in artifacts/rterm-<version>.dmg.
#
# Runs on Linux and macOS. The Darwin slices are built with Blood through
# bloody-apps' pure-Blood AppKit WindowHost and zig cc (no Xcode/SDK needed).
# The HFS+ volume, the UDIF container, and the Finder .DS_Store are written by
# packaging/dmg (pure Go), so there is no hdiutil or iconutil dependency.
#
# VERSION comes from the environment, or from an exact git tag.
#
#   scripts/package-dmg.sh              cross-build both Darwin slices, then pack
#   scripts/package-dmg.sh --from-dist  pack the slices GoReleaser left in dist/
#   scripts/package-dmg.sh --from-build pack the slices under build/release/
#   scripts/package-dmg.sh --smoke      pack a stub app; tests the packager
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

mode="${1:-build}"
case "$mode" in
  build | --from-dist | --from-build | --smoke) ;;
  *)
    echo "usage: $0 [--from-dist|--from-build|--smoke]" >&2
    exit 2
    ;;
esac

version="${VERSION:-}"
if [[ "$mode" == "--smoke" ]]; then
  version="${version:-0.0.0-smoke}"
elif [[ -z "$version" ]]; then
  if tag="$(git describe --tags --exact-match 2>/dev/null)"; then
    version="$tag"
  fi
fi
if [[ -z "$version" ]]; then
  echo "package-dmg: set VERSION or run on an exact git tag" >&2
  exit 1
fi

artifacts="$root/artifacts"
stage="$root/build/dmg"
dmg="$artifacts/rterm-$version.dmg"
[[ "$mode" == "--smoke" ]] || mkdir -p "$artifacts"

arm64=""
amd64=""

if [[ "$mode" == "--smoke" ]]; then
  stage="$root/build/dmg-smoke"
  dmg="$root/build/rterm-$version.dmg"
  mkdir -p "$stage"
  stub="$root/build/rterm-stub"
  printf '#!/bin/sh\nexit 0\n' >"$stub"
  chmod +x "$stub"
  arm64="$stub"
elif [[ "$mode" == "--from-dist" ]]; then
  for candidate in \
    "$root/dist/rterm_aarch64-macos/rterm" \
    "$root/dist/rterm_darwin_arm64/rterm" \
    "$root/dist/rterm_aarch64-apple-darwin/rterm"; do
    if [[ -f "$candidate" ]]; then arm64="$candidate"; break; fi
  done
  for candidate in \
    "$root/dist/rterm_x86_64-macos/rterm" \
    "$root/dist/rterm_darwin_amd64/rterm" \
    "$root/dist/rterm_x86_64-apple-darwin/rterm"; do
    if [[ -f "$candidate" ]]; then amd64="$candidate"; break; fi
  done
  if [[ -z "$arm64" && -z "$amd64" ]]; then
    echo "package-dmg: no Darwin binaries in dist/; run goreleaser or drop --from-dist" >&2
    exit 1
  fi
elif [[ "$mode" == "--from-build" ]]; then
  for candidate in \
    "$root/build/release/rterm-darwin-arm64.app/Contents/MacOS/rterm" \
    "$root/build/release/rterm_darwin_arm64"; do
    if [[ -f "$candidate" ]]; then arm64="$candidate"; break; fi
  done
  for candidate in \
    "$root/build/release/rterm-darwin-amd64.app/Contents/MacOS/rterm" \
    "$root/build/release/rterm_darwin_amd64"; do
    if [[ -f "$candidate" ]]; then amd64="$candidate"; break; fi
  done
  if [[ -z "$arm64" && -z "$amd64" ]]; then
    echo "package-dmg: no Darwin binaries in build/release/; run package-dmg without --from-build" >&2
    exit 1
  fi
else
  mkdir -p "$root/build/release"
  VERSION="$version" bash "$root/scripts/build-target.sh" darwin-arm64-app \
    "$root/build/release/rterm-darwin-arm64.app"
  VERSION="$version" bash "$root/scripts/build-target.sh" darwin-amd64-app \
    "$root/build/release/rterm-darwin-amd64.app"
  arm64="$root/build/release/rterm-darwin-arm64.app/Contents/MacOS/rterm"
  amd64="$root/build/release/rterm-darwin-amd64.app/Contents/MacOS/rterm"
fi

flags=(
  -version "$version"
  -output "$dmg"
  -stage "$stage"
  -plist "$root/packaging/Info.plist"
  -icon "$root/packaging/icon.png"
)
[[ -n "$arm64" ]] && flags+=(-arm64 "$arm64")
[[ -n "$amd64" ]] && flags+=(-amd64 "$amd64")
[[ "$mode" == "--smoke" ]] && flags+=(-allow-non-macho)

if ! command -v go >/dev/null 2>&1; then
  echo "package-dmg: go not found; run 'mise run package' so mise puts Go on PATH" >&2
  exit 1
fi

go -C packaging/dmg run . "${flags[@]}"
echo "package-dmg: $dmg"
