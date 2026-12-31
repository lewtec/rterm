<p align="center">
  <img src="docs/logo.png" width="160" alt="rterm">
</p>

# rterm

A desktop app that supervises detachable terminal sessions. It is not a general local-shell terminal.

Each tab is a **place**: a saved attach target. Click a tab to attach. Sleep drops the local process. The remote herdr, tmux, or screen session keeps running. Wake does not reconnect. Click the tab or choose Reconnect.

![rterm windowed: place tabs in the title bar](docs/screenshot-windowed.png)

![rterm fill-screen: place tabs wrap around the camera](docs/screenshot-fill.png)

## Places

A place is user, routes, backend (`herdr`, `tmux`, or `screen`), and a session name for tmux and screen. One node may be open through several accesses: a Herdr tab, a tmux session `dev`, another `ops`. Each is its own tab, and they share the node's fingerprint, user, and routes. The duplicate key is user + fingerprint + access, so another login on the same machine is another tab, not a duplicate.

A node names one machine and pins its SSH host key fingerprint. It may have several routes: the endpoint you typed, `<name>.local` (mDNS), or a Tailscale MagicDNS name or IP. Routes are the whole truth; the first one is the typed endpoint, and a place with no routes is this machine. Reconnecting tries the route that worked last; when it fails, the pane lists the other ways in and the one you pick becomes the last route. **Reconnect as** in the tab menu lists every endpoint and marks the one in use. **New session** in the same menu, or ⌘N, opens another access to the node you are on; it lists the accesses already open there and suggests a backend that is not in use yet. The first verified route on an unpinned place teaches the fingerprint.

