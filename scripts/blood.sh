#!/usr/bin/env bash
# Run the Blood compiler with the zig-backed BLOOD_CC wrapper.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
prefix="$(bash "$root/scripts/prepare-bloody-cc.sh")"
blood_bin="${BLOOD:-$(command -v blood)}"
if [[ -z "$blood_bin" || ! -x "$blood_bin" ]]; then
  echo "blood.sh: blood compiler not found; run 'mise run install' or set BLOOD" >&2
  exit 1
fi
BLOOD_CC="$prefix/bin/blood-cc" exec "$blood_bin" "$@"
