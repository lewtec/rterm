#!/usr/bin/env bash
# Prepare the self-contained zig/bloody-apps tool prefix.
#
# BLOOD_CC points at the bloody-apps CLI, whose built-in self-driver translates
# Blood's compiler and linker requests into `zig cc`. Blood confines C headers
# of external packages to the compiler prefix; keeping the zig lib and the CLI
# together under <prefix>/bin and <prefix>/include lets zig use its bundled
# headers and libc stubs without any host SDK.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cache="${XDG_CACHE_HOME:-$HOME/.cache}/rterm"
prefix="${BLOODY_CC_PREFIX:-$cache/bloody-cc}"
commit="${BLOODY_APPS_COMMIT:-ccee093315577ec77b19c3d61d10fdd5da846c6e}"

blood_bin="${BLOOD:-}"
if [[ -z "$blood_bin" ]]; then
  blood_bin="$(command -v blood || true)"
fi
if [[ -z "$blood_bin" || ! -x "$blood_bin" ]]; then
  echo "prepare-bloody-cc: blood compiler not found; run 'mise run install' or set BLOOD" >&2
  exit 1
fi

zig_bin="${ZIG_REAL:-}"
if [[ -z "$zig_bin" ]]; then
  zig_bin="$(command -v zig || true)"
fi
if [[ -z "$zig_bin" || ! -x "$zig_bin" ]]; then
  echo "prepare-bloody-cc: zig not found; run 'mise run install' or set ZIG_REAL" >&2
  exit 1
