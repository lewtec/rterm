#!/usr/bin/env bash
# GoReleaser Zig-builder shim: translates GoReleaser's zig invocation into a
# bloody-apps build and stages the binary where GoReleaser expects it.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
if [[ "${1:-}" != "build" ]]; then
  echo "goreleaser-blood: expected build command, got '${1:-}'" >&2
  exit 2
fi
shift

ztarget=""
prefix_dir=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    -Dtarget=*) ztarget="${1#-Dtarget=}"; shift ;;
    -p)
      prefix_dir="${2:-}"
      shift 2
      ;;
    *)
      shift
      ;;
  esac
done
if [[ -z "$ztarget" || -z "$prefix_dir" ]]; then
  echo "goreleaser-blood: missing -Dtarget or -p" >&2
  exit 2
fi

# GoReleaser fans out target builds in parallel, but the Blood compiler shares
# one workspace/cache directory and concurrent compiles race on its scratch
# objects. Serialize only the actual target build so parallel GoReleaser tasks
# do not corrupt each other's compilation.
lock="$root/build/goreleaser/.blood-build.lock"
mkdir -p "$(dirname "$lock")"
if command -v flock >/dev/null 2>&1; then
  exec 9>"$lock"
  flock 9
else
  while ! mkdir "$lock.d" 2>/dev/null; do sleep 0.2; done
  trap 'rmdir "$lock.d" 2>/dev/null || true' EXIT
fi

case "$ztarget" in
  x86_64-linux* | amd64-linux*) btarget=linux-amd64-appimage; tag=linux-amd64; arch=amd64 ;;
  aarch64-linux* | arm64-linux*) btarget=linux-arm64-appimage; tag=linux-arm64; arch=arm64 ;;
  x86_64-macos* | x86_64-darwin*) btarget=darwin-amd64-app; tag=macos-amd64; arch=amd64 ;;
  aarch64-macos* | arm64-macos* | aarch64-darwin*) btarget=darwin-arm64-app; tag=macos-arm64; arch=arm64 ;;
  x86_64-windows* | amd64-windows*) btarget=windows-amd64-exe; tag=windows-amd64; arch=amd64 ;;
  aarch64-windows* | arm64-windows*) btarget=windows-arm64-exe; tag=windows-arm64; arch=arm64 ;;
  *)
    echo "goreleaser-blood: unsupported target: $ztarget" >&2
    exit 2
    ;;
esac

version="${GORELEASER_CURRENT_TAG:-${VERSION:-}}"
if [[ -z "$version" ]]; then
  version="$(git -C "$root" describe --tags --always 2>/dev/null || echo 0.0.0-dev)"
fi

work="$root/build/goreleaser/$ztarget"
rm -rf "$work"
mkdir -p "$work"
bin_dir="$root/$prefix_dir/bin"
rm -rf "$root/$prefix_dir"
mkdir -p "$bin_dir"

# Builds run in parallel, so only remove this target's staging directory and
# raw output; never wipe the shared dist/.build directory.
cleanup_target() {
  rm -rf "$root/dist/.cross-$tag"
  rm -f "$root/dist/.build/rterm-${1}"
}
export VERSION
if [[ "$btarget" == *-app ]]; then
  app="$work/rterm.app"
  bash "$root/scripts/build-target.sh" "$btarget" "$app" >&2
  cp "$app/Contents/MacOS/rterm" "$bin_dir/rterm"
  cleanup_target "darwin-$arch"
elif [[ "$btarget" == *-appimage ]]; then
  image="$work/rterm.AppImage"
  bash "$root/scripts/build-target.sh" "$btarget" "$image" >&2
  raw="$root/dist/.build/rterm-linux-$arch"
  if [[ ! -f "$raw" ]]; then
    echo "goreleaser-blood: built linux binary not found at $raw" >&2
    exit 1
  fi
  cp "$raw" "$bin_dir/rterm"
  cleanup_target "linux-$arch"
else
  exe="$work/rterm.exe"
  bash "$root/scripts/build-target.sh" "$btarget" "$exe" >&2
  cp "$exe" "$bin_dir/rterm.exe"
  cp "$exe" "$bin_dir/rterm"
  cleanup_target "windows-$arch.exe"
fi
