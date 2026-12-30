#!/usr/bin/env perl
# Patch the pinned bloody-apps macOS pure-Blood host before building the CLI.
#
# Blood 0.0.26 has no SDK headers and bloody-apps' embedded mac_ffi.blood host
# lacked two things rterm relies on:
#   * live window resize handling (query the content view bounds and emit EV_RESIZE)
#   * autorelease pools around Objective-C entry points, otherwise every poll and
#     frame leaks autoreleased AppKit objects until the process grows without bound.
#
# The patch is idempotent: a marker comment records that this exact revision is
# already applied.
use strict;
use warnings;

my $path = shift @ARGV // die "usage: patch-mac-host.pl <mac_ffi.blood>\n";
open my $in, '<:raw', $path or die "cannot read $path: $!\n";
my $src = do { local $/; <$in> };
close $in;

my $marker_v1 = "// rterm mac-host patch v1";
my $marker_v2 = "// rterm mac-host patch v2";
my $marker_v3 = "// rterm mac-host patch v3";
my $marker_v4 = "// rterm mac-host patch v4";
if (index($src, $marker_v4) >= 0) {
    exit 0;
}

sub replace_once {
    my ($old, $new, $label) = @_;
    my $first = index($src, $old);
    die "patch-mac-host: anchor not found: $label\n" if $first < 0;
    my $second = index($src, $old, $first + length($old));
    die "patch-mac-host: anchor is ambiguous: $label\n" if $second >= 0;
    substr($src, $first, length($old)) = $new;
}

if (index($src, $marker_v1) < 0 && index($src, $marker_v2) < 0 && index($src, $marker_v3) < 0 && index($src, $marker_v4) < 0) {

replace_once(<<'OLD', <<'NEW', 'marker_v1_placeholder_removed');
namespace bloody_mac_ffi

// Pure-Blood macOS WindowHost backend: no C/Objective-C host sources and no SDK headers.
OLD
namespace bloody_mac_ffi

// rterm mac-host patch v1: autorelease pools, live resize (KVC bounds) and EV_RESIZE.
// Pure-Blood macOS WindowHost backend: no C/Objective-C host sources and no SDK headers.
NEW

replace_once(<<'OLD', <<'NEW', 'CLib autorelease pool');
    fn get_class(name: std.ffi.CStr) -> ObjcId = "objc_getClass";
    fn clock_gettime_nsec_np(clk: u32) -> u64 = "clock_gettime_nsec_np";
}
OLD
    fn get_class(name: std.ffi.CStr) -> ObjcId = "objc_getClass";
    fn clock_gettime_nsec_np(clk: u32) -> u64 = "clock_gettime_nsec_np";
    fn autorelease_pool_push() -> std.ffi.Ptr<()> = "objc_autoreleasePoolPush";
    fn autorelease_pool_pop(token: std.ffi.Ptr<()>) = "objc_autoreleasePoolPop";
}
NEW

replace_once(<<'OLD', <<'NEW', 'RenderState scratch fields');
    pub color_scratch: u64 = 0u64
    pub keys_scratch: u64 = 0u64
    pub vals_scratch: u64 = 0u64
    pub f_msg: u64 = 0u64
OLD
    pub color_scratch: u64 = 0u64
    pub keys_scratch: u64 = 0u64
    pub vals_scratch: u64 = 0u64
    pub bounds_scratch: u64 = 0u64
    pub f_msg: u64 = 0u64
NEW

replace_once(<<'OLD', <<'NEW', 'RenderState bounds selectors');
    pub sel_utf8_string: u64 = 0u64
    pub key_font_attr: u64 = 0u64
OLD
    pub sel_utf8_string: u64 = 0u64
    pub sel_value_key: u64 = 0u64
    pub sel_get_value: u64 = 0u64
    pub key_font_attr: u64 = 0u64
NEW