The catalog is `~/Documents/rterm/*.rterm-place`. The app writes it. Edits on disk reload. Use **+ Place** or the Place editor to add one. The endpoint is used verbatim, so an address that needs its own `@` (ShellHub's `namespace.device@cloud.shellhub.io`) keeps it and the user field adds the login in front. rterm never reads or writes `~/.ssh/config`; when the endpoint is an ssh alias, the `ssh` rterm runs resolves it as usual. The SSH host key fingerprint identifies the node; the endpoint is just one way to reach it. rterm connects once, reads the host key, and adds the endpoint to the node that owns that fingerprint, creating a tab only when no node has it yet. The same node reached through another address becomes another endpoint on the existing tabs, not a duplicate. A place from a v1 catalog has no fingerprint yet, so the verified endpoint completes it instead of adding a second tab. Editing a place keeps the full form with route editing, and it edits that tab's access, not the node's identity.

```toml
version = 3

[[place]]
id = "0192F3C1-7A4E-7C3A-9B2D-1F0A2B3C4D5E"
user = "ada"
backend = "herdr"
fingerprint = "SHA256:C8olMcLxERkizT4dlzO1z85UVxdq/COQVR0T3I9IEK8"

[[place.route]]
kind = "direct"
host = "whiterun"
last = true

[[place.route]]
kind = "mdns"
host = "whiterun.local"

[[place.route]]
kind = "tailscale"
host = "whiterun.tailnet.ts.net"
```

There is no `host` field. A v1 or v2 catalog's `host` is read as the first route; the next save writes version 3 without it.

- No routes, `localhost`, or `127.0.0.1` is this machine. No SSH. Label: `you@localhost:herdr`.
- A real host uses `/usr/bin/ssh`. Label: `user@hostname:herdr` or `user@hostname:tmux(foo)`. The hostname is the route in use; a label replaces it, so label `work` shows `user@work:herdr`.

herdr attach uses the binary that owns `herdr.sock` on that machine. PATH `herdr` can be a different version.

Tab dots: grey idle, green alive, red failed. SSH keepalives make a dead path exit.

## Current UI

The Blood port keeps the one-window layout: toolbar, tab strip, terminal pane, place editor, routes panel, new-session dialog, and failure/connecting/idle overlays. Shortcuts cover tab selection, new session, add place, and reconnect. The pane is a PTY-backed `ui.terminal` surface. Catalog reveal and reload are in the toolbar.

Not wired in this port yet: image-only clipboard paste/upload, fill-screen toggle, route discovery from the editor (probe discovery exists in `rterm.probe`), drag-to-reorder tabs (use `‹`/`›`), and the connecting-idle watchdog overlay. The mobile packages are build-checked, not runtime-tested.

## Keyboard

| Shortcut | Action |
| --- | --- |
| ⌘1 … ⌘9 | Select place 1–9 |
| ⌘0 | Select place 10 |
| ⌘N | New session on the selected node |
| ⌘⇧N | Add place |
| ⌘R | Reconnect the selected place |

Tab selection also accepts Ctrl+1 … Ctrl+0 on every platform. On Linux, Super is `⌘`.

One window only. Splits belong to herdr or tmux on the destination.

## Build

The app is written in [Blood](https://github.com/anomalyco/blood) 0.0.28 and uses zig 0.16.0 plus `lucasew/bloody-apps` for the pure-Blood WindowHost backends and the zig-cc self-driver. No Rust toolchain, Apple SDK, or Android SDK is required.

You need [mise](https://mise.jdx.dev/).

```bash
git clone https://github.com/lewtec/rterm.git
cd rterm
mise install
mise run
```

`mise run` prepares the zig/bloody-apps prefix, builds, and launches. `mise run install` fetches the Blood dependencies, prepares the cached compiler prefix, and downloads the Go packager modules. `mise run test` runs the Blood test suite. `mise run ci` checks, lints, tests, builds, checks the DMG packager, and validates GoReleaser.

Useful direct commands:

```bash
mise run check   # blood check rterm.main
mise run lint    # blood lint .
mise run test    # blood test --release .
mise run build   # build/rterm with the zig BLOOD_CC wrapper
```

## Release

The public version is the git tag. `svu` picks the next tag. `package.blood` stays `0.1.0`. Do not commit a version bump.

Same operator API as the other lewtec repos:

1. GitHub → Actions → Autorelease → Run workflow
2. Pick `next`, `patch`, `minor`, or `major`
3. GoReleaser builds the desktop targets with its zig builder through `scripts/goreleaser-blood.sh`, attaches mobile packages and the universal DMG, and publishes the release

The latest tag is `0.4.0`; pick `patch`, `minor`, or `major` according to the change. The release workflow publishes the tag and the GoReleaser artifacts.

Locally: `mise release minor`. A DMG without a GitHub release: `VERSION=0.1.0-dev mise package`.

`mise package` builds a universal (arm64 + x86_64) `rterm.app` and a styled installer DMG. It works on Linux and macOS: the Darwin slices are built by Blood through bloody-apps' pure-Blood AppKit WindowHost and zig, the HFS+ volume, UDIF container, and Finder `.DS_Store` are written by `packaging/dmg` in Go, and the assembled app bundle is ad-hoc signed with a sealed `Info.plist` and `CodeResources` using pure Go, so no Xcode, `hdiutil`, `iconutil`, or `codesign` is needed. The mounted DMG opens a Finder window with `rterm.app` on the left and an Applications drop link on the right. `VERSION=<tag> bash scripts/package-dmg.sh --from-dist` packs slices that GoReleaser already built in `dist/`.

GoReleaser builds Linux amd64/arm64, macOS amd64/arm64, and Windows amd64/arm64 binaries. The `before` hook also builds `artifacts/rterm-<version>-android-arm64.apk` and `artifacts/rterm-<version>-ios-arm64.ipa` with bloody-apps, without an Android or Apple SDK. Android armv7 is not supported because Blood has no `android-armv7` target. The tag is published from the release workflow.

The app icon is one file, `packaging/icon.png`. bloody-apps derives the app icons from it, and `packaging/dmg` derives the ICNS from the same file. No generated image is committed.

The DMG is ad-hoc signed but not notarized. First open: right-click rterm → Open.

macOS 15 and later ask before an app reaches a LAN host or a `.local` name. Allow rterm in System Settings → Privacy & Security → Local Network. The first attach can fail while the prompt is open; attach again after allowing it. Tailscale routes use the VPN interface and do not need that permission.

Design rules live in [SPEC.md](SPEC.md).