fi
while [[ -L "$zig_bin" ]]; do
  link_target="$(readlink "$zig_bin")"
  case "$link_target" in
    /*) zig_bin="$link_target" ;;
    *) zig_bin="$(dirname "$zig_bin")/$link_target" ;;
  esac
done
zig_bin="$(cd "$(dirname "$zig_bin")" && pwd)/$(basename "$zig_bin")"

mkdir -p "$cache"
lock="$prefix.lock"
if command -v flock >/dev/null 2>&1; then
  exec 9>"$lock"
  flock 9
else
  while ! mkdir "$lock" 2>/dev/null; do sleep 0.05; done
  trap 'rmdir "$lock" 2>/dev/null || true' EXIT
fi

zig_env="$("$zig_bin" env)"
lib_dir="$(printf '%s\n' "$zig_env" | sed -n 's/^[[:space:]]*\.lib_dir = "\(.*\)",/\1/p' | head -n 1)"
zig_version="$("$zig_bin" version)"
if [[ -z "$lib_dir" || ! -d "$lib_dir" ]]; then
  echo "prepare-bloody-cc: could not resolve zig lib directory" >&2
  exit 1
fi

mkdir -p "$prefix/bin" "$prefix/include"
stamp="v2|zig=$zig_bin|lib=$lib_dir|version=$zig_version"
if [[ ! -d "$prefix/include/zig-lib" || "$(cat "$prefix/zig.stamp" 2>/dev/null || true)" != "$stamp" ]]; then
  rm -rf "$prefix/include/zig-lib"
  tmp_zig_lib="$prefix/include/.zig-lib.tmp.$$"
  rm -rf "$tmp_zig_lib"
  # Hard-link when possible; a cross-filesystem -al attempt can leave a
  # partial tree behind, so fall back to a fresh recursive copy.
  if ! cp -al "$lib_dir" "$tmp_zig_lib" 2>/dev/null; then
    rm -rf "$tmp_zig_lib"
    cp -a "$lib_dir" "$tmp_zig_lib"
  fi
  mv "$tmp_zig_lib" "$prefix/include/zig-lib"
  printf '%s\n' "$stamp" > "$prefix/zig.stamp"
fi

# Wrapper used by bloody-apps' zigcc self-driver.
cat > "$prefix/bin/zig" <<EOF
#!/usr/bin/env bash
prefix="\$(cd "\$(dirname "\$0")/.." && pwd)"
export ZIG_LIB_DIR="\$prefix/include/zig-lib"
real="$zig_bin"
has_target=0
for a in "\$@"; do
  case "\$a" in -target|--target=*|-target=*) has_target=1 ;; esac
done
extra=()
if [ "\$has_target" = 0 ] && [ "\$1" = "cc" ] && [ -n "\${BLOODY_APPS_FFI_ROOT:-}" ] && [ -r "\$BLOODY_APPS_FFI_ROOT/.bloody-target" ]; then
  t="\$(tr -d '\r\n' < "\$BLOODY_APPS_FFI_ROOT/.bloody-target")"
  if [ -n "\$t" ]; then extra=(-target "\$t"); fi
fi
exec "\$real" "\$@" "\${extra[@]}"
EOF
chmod +x "$prefix/bin/zig"

# General Blood compiler wrapper (for local build/test and building the CLI).
case "$(uname -s)-$(uname -m)" in
  Darwin-arm64) host_target=aarch64-macos.15.0 ;;
  Darwin-x86_64) host_target=x86_64-macos.15.0 ;;
  Linux-aarch64 | Linux-arm64) host_target=aarch64-linux-gnu ;;
  *) host_target=x86_64-linux-gnu ;;
esac
cat > "$prefix/bin/blood-cc" <<EOF
#!/usr/bin/env bash
prefix="\$(cd "\$(dirname "\$0")/.." && pwd)"
export ZIG_LIB_DIR="\$prefix/include/zig-lib"
real="$zig_bin"
normalize() {
  local t="\$1"
  case "\$t" in
    aarch64-apple-*|arm64-apple-*) t="aarch64-macos.15.0" ;;
    x86_64-apple-*) t="x86_64-macos.15.0" ;;
    aarch64-pc-windows-msvc) t="aarch64-windows-msvc" ;;
    x86_64-pc-windows-msvc) t="x86_64-windows-msvc" ;;
    aarch64-pc-windows-gnu) t="aarch64-windows-gnu" ;;
    x86_64-pc-windows-gnu) t="x86_64-windows-gnu" ;;
    *) t="\${t//-unknown-/-}"; t="\${t//-pc-linux-/-linux-}" ;;
  esac
  printf '%s' "\$t"
}
args=()
next_target=0
target=""
for a in "\$@"; do
  if [ "\$a" = "--" ]; then continue; fi
  if [ "\$next_target" = 1 ]; then
    target="\$(normalize "\$a")"
    args+=("--target=\$target")
    next_target=0
    continue
  fi
  case "\$a" in
    --target=*) target="\$(normalize "\${a#--target=}")"; args+=("--target=\$target") ;;
    -target) next_target=1 ;;
    -march=*|-mcpu=*)
      cpu=""
      case "\$a" in
        -march=x86-64-v3) cpu="-mcpu=x86_64_v3" ;;
        -march=x86-64-v2) cpu="-mcpu=x86_64_v2" ;;
        -march=x86-64) cpu="-mcpu=x86_64" ;;
      esac
      if [ -n "\$cpu" ]; then args+=("\$cpu"); fi
      ;;
    -Wl,--push-state|-Wl,--pop-state|-Wl,-z,nopack-relative-relocs|-Wl,-z,pack-relative-relocs) ;;
    *) args+=("\$a") ;;
  esac
done
if [ -z "\$target" ] && [ "\$1" != "-dumpmachine" ] && [ "\$1" != "--version" ] && [ "\$1" != "-dumpversion" ]; then
  target="$host_target"
  args+=("--target=\$target")
fi
if [[ "\$target" == aarch64-linux-* ]]; then
  args+=("-mcpu=generic")
fi
exec "\$real" cc "\${args[@]}"
EOF
chmod +x "$prefix/bin/blood-cc"

src="$cache/bloody-apps-src-$commit"
if [[ ! -f "$src/package.blood" ]]; then
  tmp="$(mktemp -d "${TMPDIR:-/tmp}/bloody-apps.XXXXXX")"
  tarball="$tmp/src.tar.gz"
  ok=0
  for attempt in 1 2 3 4 5; do
    if curl -fsSL --http1.1 --max-time 120 \
      "https://codeload.github.com/lucasew/bloody-apps/tar.gz/$commit" \
      -o "$tarball" && tar -xzf "$tarball" -C "$tmp" --strip-components=1; then
      ok=1
      break
    fi
    sleep 1
  done
  if [[ "$ok" != 1 ]]; then
    rm -rf "$tmp"
    echo "prepare-bloody-cc: failed to fetch bloody-apps@$commit" >&2
    exit 1
  fi
  rm -f "$tarball"
  rm -rf "$src"
  mv "$tmp" "$src"
fi

# Blood 0.0.26 encodes TextRun.size_milli in 1/64 pt, while this bloody-apps
# snapshot decodes it as 1/16 pt (4x oversized glyphs). Patch the embedded
# pure-Blood hosts in the cached source before building the CLI.
patch_host() {
  local file="$1" pattern="$2" replacement="$3"
  perl -0pi -e "s{\Q$pattern\E}{$replacement}g" "$file"
  if ! grep -Fq "$replacement" "$file"; then
    echo "prepare-bloody-cc: failed to patch $file for Blood 0.0.26 text ABI" >&2
    exit 1
  fi
}
patch_host "$src/src/linux_ffi.blood" \
  "let size_pt = (size_milli.to_f64() / 16.0)" \
  "let size_pt = (size_milli.to_f64() / 64.0)"
patch_host "$src/src/android_ffi.blood" \
  "let size_pt = (size_milli.to_f64() / 16.0)" \
  "let size_pt = (size_milli.to_f64() / 64.0)"
patch_host "$src/src/mac_ffi.blood" \
  "let pt = size_milli.to_f64() / 16.0" \
  "let pt = size_milli.to_f64() / 64.0"
patch_host "$src/src/mac_ffi.blood" \
  "let sm_f = size_pt * 16.0f32 + 0.5f32" \
  "let sm_f = size_pt * 64.0f32 + 0.5f32"
# Add autorelease pools, live resize and chord keys to the macOS pure-Blood host.
perl "$root/scripts/patch-mac-host.pl" "$src/src/mac_ffi.blood"
# Keep Ctrl/Super chords printable in the Linux pure-Blood host.
perl "$root/scripts/patch-linux-host.pl" "$src/src/linux_ffi.blood"

cli="$prefix/bin/bloody-apps"
cli_stamp="commit=$commit|blood=$blood_bin|text_abi=64|mac_host=v33|linux_host=v7"
if [[ ! -x "$cli" || "$(cat "$prefix/bloody-apps.stamp" 2>/dev/null || true)" != "$cli_stamp" ]]; then
  tmpcli="$prefix/bin/bloody-apps.tmp"
  rm -f "$tmpcli"
  (cd "$src" && BLOOD_CC="$prefix/bin/blood-cc" "$blood_bin" build --release -o "$tmpcli") >&2
  chmod +x "$tmpcli"
  mv "$tmpcli" "$cli"
  printf '%s\n' "$cli_stamp" > "$prefix/bloody-apps.stamp"
fi

printf '%s\n' "$prefix"