replace_once(<<'OLD', <<'NEW', 'MacGfx indirects');
    @indirect fn msg_point_0(fp: u64, recv: std.ffi.Ptr<()>, sel: std.ffi.Ptr<()>) -> NsPoint;
}
OLD
    @indirect fn msg_point_0(fp: u64, recv: std.ffi.Ptr<()>, sel: std.ffi.Ptr<()>) -> NsPoint;
    @indirect fn msg_obj_1(fp: u64, recv: std.ffi.Ptr<()>, sel: std.ffi.Ptr<()>, a: std.ffi.Ptr<()>) -> Option<std.ffi.Ptr<()>>;
    @indirect fn msg_value_get(fp: u64, recv: std.ffi.Ptr<()>, sel: std.ffi.Ptr<()>, out: std.ffi.MutPtr<()>, size: std.ffi.CULong);
}
NEW

replace_once(<<'OLD', <<'NEW', 'create_render selectors');
    rs.sel_utf8_string = sel_tok(std.ffi.cstr_static("UTF8String"))
    rs.key_font_attr = dlsym_var_u64(lib_ct, std.ffi.cstr_static("kCTFontAttributeName"))
OLD
    rs.sel_utf8_string = sel_tok(std.ffi.cstr_static("UTF8String"))
    rs.sel_value_key = sel_tok(std.ffi.cstr_static("valueForKey:"))
    rs.sel_get_value = sel_tok(std.ffi.cstr_static("getValue:size:"))
    rs.key_font_attr = dlsym_var_u64(lib_ct, std.ffi.cstr_static("kCTFontAttributeName"))
NEW

replace_once(<<'OLD', <<'NEW', 'create_render bounds scratch');
    let color_scratch = cmalloc(32u64)
    let keys_scratch = cmalloc(16u64)
    let vals_scratch = cmalloc(16u64)
    if color_scratch.raw() == 0u64 || keys_scratch.raw() == 0u64 || vals_scratch.raw() == 0u64 {
        return rs
    }
    rs.color_scratch = color_scratch.raw()
    rs.keys_scratch = keys_scratch.raw()
    rs.vals_scratch = vals_scratch.raw()
OLD
    let color_scratch = cmalloc(32u64)
    let keys_scratch = cmalloc(16u64)
    let vals_scratch = cmalloc(16u64)
    let bounds_scratch = cmalloc(32u64)
    if color_scratch.raw() == 0u64 || keys_scratch.raw() == 0u64 || vals_scratch.raw() == 0u64 || bounds_scratch.raw() == 0u64 {
        return rs
    }
    rs.color_scratch = color_scratch.raw()
    rs.keys_scratch = keys_scratch.raw()
    rs.vals_scratch = vals_scratch.raw()
    rs.bounds_scratch = bounds_scratch.raw()
NEW

replace_once(<<'OLD', <<'NEW', 'destroy_render bounds scratch');
    free_raw(rs.color_scratch)
    free_raw(rs.keys_scratch)
    free_raw(rs.vals_scratch)
    let p: std.ffi.MutPtr<u8> = std.ffi.MutPtr.from_raw(render)
OLD
    free_raw(rs.color_scratch)
    free_raw(rs.keys_scratch)
    free_raw(rs.vals_scratch)
    free_raw(rs.bounds_scratch)
    let p: std.ffi.MutPtr<u8> = std.ffi.MutPtr.from_raw(render)
NEW

