#!/usr/bin/env bash
# Build one bloody-apps target from this repository.
# usage: scripts/build-target.sh <target> <out> [bloody-apps flags...]
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
target="${1:-}"
out="${2:-}"
if [[ -z "$target" || -z "$out" ]]; then
  echo "usage: $0 <target> <out> [flags...]" >&2
  exit 2
fi
shift 2

prefix="$(bash "$root/scripts/prepare-bloody-cc.sh")"
blood_bin="${BLOOD:-$(command -v blood)}"
version="${VERSION:-}"
if [[ -z "$version" ]]; then
  version="$(git -C "$root" describe --tags --exact-match 2>/dev/null || git -C "$root" describe --tags --always 2>/dev/null || echo 0.1.0)"
fi

mkdir -p "$(dirname "$out")"
ZIG="$prefix/bin/zig" BLOOD="$blood_bin" \
  "$prefix/bin/bloody-apps" build "$target" --dir "$root" --version "$version" --out "$out" "$@"