replace_once(<<'OLD', <<'NEW', 'open pool');
    provide { std.mem.Arena, CLib, AppKit, RawObjc, MacGfx } {
        let _ = kind
        let _ = dlopen_tok(std.ffi.cstr_static("/System/Library/Frameworks/AppKit.framework/AppKit"), 2i32)
OLD
    provide { std.mem.Arena, CLib, AppKit, RawObjc, MacGfx } {
        let _ = kind
        let pool = CLib.autorelease_pool_push()
        defer CLib.autorelease_pool_pop(pool)
        let _ = dlopen_tok(std.ffi.cstr_static("/System/Library/Frameworks/AppKit.framework/AppKit"), 2i32)
NEW

replace_once(<<'OLD', <<'NEW', 'close_win pool');
    provide { CLib, AppKit, MacGfx } {
        if host == 0u64 { return 0u64 }
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        if st.closed == 0u32 {
OLD
    provide { CLib, AppKit, MacGfx } {
        if host == 0u64 { return 0u64 }
        let pool = CLib.autorelease_pool_push()
        defer CLib.autorelease_pool_pop(pool)
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        if st.closed == 0u32 {
NEW

replace_once(<<'OLD', <<'NEW', 'set_visible pool');
pub fn set_visible(host: u64, visible: u64) -> u64 {
    provide { std.Unsafe, AppKit } {
        if host == 0u64 { return 0u64 }
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
OLD
pub fn set_visible(host: u64, visible: u64) -> u64 {
    provide { std.Unsafe, AppKit, CLib } {
        if host == 0u64 { return 0u64 }
        let pool = CLib.autorelease_pool_push()
        defer CLib.autorelease_pool_pop(pool)
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
NEW

replace_once(<<'OLD', <<'NEW', 'set_title_win pool');
    provide { std.Unsafe, std.mem.Arena, CLib, AppKit } {
        if host == 0u64 { return 0u64 }
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        let tc = std.ffi.CStr.from_bytes(title) catch { std.Malformed { .. } => std.ffi.cstr_static("App") }
OLD
    provide { std.Unsafe, std.mem.Arena, CLib, AppKit } {
        if host == 0u64 { return 0u64 }
        let pool = CLib.autorelease_pool_push()
        defer CLib.autorelease_pool_pop(pool)
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        let tc = std.ffi.CStr.from_bytes(title) catch { std.Malformed { .. } => std.ffi.cstr_static("App") }
NEW

replace_once(<<'OLD', <<'NEW', 'set_logical_size pool');
    provide { CLib, RawObjc } {
        if host == 0u64 { return }
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
OLD
    provide { CLib, RawObjc } {
        if host == 0u64 { return }
        let pool = CLib.autorelease_pool_push()
        defer CLib.autorelease_pool_pop(pool)
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
NEW

replace_once(<<'OLD', <<'NEW', 'view_bounds_size helper and pump pool');
fn pump_events(host: u64) -> u64 needs { std.Unsafe, std.mem.Arena, CLib, AppKit, MacGfx } {
    {
        if host == 0u64 { return 0u64 }
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        let app = AppKit.shared_app(CLib.get_class(std.ffi.cstr_static("NSApplication")))
OLD
fn view_bounds_size(rs: RenderState, view: u64) -> NsSize needs { std.Unsafe, CLib, AppKit, MacGfx } {
    let zero = NsSize { w: 0.0, h: 0.0 }
    if view == 0u64 || rs.f_msg == 0u64 || rs.sel_value_key == 0u64 || rs.sel_get_value == 0u64 || rs.bounds_scratch == 0u64 {
        return zero
    }
    let key = AppKit.nsstring(CLib.get_class(std.ffi.cstr_static("NSString")), std.ffi.cstr_static("bounds"))
    if key.raw == 0u64 { return zero }
    let val = opt_p(MacGfx.msg_obj_1(rs.f_msg, pv(view), pv(rs.sel_value_key), pv(key.raw)))
    if val == 0u64 { return zero }
    MacGfx.msg_value_get(rs.f_msg, pv(val), pv(rs.sel_get_value), m_at<()>(rs.bounds_scratch), std.ffi.CULong.from_u64(32u64))
    let rect = m_at<NsRect>(rs.bounds_scratch).read()
    NsSize { w: rect.w, h: rect.h }
}

fn pump_events(host: u64) -> u64 needs { std.Unsafe, std.mem.Arena, CLib, AppKit, MacGfx } {
    {
        if host == 0u64 { return 0u64 }
        let pool = CLib.autorelease_pool_push()
        defer CLib.autorelease_pool_pop(pool)
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        let app = AppKit.shared_app(CLib.get_class(std.ffi.cstr_static("NSApplication")))
NEW

replace_once(<<'OLD', <<'NEW', 'pump_events resize handling');
            AppKit.send_event(app, ev)
        }
        AppKit.update_windows(app)
        sp.write(st)
        total
OLD
            AppKit.send_event(app, ev)
        }
        AppKit.update_windows(app)
        if st.render != 0u64 && st.events_len < 8u32 {
            let old_rs = read_render(st.render)
            let bounds = view_bounds_size(old_rs, st.view.raw)
            let nw = if bounds.w > 0.5 { (bounds.w + 0.5).to_u64() } else { 0u64 }
            let nh = if bounds.h > 0.5 { (bounds.h + 0.5).to_u64() } else { 0u64 }
            if nw > 0u64 && nh > 0u64 && (nw != old_rs.w || nh != old_rs.h) {
                let next_render = init_render(st.view.raw, nw, nh)
                if next_render != 0u64 {
                    let next_rs = read_render(next_render)
                    if next_rs.ctx != 0u64 {
                        destroy_render(st.render)
                        st.render = next_render
                        st.width = nw.to_f64()
                        st.height = nh.to_f64()
                        st.events[st.events_len.to_u64()] = HostEvent { kind: 2u32, mods: 0u32, a: (nw * 16u64).to_i32(), b: (nh * 16u64).to_i32(), t_ns: CLib.clock_gettime_nsec_np(6u32) }
                        st.events_len += 1u32
                        total += 1u64
                    } else {
                        destroy_render(next_render)
                    }
                }
            }
        }
        sp.write(st)
        total
NEW

replace_once(<<'OLD', <<'NEW', 'present_frame pool');
    provide { MacGfx, CLib } {
        if host == 0u64 { return 0u64 }
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        if st.render == 0u64 { return 0u64 }
OLD
    provide { MacGfx, CLib } {
        let pool = CLib.autorelease_pool_push()
        defer CLib.autorelease_pool_pop(pool)
        if host == 0u64 { return 0u64 }
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        if st.render == 0u64 { return 0u64 }
NEW

replace_once(<<'OLD', <<'NEW', 'measure_text pool');
    provide { std.Unsafe } {
    provide { MacGfx, CLib } {
        if host != 0u64 {
            let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
            let st = sp.read()
            if st.render != 0u64 {
                let rs = read_render(st.render)
                let w = render_measure(rs, text, size_pt, weight)
OLD
    provide { std.Unsafe } {
    provide { MacGfx, CLib } {
        let pool = CLib.autorelease_pool_push()
        defer CLib.autorelease_pool_pop(pool)
        if host != 0u64 {
            let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
            let st = sp.read()
            if st.render != 0u64 {
                let rs = read_render(st.render)
                let w = render_measure(rs, text, size_pt, weight)
NEW

replace_once(<<'OLD', <<'NEW', 'font_metrics pool');
    provide { std.Unsafe } {
    provide { MacGfx, CLib } {
        if host != 0u64 {
            let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
            let st = sp.read()
            if st.render != 0u64 {
                let rs = read_render(st.render)
                let n = render_font_metrics(rs, size_pt, face, mut out)
OLD
    provide { std.Unsafe } {
    provide { MacGfx, CLib } {
        let pool = CLib.autorelease_pool_push()
        defer CLib.autorelease_pool_pop(pool)
        if host != 0u64 {
            let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
            let st = sp.read()
            if st.render != 0u64 {
                let rs = read_render(st.render)
                let n = render_font_metrics(rs, size_pt, face, mut out)
NEW

replace_once(<<'OLD', <<'NEW', 'tbd pool push');
    symbols: [ _OBJC_EHTYPE_id, _objc_msgSend, _objc_getClass, _sel_registerName, _objc_autoreleasePoolPop, _objc_begin_catch, _objc_end_catch, _objc_release, _objc_retain ]
OLD
    symbols: [ _OBJC_EHTYPE_id, _objc_msgSend, _objc_getClass, _sel_registerName, _objc_autoreleasePoolPush, _objc_autoreleasePoolPop, _objc_begin_catch, _objc_end_catch, _objc_release, _objc_retain ]
NEW

}

# v2: resolve Command/Ctrl chords from charactersIgnoringModifiers so shortcuts
# like Cmd+1 or Ctrl+2 survive modifier-translated characters.
if (index($src, $marker_v2) < 0 && index($src, $marker_v3) < 0 && index($src, $marker_v4) < 0) {

replace_once(<<'OLD', <<'NEW', 'v2 marker');
// rterm mac-host patch v1: autorelease pools, live resize (KVC bounds) and EV_RESIZE.
OLD
// rterm mac-host patch v2: autorelease pools, live resize, chord text and EV_RESIZE.
NEW

replace_once(<<'OLD', <<'NEW', 'event_text_scalar chord selector');
fn event_text_scalar(host: u64, ev: u64) -> u32 needs { std.Unsafe, MacGfx, CLib } {
    if host == 0u64 { return 0u32 }
    let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
    let st = sp.read()
    if st.render == 0u64 { return 0u32 }
    let rs = read_render(st.render)
    if rs.f_msg == 0u64 || rs.sel_characters == 0u64 || rs.sel_utf8_string == 0u64 { return 0u32 }
    let ns = opt_p(MacGfx.msg_u64_0(rs.f_msg, pv(ev), pv(rs.sel_characters)))
OLD
fn event_text_scalar(host: u64, ev: u64) -> u32 needs { std.Unsafe, MacGfx, CLib, AppKit } {
    if host == 0u64 { return 0u32 }
    let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
    let st = sp.read()
    if st.render == 0u64 { return 0u32 }
    let rs = read_render(st.render)
    if rs.f_msg == 0u64 || rs.sel_characters == 0u64 || rs.sel_utf8_string == 0u64 { return 0u32 }
    let raw_flags = AppKit.ev_mods(ObjcId { raw: ev })
    let chord = ((raw_flags >> 20u64) & 1u64) != 0u64 || ((raw_flags >> 18u64) & 1u64) != 0u64
    let chars_sel = if chord {
        sel_tok(std.ffi.cstr_static("charactersIgnoringModifiers"))
    } else {
        rs.sel_characters
    }
    let ns = opt_p(MacGfx.msg_u64_0(rs.f_msg, pv(ev), pv(chars_sel)))
NEW

}

# v3: do not hand already-translated key events to AppKit, which beeps for
# unhandled Return/Enter keyDowns in the key window.
if (index($src, $marker_v3) < 0 && index($src, $marker_v4) < 0) {

replace_once(<<'OLD', <<'NEW', 'v3 marker');
// rterm mac-host patch v2: autorelease pools, live resize, chord text and EV_RESIZE.
OLD
// rterm mac-host patch v3: autorelease pools, live resize, chord text, key beep fix and EV_RESIZE.
NEW

replace_once(<<'OLD', <<'NEW', 'skip AppKit send_event for key events');
            AppKit.send_event(app, ev)
        }
        AppKit.update_windows(app)
OLD
            if !(t == 10u64 || t == 11u64) {
                AppKit.send_event(app, ev)
            }
        }
        AppKit.update_windows(app)
NEW

}

# v4: emit EV_QUIT when the user closes the last window so the process exits.
replace_once(<<'OLD', <<'NEW', 'v4 marker');
// rterm mac-host patch v3: autorelease pools, live resize, chord text, key beep fix and EV_RESIZE.
OLD
// rterm mac-host patch v4: autorelease pools, live resize, chord text, no key beep, close quits.
NEW

replace_once(<<'OLD', <<'NEW', 'AppKit window visibility selectors');
    @objc("close") fn close(win: ObjcId);
OLD
    @objc("close") fn close(win: ObjcId);
    @objc("isVisible") fn win_visible(win: ObjcId) -> u64;
    @objc("isMiniaturized") fn win_minimized(win: ObjcId) -> u64;
    @objc("isHidden") fn app_hidden(app: ObjcId) -> u64;
NEW

replace_once(<<'OLD', <<'NEW', 'window close EV_QUIT');
        AppKit.update_windows(app)
        if st.render != 0u64 && st.events_len < 8u32 {
OLD
        AppKit.update_windows(app)
        if st.closed == 0u32 {
            let visible = AppKit.win_visible(st.window) & 1u64
            let minimized = AppKit.win_minimized(st.window) & 1u64
            let hidden = AppKit.app_hidden(app) & 1u64
            if visible == 0u64 && minimized == 0u64 && hidden == 0u64 {
                st.closed = 1u32
                if st.events_len < 8u32 {
                    st.events[st.events_len.to_u64()] = HostEvent { kind: 10u32, mods: 0u32, a: 0i32, b: 0i32, t_ns: CLib.clock_gettime_nsec_np(6u32) }
                    st.events_len += 1u32
                    total += 1u64
                }
            }
        }
        if st.render != 0u64 && st.events_len < 8u32 {
NEW

open my $out, '>:raw', $path or die "cannot write $path: $!\n";
print {$out} $src;
close $out;
