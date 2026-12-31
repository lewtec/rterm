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
my $marker_v5 = "// rterm mac-host patch v5";
my $marker_v6 = "// rterm mac-host patch v6";
my $marker_v7 = "// rterm mac-host patch v7";
my $marker_v8 = "// rterm mac-host patch v8";
my $marker_v9 = "// rterm mac-host patch v9";
my $marker_v10 = "// rterm mac-host patch v10";
my $marker_v11 = "// rterm mac-host patch v11";
my $marker_v12 = "// rterm mac-host patch v12";
my $marker_v13 = "// rterm mac-host patch v13";
my $marker_v14 = "// rterm mac-host patch v14";
my $marker_v15 = "// rterm mac-host patch v15";
my $marker_v16 = "// rterm mac-host patch v16";
my $marker_v17 = "// rterm mac-host patch v17";
my $marker_v18 = "// rterm mac-host patch v18";
my $marker_v19 = "// rterm mac-host patch v19";
my $marker_v20 = "// rterm mac-host patch v20";
my $marker_v21 = "// rterm mac-host patch v21";
my $marker_v22 = "// rterm mac-host patch v22";
my $marker_v23 = "// rterm mac-host patch v23";
my $marker_v24 = "// rterm mac-host patch v24";
my $marker_v25 = "// rterm mac-host patch v25";
my $marker_v26 = "// rterm mac-host patch v26";
my $marker_v27 = "// rterm mac-host patch v27";
my $marker_v28 = "// rterm mac-host patch v28";
my $marker_v29 = "// rterm mac-host patch v29";
my $marker_v30 = "// rterm mac-host patch v30";
my $marker_v31 = "// rterm mac-host patch v31";
my $marker_v32 = "// rterm mac-host patch v32";
my $marker_v33 = "// rterm mac-host patch v33";
if (index($src, $marker_v33) >= 0) {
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

if (index($src, $marker_v1) < 0 && index($src, $marker_v2) < 0 && index($src, $marker_v3) < 0 && index($src, $marker_v4) < 0 && index($src, $marker_v5) < 0 && index($src, $marker_v6) < 0 && index($src, $marker_v7) < 0 && index($src, $marker_v8) < 0 && index($src, $marker_v9) < 0 && index($src, $marker_v10) < 0 && index($src, $marker_v11) < 0 && index($src, $marker_v12) < 0 && index($src, $marker_v13) < 0 && index($src, $marker_v14) < 0 && index($src, $marker_v15) < 0 && index($src, $marker_v16) < 0 && index($src, $marker_v17) < 0 && index($src, $marker_v18) < 0 && index($src, $marker_v19) < 0 && index($src, $marker_v20) < 0 && index($src, $marker_v21) < 0 && index($src, $marker_v22) < 0 && index($src, $marker_v23) < 0 && index($src, $marker_v24) < 0 && index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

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
if (index($src, $marker_v2) < 0 && index($src, $marker_v3) < 0 && index($src, $marker_v4) < 0 && index($src, $marker_v5) < 0 && index($src, $marker_v6) < 0 && index($src, $marker_v7) < 0 && index($src, $marker_v8) < 0 && index($src, $marker_v9) < 0 && index($src, $marker_v10) < 0 && index($src, $marker_v11) < 0 && index($src, $marker_v12) < 0 && index($src, $marker_v13) < 0 && index($src, $marker_v14) < 0 && index($src, $marker_v15) < 0 && index($src, $marker_v16) < 0 && index($src, $marker_v17) < 0 && index($src, $marker_v18) < 0 && index($src, $marker_v19) < 0 && index($src, $marker_v20) < 0 && index($src, $marker_v21) < 0 && index($src, $marker_v22) < 0 && index($src, $marker_v23) < 0 && index($src, $marker_v24) < 0 && index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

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
if (index($src, $marker_v3) < 0 && index($src, $marker_v4) < 0 && index($src, $marker_v5) < 0 && index($src, $marker_v6) < 0 && index($src, $marker_v7) < 0 && index($src, $marker_v8) < 0 && index($src, $marker_v9) < 0 && index($src, $marker_v10) < 0 && index($src, $marker_v11) < 0 && index($src, $marker_v12) < 0 && index($src, $marker_v13) < 0 && index($src, $marker_v14) < 0 && index($src, $marker_v15) < 0 && index($src, $marker_v16) < 0 && index($src, $marker_v17) < 0 && index($src, $marker_v18) < 0 && index($src, $marker_v19) < 0 && index($src, $marker_v20) < 0 && index($src, $marker_v21) < 0 && index($src, $marker_v22) < 0 && index($src, $marker_v23) < 0 && index($src, $marker_v24) < 0 && index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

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

if (index($src, $marker_v4) < 0 && index($src, $marker_v5) < 0 && index($src, $marker_v6) < 0 && index($src, $marker_v7) < 0 && index($src, $marker_v8) < 0 && index($src, $marker_v9) < 0 && index($src, $marker_v10) < 0 && index($src, $marker_v11) < 0 && index($src, $marker_v12) < 0 && index($src, $marker_v13) < 0 && index($src, $marker_v14) < 0 && index($src, $marker_v15) < 0 && index($src, $marker_v16) < 0 && index($src, $marker_v17) < 0 && index($src, $marker_v18) < 0 && index($src, $marker_v19) < 0 && index($src, $marker_v20) < 0 && index($src, $marker_v21) < 0 && index($src, $marker_v22) < 0 && index($src, $marker_v23) < 0 && index($src, $marker_v24) < 0 && index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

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

}

if (index($src, $marker_v5) < 0 && index($src, $marker_v6) < 0 && index($src, $marker_v7) < 0 && index($src, $marker_v8) < 0 && index($src, $marker_v9) < 0 && index($src, $marker_v10) < 0 && index($src, $marker_v11) < 0 && index($src, $marker_v12) < 0 && index($src, $marker_v13) < 0 && index($src, $marker_v14) < 0 && index($src, $marker_v15) < 0 && index($src, $marker_v16) < 0 && index($src, $marker_v17) < 0 && index($src, $marker_v18) < 0 && index($src, $marker_v19) < 0 && index($src, $marker_v20) < 0 && index($src, $marker_v21) < 0 && index($src, $marker_v22) < 0 && index($src, $marker_v23) < 0 && index($src, $marker_v24) < 0 && index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

# v5: render uploaded RGBA images (real app icon) through CoreGraphics.
replace_once(<<'OLDV5', <<'NEWV5', 'v5 marker');
// rterm mac-host patch v4: autorelease pools, live resize, chord text, no key beep, close quits.
OLDV5
// rterm mac-host patch v5: autorelease pools, live resize, chord text, images and close quit.
NEWV5

replace_once(<<'OLDV5', <<'NEWV5', 'HostState image fields');
    pub events_len: u32,
    pub render: u64,
    pub events: [HostEvent; 8],
OLDV5
    pub events_len: u32,
    pub render: u64,
    pub img_id: u64,
    pub img_data: u64,
    pub img_w: u64,
    pub img_h: u64,
    pub events: [HostEvent; 8],
NEWV5

replace_once(<<'OLDV5', <<'NEWV5', 'RenderState image fields');
    pub cg_text_pos: u64 = 0u64
OLDV5
    pub cg_text_pos: u64 = 0u64
    pub cg_data_provider: u64 = 0u64
    pub cg_image_create: u64 = 0u64
    pub cg_draw_image: u64 = 0u64
    pub cg_set_alpha: u64 = 0u64
    pub cg_set_interp: u64 = 0u64
NEWV5

replace_once(<<'OLDV5', <<'NEWV5', 'MacGfx image indirects');
    @indirect fn msg_value_get(fp: u64, recv: std.ffi.Ptr<()>, sel: std.ffi.Ptr<()>, out: std.ffi.MutPtr<()>, size: std.ffi.CULong);
}
OLDV5
    @indirect fn msg_value_get(fp: u64, recv: std.ffi.Ptr<()>, sel: std.ffi.Ptr<()>, out: std.ffi.MutPtr<()>, size: std.ffi.CULong);
    @indirect fn data_provider(fp: u64, info: Option<std.ffi.Ptr<()>>, data: std.ffi.Ptr<u8>, size: std.ffi.CSize, release: Option<std.ffi.Ptr<()>>) -> Option<std.ffi.Ptr<()>>;
    @indirect fn image_create(fp: u64, w: std.ffi.CSize, h: std.ffi.CSize, bpc: std.ffi.CSize, bpp: std.ffi.CSize, bpr: std.ffi.CSize, space: std.ffi.Ptr<()>, bitmap_info: u32, provider: std.ffi.Ptr<()>, decode: Option<std.ffi.Ptr<()>>, interpolate: u32, intent: u32) -> Option<std.ffi.Ptr<()>>;
    @indirect fn draw_image(fp: u64, ctx: std.ffi.Ptr<()>, move rect: NsRect, image: std.ffi.Ptr<()>);
    @indirect fn set_alpha(fp: u64, ctx: std.ffi.Ptr<()>, a: f64);
    @indirect fn set_interp(fp: u64, ctx: std.ffi.Ptr<()>, quality: u32);
}
NEWV5

replace_once(<<'OLDV5', <<'NEWV5', 'create_render image symbols');
    rs.cg_text_pos = dlsym_tok(lib_cg, std.ffi.cstr_static("CGContextSetTextPosition"))
OLDV5
    rs.cg_text_pos = dlsym_tok(lib_cg, std.ffi.cstr_static("CGContextSetTextPosition"))
    rs.cg_data_provider = dlsym_tok(lib_cg, std.ffi.cstr_static("CGDataProviderCreateWithData"))
    rs.cg_image_create = dlsym_tok(lib_cg, std.ffi.cstr_static("CGImageCreate"))
    rs.cg_draw_image = dlsym_tok(lib_cg, std.ffi.cstr_static("CGContextDrawImage"))
    rs.cg_set_alpha = dlsym_tok(lib_cg, std.ffi.cstr_static("CGContextSetAlpha"))
    rs.cg_set_interp = dlsym_tok(lib_cg, std.ffi.cstr_static("CGContextSetInterpolationQuality"))
NEWV5

replace_once(<<'OLDV5', <<'NEWV5', 'make_state image init');
        events_len: 0u32
        render: 0u64
        events: [zero, zero, zero, zero, zero, zero, zero, zero]
OLDV5
        events_len: 0u32
        render: 0u64
        img_id: 0u64
        img_data: 0u64
        img_w: 0u64
        img_h: 0u64
        events: [zero, zero, zero, zero, zero, zero, zero, zero]
NEWV5

replace_once(<<'OLDV5', <<'NEWV5', 'insert draw_image_mac');
fn present_render(rs: RenderState, quads: [QuadInst], runs: [TextRun], text_bytes: [u8], clips: [ClipRect]) needs { MacGfx, CLib, std.Unsafe } {
    if rs.ctx == 0u64 { return }
OLDV5
fn draw_image_mac(rs: RenderState, b: [u8], clips: [ClipRect], clip_count: u64, img_id: u64, img_data: u64, img_w: u64, img_h: u64) needs { MacGfx, std.Unsafe } {
    let rx = b_f32(b, 0u64).to_f64()
    let ry = b_f32(b, 4u64).to_f64()
    let rw = b_f32(b, 8u64).to_f64()
    let rh = b_f32(b, 12u64).to_f64()
    if !(rw > 0.5) || !(rh > 0.5) { return }
    let iid = b_u32(b, 56u64).to_u64()
    if img_id == 0u64 || iid != img_id || img_data == 0u64 || img_w == 0u64 || img_h == 0u64 { return }
    if rs.space == 0u64 || rs.cg_data_provider == 0u64 || rs.cg_image_create == 0u64 || rs.cg_draw_image == 0u64 { return }
    let flags = b_u32(b, 60u64)
    let has_clip = false
    let clx = 0.0
    let cly = 0.0
    let clw = 0.0
    let clh = 0.0
    let cr0 = 0.0f32
    let cr1 = 0.0f32
    let cr2 = 0.0f32
    let cr3 = 0.0f32
    if (flags & 32u32) != 0u32 {
        let ci = (flags >> 16u32).to_u64()
        if ci >= clip_count { return }
        let cb = clips[ci].b
        let x = b_f32(cb, 0u64)
        let y = b_f32(cb, 4u64)
        let w = b_f32(cb, 8u64)
        let h = b_f32(cb, 12u64)
        if x != 0.0f32 || y != 0.0f32 || w != 0.0f32 || h != 0.0f32 {
            if !(w > 0.0f32) || !(h > 0.0f32) { return }
            has_clip = true
            clx = x.to_f64()
            cly = y.to_f64()
            clw = w.to_f64()
            clh = h.to_f64()
            cr0 = b_f32(cb, 16u64)
            cr1 = b_f32(cb, 20u64)
            cr2 = b_f32(cb, 24u64)
            cr3 = b_f32(cb, 28u64)
        }
    } else {
        let c0 = b_f32(b, 16u64)
        let c1 = b_f32(b, 20u64)
        let c2 = b_f32(b, 24u64)
        let c3 = b_f32(b, 28u64)
        if c0 != 0.0f32 || c1 != 0.0f32 || c2 != 0.0f32 || c3 != 0.0f32 {
            if !(c2 > 0.0f32) || !(c3 > 0.0f32) { return }
            has_clip = true
            clx = c0.to_f64()
            cly = c1.to_f64()
            clw = c2.to_f64()
            clh = c3.to_f64()
        }
    }
    let size_bytes = img_w * img_h * 4u64
    let provider = opt_p(MacGfx.data_provider(rs.cg_data_provider, p_at<()>(0u64), p_at<u8>(img_data), std.ffi.CSize.from_u64(size_bytes), p_at<()>(0u64)))
    if provider == 0u64 { return }
    let cgimg = opt_p(MacGfx.image_create(rs.cg_image_create, std.ffi.CSize.from_u64(img_w), std.ffi.CSize.from_u64(img_h), std.ffi.CSize.from_u64(8u64), std.ffi.CSize.from_u64(32u64), std.ffi.CSize.from_u64(img_w * 4u64), pv(rs.space), 1u32 | (4u32 << 12u32), pv(provider), p_at<()>(0u64), 0u32, 0u32))
    if cgimg == 0u64 {
        MacGfx.cf_release(rs.cf_release, pv(provider))
        return
    }
    MacGfx.save_gstate(rs.cg_save, pv(rs.ctx))
    if has_clip { apply_clip(rs, clx, cly, clw, clh, cr0, cr1, cr2, cr3) }
    let y_bottom = rs.h.to_f64() - (ry + rh)
    MacGfx.draw_image(rs.cg_draw_image, pv(rs.ctx), NsRect { x: rx, y: y_bottom, w: rw, h: rh }, pv(cgimg))
    MacGfx.restore_gstate(rs.cg_restore, pv(rs.ctx))
    MacGfx.cf_release(rs.cf_release, pv(cgimg))
    MacGfx.cf_release(rs.cf_release, pv(provider))
}

fn present_render(rs: RenderState, quads: [QuadInst], runs: [TextRun], text_bytes: [u8], clips: [ClipRect]) needs { MacGfx, CLib, std.Unsafe } {
    if rs.ctx == 0u64 { return }
NEWV5

replace_once(<<'OLDV5', <<'NEWV5', 'image upload and release');
@c_fn("blood_ui_image")
pub fn image(host: u64, id: u64, rgba: [u8], w: u64, h: u64) -> u64 { let _ = (host, rgba, w, h); id }
@c_fn("blood_ui_image_release")
pub fn release_image(host: u64, id: u64) -> u64 { let _ = (host, id); 0u64 }
OLDV5
@c_fn("blood_ui_image")
pub fn image(host: u64, id: u64, rgba: [u8], w: u64, h: u64) -> u64 {
    provide { std.Unsafe, CLib } {
        if host == 0u64 || w == 0u64 || h == 0u64 || w > 8192u64 || h > 8192u64 { return id }
        let need = w * h * 4u64
        if rgba.len < need { return id }
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        if st.img_data != 0u64 { free_raw(st.img_data) }
        let data = cmalloc(need)
        if data.raw() == 0u64 { st.img_data = 0u64; st.img_id = 0u64; sp.write(st); return 0u64 }
        let i = 0u64
        while i < w * h {
            let o = i * 4u64
            let r = rgba[o].to_u32()
            let g = rgba[o + 1u64].to_u32()
            let b = rgba[o + 2u64].to_u32()
            let a = rgba[o + 3u64].to_u32()
            data.write_at(o, ((r * a + 127u32) / 255u32).to_u8())
            data.write_at(o + 1u64, ((g * a + 127u32) / 255u32).to_u8())
            data.write_at(o + 2u64, ((b * a + 127u32) / 255u32).to_u8())
            data.write_at(o + 3u64, a.to_u8())
            i += 1u64
        }
        let use_id = if id == 0u64 { 1u64 } else { id }
        st.img_id = use_id
        st.img_data = data.raw()
        st.img_w = w
        st.img_h = h
        sp.write(st)
        use_id
    }
}
@c_fn("blood_ui_image_release")
pub fn release_image(host: u64, id: u64) -> u64 {
    provide { std.Unsafe, CLib } {
        if host == 0u64 { return 0u64 }
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        if st.img_id == id && st.img_data != 0u64 {
            free_raw(st.img_data)
            st.img_data = 0u64
            st.img_id = 0u64
            sp.write(st)
            return 1u64
        }
        0u64
    }
}
NEWV5

}

if (index($src, $marker_v6) < 0 && index($src, $marker_v7) < 0 && index($src, $marker_v8) < 0 && index($src, $marker_v9) < 0 && index($src, $marker_v10) < 0 && index($src, $marker_v11) < 0 && index($src, $marker_v12) < 0 && index($src, $marker_v13) < 0 && index($src, $marker_v14) < 0 && index($src, $marker_v15) < 0 && index($src, $marker_v16) < 0 && index($src, $marker_v17) < 0 && index($src, $marker_v18) < 0 && index($src, $marker_v19) < 0 && index($src, $marker_v20) < 0 && index($src, $marker_v21) < 0 && index($src, $marker_v22) < 0 && index($src, $marker_v23) < 0 && index($src, $marker_v24) < 0 && index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

# v6: two-layer rendering (base then overlay), draw bands, and frosted backdrop blur.
replace_once(<<'OLDV6', <<'NEWV6', 'v6 marker');
// rterm mac-host patch v5: autorelease pools, live resize, chord text, images and close quit.
OLDV6
// rterm mac-host patch v6: autorelease pools, live resize, chords, images, layers, frosted blur.
NEWV6

replace_once(<<'OLDV6', <<'NEWV6', 'v6 helpers');
fn draw_image_mac(rs: RenderState, b: [u8], clips: [ClipRect], clip_count: u64, img_id: u64, img_data: u64, img_w: u64, img_h: u64) needs { MacGfx, std.Unsafe } {
OLDV6
fn prim_layer_quad(b: [u8]) -> u64 {
    if (b_u32(b, 36u64) & 4u32) != 0u32 { 1u64 } else { 0u64 }
}
fn prim_band_quad(b: [u8]) -> u64 {
    ((b_u32(b, 36u64) >> 8u32) & 0xFFu32).to_u64()
}
fn prim_layer_image(b: [u8]) -> u64 {
    if (b_u32(b, 60u64) & 4u32) != 0u32 { 1u64 } else { 0u64 }
}
fn prim_band_image(b: [u8]) -> u64 {
    ((b_u32(b, 60u64) >> 8u32) & 0xFFu32).to_u64()
}
fn prim_layer_run(b: [u8]) -> u64 {
    if (b[43] & 128u8) != 0u8 { 1u64 } else { 0u64 }
}
fn prim_band_run(b: [u8]) -> u64 {
    if (b[43] & 8u8) != 0u8 {
        (b_u32(b, 20u64) & 0xFFu32).to_u64()
    } else {
        0u64
    }
}

fn draw_frost_mac(rs: RenderState, b: [u8], clips: [ClipRect], clip_count: u64, blur_img: u64) needs { MacGfx, std.Unsafe } {
    let flags = b_u32(b, 36u64)
    if (flags & 16u32) == 0u32 { return }
    let frost_a = b_half(b, 54u64).to_f64()
    if !(frost_a > 0.004) || blur_img == 0u64 { return }
    let rx = b_f32(b, 0u64).to_f64()
    let ry = b_f32(b, 4u64).to_f64()
    let rw = b_f32(b, 8u64).to_f64()
    let rh = b_f32(b, 12u64).to_f64()
    if !(rw > 1.0) || !(rh > 1.0) { return }
    let rtl = b_half(b, 40u64)
    let rtr = b_half(b, 42u64)
    let rbr = b_half(b, 44u64)
    let rbl = b_half(b, 46u64)
    MacGfx.save_gstate(rs.cg_save, pv(rs.ctx))
    let has_clip = false
    let clx = 0.0
    let cly = 0.0
    let clw = 0.0
    let clh = 0.0
    let cr0 = 0.0f32
    let cr1 = 0.0f32
    let cr2 = 0.0f32
    let cr3 = 0.0f32
    if (flags & 32u32) != 0u32 {
        let ci = (flags >> 16u32).to_u64()
        if ci >= clip_count { MacGfx.restore_gstate(rs.cg_restore, pv(rs.ctx)); return }
        let cb = clips[ci].b
        let x = b_f32(cb, 0u64)
        let y = b_f32(cb, 4u64)
        let w = b_f32(cb, 8u64)
        let h = b_f32(cb, 12u64)
        if x != 0.0f32 || y != 0.0f32 || w != 0.0f32 || h != 0.0f32 {
            if !(w > 0.0f32) || !(h > 0.0f32) { MacGfx.restore_gstate(rs.cg_restore, pv(rs.ctx)); return }
            has_clip = true
            clx = x.to_f64()
            cly = y.to_f64()
            clw = w.to_f64()
            clh = h.to_f64()
            cr0 = b_f32(cb, 16u64)
            cr1 = b_f32(cb, 20u64)
            cr2 = b_f32(cb, 24u64)
            cr3 = b_f32(cb, 28u64)
        }
    } else {
        let c0 = b_f32(b, 16u64)
        let c1 = b_f32(b, 20u64)
        let c2 = b_f32(b, 24u64)
        let c3 = b_f32(b, 28u64)
        if c0 != 0.0f32 || c1 != 0.0f32 || c2 != 0.0f32 || c3 != 0.0f32 {
            if !(c2 > 0.0f32) || !(c3 > 0.0f32) { MacGfx.restore_gstate(rs.cg_restore, pv(rs.ctx)); return }
            has_clip = true
            clx = c0.to_f64()
            cly = c1.to_f64()
            clw = c2.to_f64()
            clh = c3.to_f64()
        }
    }
    if has_clip { apply_clip(rs, clx, cly, clw, clh, cr0, cr1, cr2, cr3) }
    apply_clip(rs, rx, ry, rw, rh, rtl, rtr, rbr, rbl)
    if rs.cg_set_alpha != 0u64 { MacGfx.set_alpha(rs.cg_set_alpha, pv(rs.ctx), frost_a) }
    if rs.cg_set_interp != 0u64 { MacGfx.set_interp(rs.cg_set_interp, pv(rs.ctx), 2u32) }
    MacGfx.draw_image(rs.cg_draw_image, pv(rs.ctx), NsRect { x: 0.0, y: 0.0, w: rs.w.to_f64(), h: rs.h.to_f64() }, pv(blur_img))
    MacGfx.restore_gstate(rs.cg_restore, pv(rs.ctx))
}

fn present_layer_mac(rs: RenderState, layer: u64, max_band: u64,
    quads: [QuadInst], images: [ImageInst], runs: [TextRun], text_bytes: [u8], clips: [ClipRect],
    img_id: u64, img_data: u64, img_w: u64, img_h: u64, blur_img: u64) needs { MacGfx, CLib, std.Unsafe } {
    let band = 0u64
    while band <= max_band {
        let qi = 0u64
        while qi < quads.len {
            let qb = quads[qi].b
            if prim_layer_quad(qb) == layer && prim_band_quad(qb) == band {
                if layer == 1u64 { draw_frost_mac(rs, qb, clips, clips.len, blur_img) }
                draw_quad(rs, qb, clips, clips.len)
            }
            qi += 1u64
        }
        let ii = 0u64
        while ii < images.len {
            let ib = images[ii].b
            if prim_layer_image(ib) == layer && prim_band_image(ib) == band {
                draw_image_mac(rs, ib, clips, clips.len, img_id, img_data, img_w, img_h)
            }
            ii += 1u64
        }
        let ri = 0u64
        while ri < runs.len {
            let rb = runs[ri].b
            if prim_layer_run(rb) == layer && prim_band_run(rb) == band {
                draw_run(rs, rb, clips, clips.len, text_bytes)
            }
            ri += 1u64
        }
        band += 1u64
    }
}

fn present_layers(rs: RenderState, quads: [QuadInst], images: [ImageInst], runs: [TextRun], text_bytes: [u8], clips: [ClipRect], img_id: u64, img_data: u64, img_w: u64, img_h: u64) needs { MacGfx, CLib, std.Unsafe } {
    if rs.ctx == 0u64 { return }
    let w = rs.w.to_f64()
    let h = rs.h.to_f64()
    let max_band = 0u64
    let has_overlay = false
    let has_frost = false
    let qn = 0u64
    while qn < quads.len {
        let qb = quads[qn].b
        let layer = prim_layer_quad(qb)
        let band = prim_band_quad(qb)
        if band > max_band { max_band = band }
        if layer == 1u64 {
            has_overlay = true
            if (b_u32(qb, 36u64) & 16u32) != 0u32 && b_half(qb, 54u64) > 0.004f32 { has_frost = true }
        }
        qn += 1u64
    }
    let in_ = 0u64
    while in_ < images.len {
        let ib = images[in_].b
        let band = prim_band_image(ib)
        if band > max_band { max_band = band }
        if prim_layer_image(ib) == 1u64 { has_overlay = true }
        in_ += 1u64
    }
    let rn = 0u64
    while rn < runs.len {
        let rb = runs[rn].b
        let band = prim_band_run(rb)
        if band > max_band { max_band = band }
        if prim_layer_run(rb) == 1u64 { has_overlay = true }
        rn += 1u64
    }
    MacGfx.save_gstate(rs.cg_save, pv(rs.ctx))
    MacGfx.clear_rect(rs.cg_clear_rect, pv(rs.ctx), 0.0, 0.0, w, h)
    MacGfx.set_rgb_fill(rs.cg_rgb_fill, pv(rs.ctx), 0.11, 0.11, 0.12, 1.0)
    MacGfx.fill_rect(rs.cg_fill_rect, pv(rs.ctx), 0.0, 0.0, w, h)
    present_layer_mac(rs, 0u64, max_band, quads, images, runs, text_bytes, clips, img_id, img_data, img_w, img_h, 0u64)
    if has_overlay {
        let base_img = opt_p(MacGfx.bitmap_image(rs.cg_bitmap_image, pv(rs.ctx)))
        let blur_img = 0u64
        let blur_ctx = 0u64
        if base_img != 0u64 && has_frost && rs.cg_bitmap_ctx_create != 0u64 {
            let pw = rs.w * 2u64
            let ph = rs.h * 2u64
            let bw_u = pw / 6u64
            let bh_u = ph / 6u64
            let bw = if bw_u == 0u64 { 1u64 } else { bw_u }
            let bh = if bh_u == 0u64 { 1u64 } else { bh_u }
            blur_ctx = opt_p(MacGfx.bitmap_ctx_create(rs.cg_bitmap_ctx_create, Option<std.ffi.MutPtr<()>>.None, std.ffi.CSize.from_u64(bw), std.ffi.CSize.from_u64(bh), std.ffi.CSize.from_u64(8u64), std.ffi.CSize.from_u64(0u64), pv(rs.space), 1u32 | (4u32 << 12u32)))
            if blur_ctx != 0u64 {
                if rs.cg_set_interp != 0u64 { MacGfx.set_interp(rs.cg_set_interp, pv(blur_ctx), 4u32) }
                MacGfx.draw_image(rs.cg_draw_image, pv(blur_ctx), NsRect { x: 0.0, y: 0.0, w: bw.to_f64(), h: bh.to_f64() }, pv(base_img))
                blur_img = opt_p(MacGfx.bitmap_image(rs.cg_bitmap_image, pv(blur_ctx)))
            }
        }
        present_layer_mac(rs, 1u64, max_band, quads, images, runs, text_bytes, clips, img_id, img_data, img_w, img_h, blur_img)
        if blur_img != 0u64 { MacGfx.cf_release(rs.cf_release, pv(blur_img)) }
        if blur_ctx != 0u64 { MacGfx.cf_release(rs.cf_release, pv(blur_ctx)) }
        if base_img != 0u64 { MacGfx.cf_release(rs.cf_release, pv(base_img)) }
    }
    let cgimg = opt_p(MacGfx.bitmap_image(rs.cg_bitmap_image, pv(rs.ctx)))
    if cgimg != 0u64 && rs.view != 0u64 {
        let obj = opt_p(MacGfx.msg_u64_0(rs.f_msg, pv(rs.cls_nsimage), pv(rs.sel_alloc)))
        if obj != 0u64 {
            let img = opt_p(MacGfx.msg_image_init(rs.f_msg, pv(obj), pv(rs.sel_init_image), pv(cgimg), w, h))
            if img != 0u64 {
                MacGfx.msg_void_1(rs.f_msg, pv(rs.view), pv(rs.sel_set_image), pv(img))
                MacGfx.msg_void_0(rs.f_msg, pv(img), pv(rs.sel_release))
            }
        }
        MacGfx.cf_release(rs.cf_release, pv(cgimg))
    }
    MacGfx.restore_gstate(rs.cg_restore, pv(rs.ctx))
}

fn draw_image_mac(rs: RenderState, b: [u8], clips: [ClipRect], clip_count: u64, img_id: u64, img_data: u64, img_w: u64, img_h: u64) needs { MacGfx, std.Unsafe } {
NEWV6

replace_once(<<'OLDV6', <<'NEWV6', 'v6 replace present_render');
fn present_render(rs: RenderState, quads: [QuadInst], runs: [TextRun], text_bytes: [u8], clips: [ClipRect]) needs { MacGfx, CLib, std.Unsafe } {
    if rs.ctx == 0u64 { return }
    MacGfx.save_gstate(rs.cg_save, pv(rs.ctx))
    let w = rs.w.to_f64()
    let h = rs.h.to_f64()
    MacGfx.clear_rect(rs.cg_clear_rect, pv(rs.ctx), 0.0, 0.0, w, h)
    MacGfx.set_rgb_fill(rs.cg_rgb_fill, pv(rs.ctx), 0.11, 0.11, 0.12, 1.0)
    MacGfx.fill_rect(rs.cg_fill_rect, pv(rs.ctx), 0.0, 0.0, w, h)
    let i = 0u64
    while i < quads.len {
        draw_quad(rs, quads[i].b, clips, clips.len)
        i += 1u64
    }
    let j = 0u64
    while j < runs.len {
        draw_run(rs, runs[j].b, clips, clips.len, text_bytes)
        j += 1u64
    }
    let cgimg = opt_p(MacGfx.bitmap_image(rs.cg_bitmap_image, pv(rs.ctx)))
    if cgimg != 0u64 && rs.view != 0u64 {
        let obj = opt_p(MacGfx.msg_u64_0(rs.f_msg, pv(rs.cls_nsimage), pv(rs.sel_alloc)))
        if obj != 0u64 {
            let img = opt_p(MacGfx.msg_image_init(rs.f_msg, pv(obj), pv(rs.sel_init_image), pv(cgimg), w, h))
            if img != 0u64 {
                MacGfx.msg_void_1(rs.f_msg, pv(rs.view), pv(rs.sel_set_image), pv(img))
                MacGfx.msg_void_0(rs.f_msg, pv(img), pv(rs.sel_release))
            }
        }
        MacGfx.cf_release(rs.cf_release, pv(cgimg))
    }
    MacGfx.restore_gstate(rs.cg_restore, pv(rs.ctx))
}
OLDV6
fn present_render(rs: RenderState, quads: [QuadInst], images: [ImageInst], runs: [TextRun], text_bytes: [u8], clips: [ClipRect], img_id: u64, img_data: u64, img_w: u64, img_h: u64) needs { MacGfx, CLib, std.Unsafe } {
    present_layers(rs, quads, images, runs, text_bytes, clips, img_id, img_data, img_w, img_h)
}
NEWV6

replace_once(<<'OLDV6', <<'NEWV6', 'v6 present_frame params');
@c_fn("blood_ui_present_frame")
pub fn present_frame(host: u64, quads: [QuadInst], tris: [TriInst], icons: [u8], runs: [TextRun], text_bytes: [u8], strokes: [u8], images: [ImageInst], clips: [ClipRect], flags: u64, sidebar_w_milli: u64) -> u64 {
    let _ = (tris, icons, strokes, images, flags, sidebar_w_milli)
    provide { std.Unsafe } {
    provide { MacGfx, CLib } {
        let pool = CLib.autorelease_pool_push()
        defer CLib.autorelease_pool_pop(pool)
        if host == 0u64 { return 0u64 }
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        if st.render == 0u64 { return 0u64 }
        let rs = read_render(st.render)
        present_render(rs, quads, runs, text_bytes, clips)
        1u64
    }
    }
}
OLDV6
@c_fn("blood_ui_present_frame")
pub fn present_frame(host: u64, quads: [QuadInst], tris: [TriInst], icons: [u8], runs: [TextRun], text_bytes: [u8], strokes: [u8], images: [ImageInst], clips: [ClipRect], flags: u64, sidebar_w_milli: u64) -> u64 {
    let _ = (tris, icons, strokes, flags, sidebar_w_milli)
    provide { std.Unsafe } {
    provide { MacGfx, CLib } {
        let pool = CLib.autorelease_pool_push()
        defer CLib.autorelease_pool_pop(pool)
        if host == 0u64 { return 0u64 }
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        if st.render == 0u64 { return 0u64 }
        let rs = read_render(st.render)
        present_render(rs, quads, images, runs, text_bytes, clips, st.img_id, st.img_data, st.img_w, st.img_h)
        1u64
    }
    }
}
NEWV6

}

if (index($src, $marker_v7) < 0 && index($src, $marker_v8) < 0 && index($src, $marker_v9) < 0 && index($src, $marker_v10) < 0 && index($src, $marker_v11) < 0 && index($src, $marker_v12) < 0 && index($src, $marker_v13) < 0 && index($src, $marker_v14) < 0 && index($src, $marker_v15) < 0 && index($src, $marker_v16) < 0 && index($src, $marker_v17) < 0 && index($src, $marker_v18) < 0 && index($src, $marker_v19) < 0 && index($src, $marker_v20) < 0 && index($src, $marker_v21) < 0 && index($src, $marker_v22) < 0 && index($src, $marker_v23) < 0 && index($src, $marker_v24) < 0 && index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

# v7: keep multiple uploaded images (app icon + UI icon pack) simultaneously.
replace_once(<<'OLDV7', <<'NEWV7', 'v7 marker');
// rterm mac-host patch v6: autorelease pools, live resize, chords, images, layers, frosted blur.
OLDV7
// rterm mac-host patch v7: autorelease pools, resize, chords, icon pack images, layers and blur.
NEWV7

replace_once(<<'OLDV7', <<'NEWV7', 'v7 ImageSlot and HostState');
@repr(C) @derive(Copy)
pub struct HostState {
    pub window: ObjcId,
    pub view: ObjcId,
    pub width: f64,
    pub height: f64,
    pub scale: f32,
    pub visible: u32,
    pub closed: u32,
    pub events_len: u32,
    pub render: u64,
    pub img_id: u64,
    pub img_data: u64,
    pub img_w: u64,
    pub img_h: u64,
    pub events: [HostEvent; 8],
}
OLDV7
@repr(C) @derive(Copy)
pub struct ImageSlot { pub id: u64, pub data: u64, pub w: u64, pub h: u64 }

const MAC_IMG_SLOTS: u64 = 8u64

@repr(C) @derive(Copy)
pub struct HostState {
    pub window: ObjcId,
    pub view: ObjcId,
    pub width: f64,
    pub height: f64,
    pub scale: f32,
    pub visible: u32,
    pub closed: u32,
    pub events_len: u32,
    pub render: u64,
    pub images: [ImageSlot; 8],
    pub events: [HostEvent; 8],
}
NEWV7

replace_once(<<'OLDV7', <<'NEWV7', 'v7 make_state init');
fn make_state_ptr() -> std.ffi.MutPtr<HostState> needs { CLib, std.Unsafe } {
    let p = cmalloc(512u64)
    let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(p.raw())
    let zero = HostEvent { kind: 0u32, mods: 0u32, a: 0, b: 0, t_ns: 0u64 }
    let init = HostState {
        window: objc_zero()
        view: objc_zero()
        width: 0.0
        height: 0.0
        scale: 1.0
        visible: 1u32
        closed: 0u32
        events_len: 0u32
        render: 0u64
        img_id: 0u64
        img_data: 0u64
        img_w: 0u64
        img_h: 0u64
        events: [zero, zero, zero, zero, zero, zero, zero, zero]
    }
OLDV7
fn make_state_ptr() -> std.ffi.MutPtr<HostState> needs { CLib, std.Unsafe } {
    let p = cmalloc(1024u64)
    let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(p.raw())
    let zero = HostEvent { kind: 0u32, mods: 0u32, a: 0, b: 0, t_ns: 0u64 }
    let slot0 = ImageSlot { id: 0u64, data: 0u64, w: 0u64, h: 0u64 }
    let init = HostState {
        window: objc_zero()
        view: objc_zero()
        width: 0.0
        height: 0.0
        scale: 1.0
        visible: 1u32
        closed: 0u32
        events_len: 0u32
        render: 0u64
        images: [slot0, slot0, slot0, slot0, slot0, slot0, slot0, slot0]
        events: [zero, zero, zero, zero, zero, zero, zero, zero]
    }
NEWV7

replace_once(<<'OLDV7', <<'NEWV7', 'v7 slot helpers');
fn prim_layer_quad(b: [u8]) -> u64 {
OLDV7
fn empty_img_slot() -> ImageSlot { ImageSlot { id: 0u64, data: 0u64, w: 0u64, h: 0u64 } }
fn find_img_slot(slots: [ImageSlot; 8], id: u64) -> ImageSlot {
    if id == 0u64 { return empty_img_slot() }
    let i = 0u64
    while i < 8u64 {
        if slots[i].id == id { return slots[i] }
        i += 1u64
    }
    empty_img_slot()
}
fn find_img_index(slots: [ImageSlot; 8], id: u64) -> i64 {
    if id == 0u64 { return -1i64 }
    let i = 0u64
    while i < 8u64 {
        if slots[i].id == id { return i.to_i64() }
        i += 1u64
    }
    -1i64
}
fn empty_img_index(slots: [ImageSlot; 8]) -> i64 {
    let i = 0u64
    while i < 8u64 {
        if slots[i].id == 0u64 { return i.to_i64() }
        i += 1u64
    }
    -1i64
}
fn max_img_id(slots: [ImageSlot; 8]) -> u64 {
    let mx = 0u64
    let i = 0u64
    while i < 8u64 {
        if slots[i].id > mx { mx = slots[i].id }
        i += 1u64
    }
    mx
}

fn prim_layer_quad(b: [u8]) -> u64 {
NEWV7

replace_once(<<'OLDV7', <<'NEWV7', 'v7 draw_image_mac signature');
fn draw_image_mac(rs: RenderState, b: [u8], clips: [ClipRect], clip_count: u64, img_id: u64, img_data: u64, img_w: u64, img_h: u64) needs { MacGfx, std.Unsafe } {
    let rx = b_f32(b, 0u64).to_f64()
    let ry = b_f32(b, 4u64).to_f64()
    let rw = b_f32(b, 8u64).to_f64()
    let rh = b_f32(b, 12u64).to_f64()
    if !(rw > 0.5) || !(rh > 0.5) { return }
    let iid = b_u32(b, 56u64).to_u64()
    if img_id == 0u64 || iid != img_id || img_data == 0u64 || img_w == 0u64 || img_h == 0u64 { return }
OLDV7
fn draw_image_mac(rs: RenderState, b: [u8], clips: [ClipRect], clip_count: u64, slot: ImageSlot) needs { MacGfx, std.Unsafe } {
    let rx = b_f32(b, 0u64).to_f64()
    let ry = b_f32(b, 4u64).to_f64()
    let rw = b_f32(b, 8u64).to_f64()
    let rh = b_f32(b, 12u64).to_f64()
    if !(rw > 0.5) || !(rh > 0.5) { return }
    let iid = b_u32(b, 56u64).to_u64()
    if slot.id == 0u64 || iid != slot.id || slot.data == 0u64 || slot.w == 0u64 || slot.h == 0u64 { return }
NEWV7

replace_once(<<'OLDV7', <<'NEWV7', 'v7 draw_image_mac slot data');
    let size_bytes = img_w * img_h * 4u64
    let provider = opt_p(MacGfx.data_provider(rs.cg_data_provider, p_at<()>(0u64), p_at<u8>(img_data), std.ffi.CSize.from_u64(size_bytes), p_at<()>(0u64)))
    if provider == 0u64 { return }
    let cgimg = opt_p(MacGfx.image_create(rs.cg_image_create, std.ffi.CSize.from_u64(img_w), std.ffi.CSize.from_u64(img_h), std.ffi.CSize.from_u64(8u64), std.ffi.CSize.from_u64(32u64), std.ffi.CSize.from_u64(img_w * 4u64), pv(rs.space), 1u32 | (4u32 << 12u32), pv(provider), p_at<()>(0u64), 0u32, 0u32))
OLDV7
    let size_bytes = slot.w * slot.h * 4u64
    let provider = opt_p(MacGfx.data_provider(rs.cg_data_provider, Option<std.ffi.Ptr<()>>.None, p_at<u8>(slot.data), std.ffi.CSize.from_u64(size_bytes), Option<std.ffi.Ptr<()>>.None))
    if provider == 0u64 { return }
    let cgimg = opt_p(MacGfx.image_create(rs.cg_image_create, std.ffi.CSize.from_u64(slot.w), std.ffi.CSize.from_u64(slot.h), std.ffi.CSize.from_u64(8u64), std.ffi.CSize.from_u64(32u64), std.ffi.CSize.from_u64(slot.w * 4u64), pv(rs.space), 1u32 | (4u32 << 12u32), pv(provider), Option<std.ffi.Ptr<()>>.None, 0u32, 0u32))
NEWV7

replace_once(<<'OLDV7', <<'NEWV7', 'v7 present_layer_mac');
fn present_layer_mac(rs: RenderState, layer: u64, max_band: u64,
    quads: [QuadInst], images: [ImageInst], runs: [TextRun], text_bytes: [u8], clips: [ClipRect],
    img_id: u64, img_data: u64, img_w: u64, img_h: u64, blur_img: u64) needs { MacGfx, CLib, std.Unsafe } {
OLDV7
fn present_layer_mac(rs: RenderState, layer: u64, max_band: u64,
    quads: [QuadInst], images: [ImageInst], runs: [TextRun], text_bytes: [u8], clips: [ClipRect],
    img_slots: [ImageSlot; 8], blur_img: u64) needs { MacGfx, CLib, std.Unsafe } {
NEWV7

replace_once(<<'OLDV7', <<'NEWV7', 'v7 present_layer image call');
                draw_image_mac(rs, ib, clips, clips.len, img_id, img_data, img_w, img_h)
OLDV7
                draw_image_mac(rs, ib, clips, clips.len, find_img_slot(img_slots, b_u32(ib, 56u64).to_u64()))
NEWV7

replace_once(<<'OLDV7', <<'NEWV7', 'v7 present_layers');
fn present_layers(rs: RenderState, quads: [QuadInst], images: [ImageInst], runs: [TextRun], text_bytes: [u8], clips: [ClipRect], img_id: u64, img_data: u64, img_w: u64, img_h: u64) needs { MacGfx, CLib, std.Unsafe } {
OLDV7
fn present_layers(rs: RenderState, quads: [QuadInst], images: [ImageInst], runs: [TextRun], text_bytes: [u8], clips: [ClipRect], img_slots: [ImageSlot; 8]) needs { MacGfx, CLib, std.Unsafe } {
NEWV7

replace_once(<<'OLDV7', <<'NEWV7', 'v7 present_layers layer calls');
    present_layer_mac(rs, 0u64, max_band, quads, images, runs, text_bytes, clips, img_id, img_data, img_w, img_h, 0u64)
OLDV7
    present_layer_mac(rs, 0u64, max_band, quads, images, runs, text_bytes, clips, img_slots, 0u64)
NEWV7

replace_once(<<'OLDV7', <<'NEWV7', 'v7 present_layers overlay call');
        present_layer_mac(rs, 1u64, max_band, quads, images, runs, text_bytes, clips, img_id, img_data, img_w, img_h, blur_img)
OLDV7
        present_layer_mac(rs, 1u64, max_band, quads, images, runs, text_bytes, clips, img_slots, blur_img)
NEWV7

replace_once(<<'OLDV7', <<'NEWV7', 'v7 present_render');
fn present_render(rs: RenderState, quads: [QuadInst], images: [ImageInst], runs: [TextRun], text_bytes: [u8], clips: [ClipRect], img_id: u64, img_data: u64, img_w: u64, img_h: u64) needs { MacGfx, CLib, std.Unsafe } {
    present_layers(rs, quads, images, runs, text_bytes, clips, img_id, img_data, img_w, img_h)
}
OLDV7
fn present_render(rs: RenderState, quads: [QuadInst], images: [ImageInst], runs: [TextRun], text_bytes: [u8], clips: [ClipRect], img_slots: [ImageSlot; 8]) needs { MacGfx, CLib, std.Unsafe } {
    present_layers(rs, quads, images, runs, text_bytes, clips, img_slots)
}
NEWV7

replace_once(<<'OLDV7', <<'NEWV7', 'v7 present_frame call');
        present_render(rs, quads, images, runs, text_bytes, clips, st.img_id, st.img_data, st.img_w, st.img_h)
OLDV7
        present_render(rs, quads, images, runs, text_bytes, clips, st.images)
NEWV7

}

if (index($src, $marker_v8) < 0 && index($src, $marker_v9) < 0 && index($src, $marker_v10) < 0 && index($src, $marker_v11) < 0 && index($src, $marker_v12) < 0 && index($src, $marker_v13) < 0 && index($src, $marker_v14) < 0 && index($src, $marker_v15) < 0 && index($src, $marker_v16) < 0 && index($src, $marker_v17) < 0 && index($src, $marker_v18) < 0 && index($src, $marker_v19) < 0 && index($src, $marker_v20) < 0 && index($src, $marker_v21) < 0 && index($src, $marker_v22) < 0 && index($src, $marker_v23) < 0 && index($src, $marker_v24) < 0 && index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

# v8: honor WindowHost.font on the monospace slot via CTFontCreateWithName.
replace_once(<<'OLDV8', <<'NEWV8', 'v8 marker');
// rterm mac-host patch v7: autorelease pools, resize, chords, icon pack images, layers and blur.
OLDV8
// rterm mac-host patch v8: resize, chords, icon pack images, layers, blur and custom mono font.
NEWV8

replace_once(<<'OLDV8', <<'NEWV8', 'v8 HostState font_buf');
    pub events_len: u32,
    pub render: u64,
    pub images: [ImageSlot; 8],
    pub events: [HostEvent; 8],
}
OLDV8
    pub events_len: u32,
    pub render: u64,
    pub font_buf: u64,
    pub images: [ImageSlot; 8],
    pub events: [HostEvent; 8],
}
NEWV8

replace_once(<<'OLDV8', <<'NEWV8', 'v8 RenderState fields');
    pub cg_set_interp: u64 = 0u64
    pub cg_color_create: u64 = 0u64
OLDV8
    pub cg_set_interp: u64 = 0u64
    pub ct_font_name: u64 = 0u64
    pub font_buf: u64 = 0u64
    pub cg_color_create: u64 = 0u64
NEWV8

replace_once(<<'OLDV8', <<'NEWV8', 'v8 MacGfx font_create_name');
    @indirect fn font_create_ui(fp: u64, kind: u32, size: f64, lang: Option<std.ffi.Ptr<()>>) -> Option<std.ffi.Ptr<()>>;
OLDV8
    @indirect fn font_create_ui(fp: u64, kind: u32, size: f64, lang: Option<std.ffi.Ptr<()>>) -> Option<std.ffi.Ptr<()>>;
    @indirect fn font_create_name(fp: u64, name: std.ffi.Ptr<()>, size: f64, matrix: Option<std.ffi.Ptr<()>>) -> Option<std.ffi.Ptr<()>>;
NEWV8

replace_once(<<'OLDV8', <<'NEWV8', 'v8 create_render ct_font_name');
    rs.cg_set_interp = dlsym_tok(lib_cg, std.ffi.cstr_static("CGContextSetInterpolationQuality"))
OLDV8
    rs.cg_set_interp = dlsym_tok(lib_cg, std.ffi.cstr_static("CGContextSetInterpolationQuality"))
    rs.ct_font_name = dlsym_tok(lib_ct, std.ffi.cstr_static("CTFontCreateWithName"))
NEWV8

replace_once(<<'OLDV8', <<'NEWV8', 'v8 make_state font_buf');
    let zero = HostEvent { kind: 0u32, mods: 0u32, a: 0, b: 0, t_ns: 0u64 }
    let slot0 = ImageSlot { id: 0u64, data: 0u64, w: 0u64, h: 0u64 }
    let init = HostState {
OLDV8
    let zero = HostEvent { kind: 0u32, mods: 0u32, a: 0, b: 0, t_ns: 0u64 }
    let slot0 = ImageSlot { id: 0u64, data: 0u64, w: 0u64, h: 0u64 }
    let font_buf = cmalloc(128u64)
    if font_buf.raw() != 0u64 { font_buf.write_at(0u64, 0u8) }
    let init = HostState {
NEWV8

replace_once(<<'OLDV8', <<'NEWV8', 'v8 HostState init font_buf');
        events_len: 0u32
        render: 0u64
        images: [slot0, slot0, slot0, slot0, slot0, slot0, slot0, slot0]
OLDV8
        events_len: 0u32
        render: 0u64
        font_buf: font_buf.raw()
        images: [slot0, slot0, slot0, slot0, slot0, slot0, slot0, slot0]
NEWV8

replace_once(<<'OLDV8', <<'NEWV8', 'v8 get_font custom family');
fn get_font(rs: RenderState, size_milli: u16, face: u8) -> u64 needs { MacGfx } {
    let pt = size_milli.to_f64() / 64.0
    let pt = if !(pt > 0.0) || pt < 6.0 { 6.0 } else { pt }
    let kind: u32 = if face == 4u8 || face == 6u8 { 1u32 } else if face == 2u8 || face == 3u8 { 3u32 } else { 2u32 }
    opt_p(MacGfx.font_create_ui(rs.ct_font_ui, kind, pt, Option<std.ffi.Ptr<()>>.None))
}
OLDV8
fn get_font(rs: RenderState, size_milli: u16, face: u8) -> u64 needs { MacGfx, std.Unsafe } {
    let pt = size_milli.to_f64() / 64.0
    let pt = if !(pt > 0.0) || pt < 6.0 { 6.0 } else { pt }
    let mono = face == 4u8 || face == 6u8
    if mono && rs.font_buf != 0u64 && rs.ct_font_name != 0u64 && rs.cf_str_bytes != 0u64 {
        let n = 0u64
        while n < 127u64 && p_at<u8>(rs.font_buf + n).read() != 0u8 {
            n += 1u64
        }
        if n > 0u64 {
            let str = opt_p(MacGfx.cf_str_bytes(rs.cf_str_bytes, Option<std.ffi.Ptr<()>>.None, p_at<u8>(rs.font_buf), std.ffi.CLong.from_i64(n.to_i64()), 0x08000100u32, 0u8))
            if str != 0u64 {
                let font = opt_p(MacGfx.font_create_name(rs.ct_font_name, pv(str), pt, Option<std.ffi.Ptr<()>>.None))
                MacGfx.cf_release(rs.cf_release, pv(str))
                if font != 0u64 { return font }
            }
        }
    }
    let kind: u32 = if face == 4u8 || face == 6u8 { 1u32 } else if face == 2u8 || face == 3u8 { 3u32 } else { 2u32 }
    opt_p(MacGfx.font_create_ui(rs.ct_font_ui, kind, pt, Option<std.ffi.Ptr<()>>.None))
}
NEWV8

replace_once(<<'OLDV8', <<'NEWV8', 'v8 present_frame font_buf');
        let rs = read_render(st.render)
        present_render(rs, quads, images, runs, text_bytes, clips, st.images)
OLDV8
        let rs = RenderState { font_buf: st.font_buf, ..read_render(st.render) }
        present_render(rs, quads, images, runs, text_bytes, clips, st.images)
NEWV8

replace_once(<<'OLDV8', <<'NEWV8', 'v8 font binding');
@c_fn("blood_ui_font")
pub fn font(host: u64, face: u64, spec: [u8], weight: u64) -> u64 { let _ = (host, face, spec, weight); 1u64 }
OLDV8
@c_fn("blood_ui_font")
pub fn font(host: u64, face: u64, spec: [u8], weight: u64) -> u64 {
    let _ = (face, weight)
    provide { std.Unsafe } {
        if host == 0u64 { return 0u64 }
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        if st.font_buf == 0u64 { return 0u64 }
        let buf: std.ffi.MutPtr<u8> = std.ffi.MutPtr.from_raw(st.font_buf)
        let n = if spec.len < 127u64 { spec.len } else { 127u64 }
        let i = 0u64
        while i < n {
            buf.write_at(i, spec[i])
            i += 1u64
        }
        buf.write_at(n, 0u8)
        1u64
    }
}
NEWV8

replace_once(<<'OLDV7', <<'NEWV7', 'v7 image upload and release');
@c_fn("blood_ui_image")
pub fn image(host: u64, id: u64, rgba: [u8], w: u64, h: u64) -> u64 {
    provide { std.Unsafe, CLib } {
        if host == 0u64 || w == 0u64 || h == 0u64 || w > 8192u64 || h > 8192u64 { return id }
        let need = w * h * 4u64
        if rgba.len < need { return id }
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        if st.img_data != 0u64 { free_raw(st.img_data) }
        let data = cmalloc(need)
        if data.raw() == 0u64 { st.img_data = 0u64; st.img_id = 0u64; sp.write(st); return 0u64 }
        let i = 0u64
        while i < w * h {
            let o = i * 4u64
            let r = rgba[o].to_u32()
            let g = rgba[o + 1u64].to_u32()
            let b = rgba[o + 2u64].to_u32()
            let a = rgba[o + 3u64].to_u32()
            data.write_at(o, ((r * a + 127u32) / 255u32).to_u8())
            data.write_at(o + 1u64, ((g * a + 127u32) / 255u32).to_u8())
            data.write_at(o + 2u64, ((b * a + 127u32) / 255u32).to_u8())
            data.write_at(o + 3u64, a.to_u8())
            i += 1u64
        }
        let use_id = if id == 0u64 { 1u64 } else { id }
        st.img_id = use_id
        st.img_data = data.raw()
        st.img_w = w
        st.img_h = h
        sp.write(st)
        use_id
    }
}
@c_fn("blood_ui_image_release")
pub fn release_image(host: u64, id: u64) -> u64 {
    provide { std.Unsafe, CLib } {
        if host == 0u64 { return 0u64 }
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        if st.img_id == id && st.img_data != 0u64 {
            free_raw(st.img_data)
            st.img_data = 0u64
            st.img_id = 0u64
            sp.write(st)
            return 1u64
        }
        0u64
    }
}
OLDV7
@c_fn("blood_ui_image")
pub fn image(host: u64, id: u64, rgba: [u8], w: u64, h: u64) -> u64 {
    provide { std.Unsafe, CLib } {
        if host == 0u64 || w == 0u64 || h == 0u64 || w > 8192u64 || h > 8192u64 { return id }
        let need = w * h * 4u64
        if rgba.len < need { return id }
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        let found = if id != 0u64 { find_img_index(st.images, id) } else { -1i64 }
        let ix = if found >= 0i64 { found } else { empty_img_index(st.images) }
        if ix < 0i64 { return 0u64 }
        let slot_ix = ix.to_u64()
        let prev = st.images[slot_ix]
        if prev.data != 0u64 { free_raw(prev.data) }
        let data = cmalloc(need)
        if data.raw() == 0u64 {
            st.images[slot_ix] = empty_img_slot()
            sp.write(st)
            return 0u64
        }
        let i = 0u64
        while i < w * h {
            let o = i * 4u64
            let r = rgba[o].to_u32()
            let g = rgba[o + 1u64].to_u32()
            let b = rgba[o + 2u64].to_u32()
            let a = rgba[o + 3u64].to_u32()
            data.write_at(o, ((r * a + 127u32) / 255u32).to_u8())
            data.write_at(o + 1u64, ((g * a + 127u32) / 255u32).to_u8())
            data.write_at(o + 2u64, ((b * a + 127u32) / 255u32).to_u8())
            data.write_at(o + 3u64, a.to_u8())
            i += 1u64
        }
        let use_id = if id != 0u64 { id } else { max_img_id(st.images) + 1u64 }
        st.images[slot_ix] = ImageSlot { id: use_id, data: data.raw(), w, h }
        sp.write(st)
        use_id
    }
}
@c_fn("blood_ui_image_release")
pub fn release_image(host: u64, id: u64) -> u64 {
    provide { std.Unsafe, CLib } {
        if host == 0u64 { return 0u64 }
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        let ix = find_img_index(st.images, id)
        if ix < 0i64 { return 0u64 }
        let slot_ix = ix.to_u64()
        let prev = st.images[slot_ix]
        if prev.data != 0u64 { free_raw(prev.data) }
        st.images[slot_ix] = empty_img_slot()
        sp.write(st)
        1u64
    }
}
NEWV7

}

if (index($src, $marker_v9) < 0 && index($src, $marker_v10) < 0 && index($src, $marker_v11) < 0 && index($src, $marker_v12) < 0 && index($src, $marker_v13) < 0 && index($src, $marker_v14) < 0 && index($src, $marker_v15) < 0 && index($src, $marker_v16) < 0 && index($src, $marker_v17) < 0 && index($src, $marker_v18) < 0 && index($src, $marker_v19) < 0 && index($src, $marker_v20) < 0 && index($src, $marker_v21) < 0 && index($src, $marker_v22) < 0 && index($src, $marker_v23) < 0 && index($src, $marker_v24) < 0 && index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

# v9: real NSPasteboard clipboard read/write through AppKit selectors.
replace_once(<<'OLDV9', <<'NEWV9', 'v9 marker');
// rterm mac-host patch v8: resize, chords, icon pack images, layers, blur and custom mono font.
OLDV9
// rterm mac-host patch v9: resize, chords, icon pack images, layers, blur, custom mono font and clipboard.
NEWV9

replace_once(<<'OLDV9', <<'NEWV9', 'v9 AppKit pasteboard methods');
    @objc("modifierFlags") fn ev_mods(ev: ObjcId) -> u64;
}
OLDV9
    @objc("modifierFlags") fn ev_mods(ev: ObjcId) -> u64;
    @objc("generalPasteboard") fn general_pasteboard(cls: ObjcId) -> u64;
    @objc("clearContents") fn clear_contents(pb: ObjcId) -> i64;
    @objc("setString:forType:") fn set_string(pb: ObjcId, s: ObjcId, ty: ObjcId) -> u64;
    @objc("stringForType:") fn string_for_type(pb: ObjcId, ty: ObjcId) -> u64;
    @objc("UTF8String") fn utf8_string(s: ObjcId) -> u64;
    @objc("lengthOfBytesUsingEncoding:") fn length_of_bytes(s: ObjcId, enc: u64) -> u64;
}
NEWV9

replace_once(<<'OLDV9', <<'NEWV9', 'v9 clipboard bindings');
@c_fn("blood_ui_clipboard_read")
pub fn clipboard_read(host: u64, mut out: [u8]) -> u64 { let _ = (host, out); 0u64 }
@c_fn("blood_ui_clipboard_write")
pub fn clipboard_write(host: u64, text: [u8]) -> u64 { let _ = (host, text); 0u64 }
OLDV9
@c_fn("blood_ui_clipboard_read")
pub fn clipboard_read(host: u64, mut out: [u8]) -> u64 {
    provide { std.Unsafe, std.mem.Arena, CLib, AppKit } {
        let _ = host
        let pool = CLib.autorelease_pool_push()
        defer CLib.autorelease_pool_pop(pool)
        let pb_cls = CLib.get_class(std.ffi.cstr_static("NSPasteboard"))
        let pb_raw = AppKit.general_pasteboard(pb_cls)
        if pb_raw == 0u64 { return 0u64 }
        let pb = ObjcId { raw: pb_raw }
        let ns_cls = CLib.get_class(std.ffi.cstr_static("NSString"))
        let ty = AppKit.nsstring(ns_cls, std.ffi.cstr_static("public.utf8-plain-text"))
        let s_raw = AppKit.string_for_type(pb, ty)
        if s_raw == 0u64 { return 0u64 }
        let s = ObjcId { raw: s_raw }
        let n = AppKit.length_of_bytes(s, 4u64)
        if out.len == 0u64 { return n }
        if n == 0u64 || n > out.len { return 0u64 }
        let ptr = AppKit.utf8_string(s)
        if ptr == 0u64 { return 0u64 }
        let src: std.ffi.Ptr<u8> = std.ffi.Ptr.from_raw(ptr)
        let i = 0u64
        while i < n {
            out[i] = src.read_at(i)
            i += 1u64
        }
        n
    }
}
@c_fn("blood_ui_clipboard_write")
pub fn clipboard_write(host: u64, text: [u8]) -> u64 {
    provide { std.Unsafe, std.mem.Arena, CLib, AppKit } {
        let _ = host
        let pool = CLib.autorelease_pool_push()
        defer CLib.autorelease_pool_pop(pool)
        let pb_cls = CLib.get_class(std.ffi.cstr_static("NSPasteboard"))
        let pb_raw = AppKit.general_pasteboard(pb_cls)
        if pb_raw == 0u64 { return 0u64 }
        let pb = ObjcId { raw: pb_raw }
        let _ = AppKit.clear_contents(pb)
        if text.len == 0u64 { return 1u64 }
        let cstr = match try { std.ffi.CStr.from_bytes(text)? } {
            .Ok(v) => v,
            .Err(_) => return 0u64,
        }
        let ns_cls = CLib.get_class(std.ffi.cstr_static("NSString"))
        let s = AppKit.nsstring(ns_cls, cstr)
        let ty = AppKit.nsstring(ns_cls, std.ffi.cstr_static("public.utf8-plain-text"))
        let ok = AppKit.set_string(pb, s, ty)
        if (ok & 0xFFu64) != 0u64 { 1u64 } else { 0u64 }
    }
}
NEWV9

}

# v10: frameless full-size content window with hidden native traffic lights and
# custom header controls (minimize/zoom/move) driven by rterm's WindowChrome service.
if (index($src, $marker_v10) < 0 && index($src, $marker_v11) < 0 && index($src, $marker_v12) < 0 && index($src, $marker_v13) < 0 && index($src, $marker_v14) < 0 && index($src, $marker_v15) < 0 && index($src, $marker_v16) < 0 && index($src, $marker_v17) < 0 && index($src, $marker_v18) < 0 && index($src, $marker_v19) < 0 && index($src, $marker_v20) < 0 && index($src, $marker_v21) < 0 && index($src, $marker_v22) < 0 && index($src, $marker_v23) < 0 && index($src, $marker_v24) < 0 && index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

replace_once(<<'OLDV10', <<'NEWV10', 'v10 marker');
// rterm mac-host patch v9: resize, chords, icon pack images, layers, blur, custom mono font and clipboard.
OLDV10
// rterm mac-host patch v10: resize, chords, icon pack images, layers, blur, custom mono font, clipboard and frameless chrome.
NEWV10

replace_once(<<'OLDV10', <<'NEWV10', 'v10 AppKit chrome selectors');
    @objc("lengthOfBytesUsingEncoding:") fn length_of_bytes(s: ObjcId, enc: u64) -> u64;
}
OLDV10
    @objc("lengthOfBytesUsingEncoding:") fn length_of_bytes(s: ObjcId, enc: u64) -> u64;
    @objc("standardWindowButton:") fn standard_button(win: ObjcId, kind: u64) -> u64;
    @objc("setHidden:") fn set_hidden(obj: ObjcId, hidden: bool);
    @objc("setTitlebarAppearsTransparent:") fn set_titlebar_transparent(win: ObjcId, value: bool);
    @objc("setTitleVisibility:") fn set_title_visibility(win: ObjcId, value: i64);
    @objc("miniaturize:") fn miniaturize(win: ObjcId, sender: ObjcId);
    @objc("zoom:") fn zoom(win: ObjcId, sender: ObjcId);
}
NEWV10

replace_once(<<'OLDV10', <<'NEWV10', 'v10 RawObjc point/rect helpers');
    @indirect fn size_void(fp: u64, recv: std.ffi.Ptr<()>, sel: std.ffi.Ptr<()>, w: f64, h: f64);
}
OLDV10
    @indirect fn size_void(fp: u64, recv: std.ffi.Ptr<()>, sel: std.ffi.Ptr<()>, w: f64, h: f64);
    @indirect fn point_void(fp: u64, recv: std.ffi.Ptr<()>, sel: std.ffi.Ptr<()>, x: f64, y: f64);
}
NEWV10

replace_once(<<'OLDV10', <<'NEWV10', 'v10 frameless open window');
        let win_raw = opt_p(RawObjc.rect_u64_a(msg_send, pv(win_obj.raw), pv(sel_tok(std.ffi.cstr_static("initWithContentRect:styleMask:backing:defer:"))), 80.0, 80.0, wf, hf, std.ffi.CULong.from_u64(15u64), std.ffi.CULong.from_u64(2u64), 0i32))
        let win = ObjcId { raw: win_raw }
        let tc = std.ffi.CStr.from_bytes(title) catch { std.Malformed { .. } => std.ffi.cstr_static("App") }
        AppKit.set_title(win, AppKit.nsstring(CLib.get_class(std.ffi.cstr_static("NSString")), tc))
OLDV10
        let win_raw = opt_p(RawObjc.rect_u64_a(msg_send, pv(win_obj.raw), pv(sel_tok(std.ffi.cstr_static("initWithContentRect:styleMask:backing:defer:"))), 80.0, 80.0, wf, hf, std.ffi.CULong.from_u64(32783u64), std.ffi.CULong.from_u64(2u64), 0i32))
        let win = ObjcId { raw: win_raw }
        let tc = std.ffi.CStr.from_bytes(title) catch { std.Malformed { .. } => std.ffi.cstr_static("App") }
        AppKit.set_title(win, AppKit.nsstring(CLib.get_class(std.ffi.cstr_static("NSString")), tc))
        AppKit.set_titlebar_transparent(win, true)
        AppKit.set_title_visibility(win, 1i64)
        let wb0 = AppKit.standard_button(win, 0u64)
        if wb0 != 0u64 { AppKit.set_hidden(ObjcId { raw: wb0 }, true) }
        let wb1 = AppKit.standard_button(win, 1u64)
        if wb1 != 0u64 { AppKit.set_hidden(ObjcId { raw: wb1 }, true) }
        let wb2 = AppKit.standard_button(win, 2u64)
        if wb2 != 0u64 { AppKit.set_hidden(ObjcId { raw: wb2 }, true) }
NEWV10

replace_once(<<'OLDV10', <<'NEWV10', 'v10 window chrome bindings');
@c_fn("blood_ui_toggle_fullscreen")
pub fn toggle_fullscreen(host: u64) -> u64 { let _ = host; 0u64 }
OLDV10
@c_fn("blood_ui_toggle_fullscreen")
pub fn toggle_fullscreen(host: u64) -> u64 { let _ = host; 0u64 }
@c_fn("blood_ui_window_minimize")
pub fn window_minimize(host: u64) -> u64 {
    provide { std.Unsafe, CLib, AppKit } {
        if host == 0u64 { return 0u64 }
        let pool = CLib.autorelease_pool_push()
        defer CLib.autorelease_pool_pop(pool)
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        if st.closed != 0u32 { return 0u64 }
        AppKit.miniaturize(st.window, st.window)
        1u64
    }
}
@c_fn("blood_ui_window_zoom")
pub fn window_zoom(host: u64) -> u64 {
    provide { std.Unsafe, CLib, AppKit } {
        if host == 0u64 { return 0u64 }
        let pool = CLib.autorelease_pool_push()
        defer CLib.autorelease_pool_pop(pool)
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        if st.closed != 0u32 { return 0u64 }
        AppKit.zoom(st.window, st.window)
        1u64
    }
}
@c_fn("blood_ui_window_move_by")
pub fn window_move_by(host: u64, dx: f32, dy: f32) -> u64 {
    provide { std.Unsafe } {
    provide { CLib, AppKit, MacGfx, RawObjc } {
        if host == 0u64 || !std.f32.is_finite(dx) || !std.f32.is_finite(dy) { return 0u64 }
        let pool = CLib.autorelease_pool_push()
        defer CLib.autorelease_pool_pop(pool)
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        if st.closed != 0u32 || st.window.raw == 0u64 { return 0u64 }
        let f_msg = raw_msg_send()
        if f_msg == 0u64 { return 0u64 }
        let scratch = cmalloc(32u64)
        if scratch.raw() == 0u64 { return 0u64 }
        let key = AppKit.nsstring(CLib.get_class(std.ffi.cstr_static("NSString")), std.ffi.cstr_static("frame"))
        let sel_vk = sel_tok(std.ffi.cstr_static("valueForKey:"))
        let sel_gv = sel_tok(std.ffi.cstr_static("getValue:size:"))
        let val = opt_p(MacGfx.msg_obj_1(f_msg, pv(st.window.raw), pv(sel_vk), pv(key.raw)))
        if val == 0u64 {
            free_raw(scratch.raw())
            return 0u64
        }
        MacGfx.msg_value_get(f_msg, pv(val), pv(sel_gv), m_at<()>(scratch.raw()), std.ffi.CULong.from_u64(32u64))
        let frame = m_at<NsRect>(scratch.raw()).read()
        free_raw(scratch.raw())
        RawObjc.point_void(f_msg, pv(st.window.raw), pv(sel_tok(std.ffi.cstr_static("setFrameOrigin:"))), frame.x + dx.to_f64(), frame.y - dy.to_f64())
        1u64
    }
    }
}
NEWV10

}

# v11: explicit zoom toggle using the window frame and NSScreen.visibleFrame
# (NSWindow zoom: is a no-op for the full-size-content frameless window).
if (index($src, $marker_v11) < 0 && index($src, $marker_v12) < 0 && index($src, $marker_v13) < 0 && index($src, $marker_v14) < 0 && index($src, $marker_v15) < 0 && index($src, $marker_v16) < 0 && index($src, $marker_v17) < 0 && index($src, $marker_v18) < 0 && index($src, $marker_v19) < 0 && index($src, $marker_v20) < 0 && index($src, $marker_v21) < 0 && index($src, $marker_v22) < 0 && index($src, $marker_v23) < 0 && index($src, $marker_v24) < 0 && index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

replace_once(<<'OLDV11', <<'NEWV11', 'v11 marker');
// rterm mac-host patch v10: resize, chords, icon pack images, layers, blur, custom mono font, clipboard and frameless chrome.
OLDV11
// rterm mac-host patch v11: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome and explicit zoom.
NEWV11

replace_once(<<'OLDV11', <<'NEWV11', 'v11 HostState zoom fields');
    pub closed: u32,
    pub events_len: u32,
OLDV11
    pub closed: u32,
    pub zoomed: bool,
    pub zoom_x: f64,
    pub zoom_y: f64,
    pub zoom_w: f64,
    pub zoom_h: f64,
    pub events_len: u32,
NEWV11

replace_once(<<'OLDV11', <<'NEWV11', 'v11 AppKit mainScreen');
    @objc("zoom:") fn zoom(win: ObjcId, sender: ObjcId);
}
OLDV11
    @objc("zoom:") fn zoom(win: ObjcId, sender: ObjcId);
    @objc("mainScreen") fn main_screen(cls: ObjcId) -> u64;
}
NEWV11

replace_once(<<'OLDV11', <<'NEWV11', 'v11 RawObjc frame setter');
    @indirect fn point_void(fp: u64, recv: std.ffi.Ptr<()>, sel: std.ffi.Ptr<()>, x: f64, y: f64);
}
OLDV11
    @indirect fn point_void(fp: u64, recv: std.ffi.Ptr<()>, sel: std.ffi.Ptr<()>, x: f64, y: f64);
    @indirect fn frame_void(fp: u64, recv: std.ffi.Ptr<()>, sel: std.ffi.Ptr<()>, move frame: NsRect, display: bool);
}
NEWV11

replace_once(<<'OLDV11', <<'NEWV11', 'v11 make_state zoom fields');
        closed: 0u32
        events_len: 0u32
OLDV11
        closed: 0u32
        zoomed: false
        zoom_x: 0.0
        zoom_y: 0.0
        zoom_w: 0.0
        zoom_h: 0.0
        events_len: 0u32
NEWV11

replace_once(<<'OLDV11', <<'NEWV11', 'v11 frame helper and custom zoom');
@c_fn("blood_ui_window_minimize")
OLDV11
fn ns_rect_for_key(obj: u64, key_name: std.ffi.CStr) -> NsRect needs { std.Unsafe, CLib, AppKit, MacGfx } {
    let empty = NsRect { x: 0.0, y: 0.0, w: 0.0, h: 0.0 }
    if obj == 0u64 { return empty }
    let f_msg = raw_msg_send()
    if f_msg == 0u64 { return empty }
    let scratch = cmalloc(32u64)
    if scratch.raw() == 0u64 { return empty }
    let key = AppKit.nsstring(CLib.get_class(std.ffi.cstr_static("NSString")), key_name)
    let sel_vk = sel_tok(std.ffi.cstr_static("valueForKey:"))
    let sel_gv = sel_tok(std.ffi.cstr_static("getValue:size:"))
    let val = opt_p(MacGfx.msg_obj_1(f_msg, pv(obj), pv(sel_vk), pv(key.raw)))
    if val == 0u64 {
        free_raw(scratch.raw())
        return empty
    }
    MacGfx.msg_value_get(f_msg, pv(val), pv(sel_gv), m_at<()>(scratch.raw()), std.ffi.CULong.from_u64(32u64))
    let out = m_at<NsRect>(scratch.raw()).read()
    free_raw(scratch.raw())
    out
}

@c_fn("blood_ui_window_minimize")
NEWV11

replace_once(<<'OLDV11', <<'NEWV11', 'v11 window zoom implementation');
@c_fn("blood_ui_window_zoom")
pub fn window_zoom(host: u64) -> u64 {
    provide { std.Unsafe, CLib, AppKit } {
        if host == 0u64 { return 0u64 }
        let pool = CLib.autorelease_pool_push()
        defer CLib.autorelease_pool_pop(pool)
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        if st.closed != 0u32 { return 0u64 }
        AppKit.zoom(st.window, st.window)
        1u64
    }
}
OLDV11
@c_fn("blood_ui_window_zoom")
pub fn window_zoom(host: u64) -> u64 {
    provide { std.Unsafe } {
    provide { CLib, AppKit, MacGfx, RawObjc } {
        if host == 0u64 { return 0u64 }
        let pool = CLib.autorelease_pool_push()
        defer CLib.autorelease_pool_pop(pool)
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        if st.closed != 0u32 || st.window.raw == 0u64 { return 0u64 }
        let f_msg = raw_msg_send()
        if f_msg == 0u64 { return 0u64 }
        let sel_set = sel_tok(std.ffi.cstr_static("setFrame:display:"))
        if st.zoomed {
            let restore = NsRect { x: st.zoom_x, y: st.zoom_y, w: st.zoom_w, h: st.zoom_h }
            RawObjc.frame_void(f_msg, pv(st.window.raw), pv(sel_set), move restore, true)
            let cur = sp.read()
            cur.zoomed = false
            sp.write(cur)
            return 1u64
        }
        let frame = ns_rect_for_key(st.window.raw, std.ffi.cstr_static("frame"))
        if !(frame.w > 1.0) || !(frame.h > 1.0) { return 0u64 }
        let screen_raw = opt_p(MacGfx.msg_u64_0(f_msg, pv(st.window.raw), pv(sel_tok(std.ffi.cstr_static("screen")))))
        let scr = if screen_raw != 0u64 { screen_raw } else { AppKit.main_screen(CLib.get_class(std.ffi.cstr_static("NSScreen"))) }
        if scr == 0u64 { return 0u64 }
        let visible = ns_rect_for_key(scr, std.ffi.cstr_static("visibleFrame"))
        if !(visible.w > 1.0) || !(visible.h > 1.0) { return 0u64 }
        st.zoom_x = frame.x
        st.zoom_y = frame.y
        st.zoom_w = frame.w
        st.zoom_h = frame.h
        st.zoomed = true
        sp.write(st)
        RawObjc.frame_void(f_msg, pv(st.window.raw), pv(sel_set), move visible, true)
        1u64
    }
    }
}
NEWV11

}

# v12: screen-global pointer window dragging (avoids local-coordinate feedback shake).
if (index($src, $marker_v12) < 0 && index($src, $marker_v13) < 0 && index($src, $marker_v14) < 0 && index($src, $marker_v15) < 0 && index($src, $marker_v16) < 0 && index($src, $marker_v17) < 0 && index($src, $marker_v18) < 0 && index($src, $marker_v19) < 0 && index($src, $marker_v20) < 0 && index($src, $marker_v21) < 0 && index($src, $marker_v22) < 0 && index($src, $marker_v23) < 0 && index($src, $marker_v24) < 0 && index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

replace_once(<<'OLDV12', <<'NEWV12', 'v12 marker');
// rterm mac-host patch v11: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome and explicit zoom.
OLDV12
// rterm mac-host patch v12: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom and stable window dragging.
NEWV12

replace_once(<<'OLDV12', <<'NEWV12', 'v12 HostState drag fields');
    pub zoom_h: f64,
    pub events_len: u32,
OLDV12
    pub zoom_h: f64,
    pub drag_active: bool,
    pub drag_grab_x: f64,
    pub drag_grab_y: f64,
    pub events_len: u32,
NEWV12

replace_once(<<'OLDV12', <<'NEWV12', 'v12 make_state drag fields');
        zoom_h: 0.0
        events_len: 0u32
OLDV12
        zoom_h: 0.0
        drag_active: false
        drag_grab_x: 0.0
        drag_grab_y: 0.0
        events_len: 0u32
NEWV12

replace_once(<<'OLDV12', <<'NEWV12', 'v12 drag bindings');
@c_fn("blood_ui_post_event")
OLDV12
fn screen_mouse() -> NsPoint needs { std.Unsafe, CLib, MacGfx } {
    let zero = NsPoint { x: 0.0, y: 0.0 }
    let f_msg = raw_msg_send()
    if f_msg == 0u64 { return zero }
    let cls = CLib.get_class(std.ffi.cstr_static("NSEvent"))
    MacGfx.msg_point_0(f_msg, pv(cls.raw), pv(sel_tok(std.ffi.cstr_static("mouseLocation"))))
}

@c_fn("blood_ui_window_drag_begin")
pub fn window_drag_begin(host: u64) -> u64 {
    provide { std.Unsafe } {
    provide { CLib, AppKit, MacGfx } {
        if host == 0u64 { return 0u64 }
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        if st.closed != 0u32 || st.window.raw == 0u64 { return 0u64 }
        let frame = ns_rect_for_key(st.window.raw, std.ffi.cstr_static("frame"))
        let p = screen_mouse()
        st.drag_active = true
        st.drag_grab_x = p.x - frame.x
        st.drag_grab_y = p.y - frame.y
        sp.write(st)
        1u64
    }
    }
}

@c_fn("blood_ui_window_drag_step")
pub fn window_drag_step(host: u64) -> u64 {
    provide { std.Unsafe } {
    provide { CLib, AppKit, MacGfx, RawObjc } {
        if host == 0u64 { return 0u64 }
        let pool = CLib.autorelease_pool_push()
        defer CLib.autorelease_pool_pop(pool)
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        if st.closed != 0u32 || !st.drag_active || st.window.raw == 0u64 { return 0u64 }
        let f_msg = raw_msg_send()
        if f_msg == 0u64 { return 0u64 }
        let p = screen_mouse()
        let nx = p.x - st.drag_grab_x
        let ny = p.y - st.drag_grab_y
        RawObjc.point_void(f_msg, pv(st.window.raw), pv(sel_tok(std.ffi.cstr_static("setFrameOrigin:"))), nx, ny)
        1u64
    }
    }
}

@c_fn("blood_ui_window_drag_end")
pub fn window_drag_end(host: u64) -> u64 {
    provide { std.Unsafe } {
        if host == 0u64 { return 0u64 }
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        st.drag_active = false
        sp.write(st)
        1u64
    }
}

@c_fn("blood_ui_post_event")
NEWV12

}

# v13: stretch the presented frame with the NSImageView bounds during live resize
# so transitional frames never show a white margin/border around the content.
if (index($src, $marker_v13) < 0 && index($src, $marker_v14) < 0 && index($src, $marker_v15) < 0 && index($src, $marker_v16) < 0 && index($src, $marker_v17) < 0 && index($src, $marker_v18) < 0 && index($src, $marker_v19) < 0 && index($src, $marker_v20) < 0 && index($src, $marker_v21) < 0 && index($src, $marker_v22) < 0 && index($src, $marker_v23) < 0 && index($src, $marker_v24) < 0 && index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

replace_once(<<'OLDV13', <<'NEWV13', 'v13 marker');
// rterm mac-host patch v12: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom and stable window dragging.
OLDV13
// rterm mac-host patch v13: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, stable dragging and fill-scaling image view.
NEWV13

replace_once(<<'OLDV13', <<'NEWV13', 'v13 AppKit image scaling selector');
    @objc("mainScreen") fn main_screen(cls: ObjcId) -> u64;
}
OLDV13
    @objc("mainScreen") fn main_screen(cls: ObjcId) -> u64;
    @objc("setImageScaling:") fn set_image_scaling(view: ObjcId, mode: u64);
}
NEWV13

replace_once(<<'OLDV13', <<'NEWV13', 'v13 fill-scaling content view');
        AppKit.set_content_view(win, view)
        AppKit.order_front(win, win)
OLDV13
        AppKit.set_content_view(win, view)
        AppKit.set_image_scaling(view, 1u64)
        AppKit.order_front(win, win)
NEWV13

replace_once(<<'OLDV13', <<'NEWV13', 'v13 AppKit scroll selectors');
    @objc("setImageScaling:") fn set_image_scaling(view: ObjcId, mode: u64);
}
OLDV13
    @objc("setImageScaling:") fn set_image_scaling(view: ObjcId, mode: u64);
    @objc("scrollingDeltaX") fn scroll_dx(ev: ObjcId) -> f64;
    @objc("scrollingDeltaY") fn scroll_dy(ev: ObjcId) -> f64;
    @objc("hasPreciseScrollingDeltas") fn scroll_precise(ev: ObjcId) -> u64;
    @objc("phase") fn scroll_phase(ev: ObjcId) -> u64;
    @objc("momentumPhase") fn scroll_momentum(ev: ObjcId) -> u64;
}
NEWV13

replace_once(<<'OLDV13', <<'NEWV13', 'v13 scroll phase mapping');
fn translate_mods(flags: u64) -> u32 {
OLDV13
fn map_scroll_phase(raw: u64) -> u32 {
    if (raw & 32u64) != 0u64 { return 1u32 }
    if (raw & 1u64) != 0u64 { return 2u32 }
    if (raw & 4u64) != 0u64 { return 3u32 }
    if (raw & 2u64) != 0u64 { return 4u32 }
    if (raw & 8u64) != 0u64 { return 5u32 }
    if (raw & 16u64) != 0u64 { return 6u32 }
    0u32
}

fn translate_mods(flags: u64) -> u32 {
NEWV13

replace_once(<<'OLDV13', <<'NEWV13', 'v13 scrollWheel event branch');
            } else if t == 10u64 || t == 11u64 {
OLDV13
            } else if t == 22u64 && st.events_len < 8u32 {
                let base_mods = translate_mods(AppKit.ev_mods(ev))
                let dx_pt = AppKit.scroll_dx(ev)
                let dy_pt = AppKit.scroll_dy(ev)
                let raw_dx = (dx_pt * 16.0).to_i32()
                let raw_dy = (dy_pt * 16.0).to_i32()
                let dx_wire = if raw_dx == 0i32 && dx_pt > 0.0 { 1i32 } else if raw_dx == 0i32 && dx_pt < 0.0 { -1i32 } else { raw_dx }
                let dy_wire = if raw_dy == 0i32 && dy_pt > 0.0 { 1i32 } else if raw_dy == 0i32 && dy_pt < 0.0 { -1i32 } else { raw_dy }
                if dx_wire != 0i32 || dy_wire != 0i32 {
                    let precise = (AppKit.scroll_precise(ev) & 1u64) != 0u64
                    let phase = map_scroll_phase(AppKit.scroll_phase(ev))
                    let momentum = map_scroll_phase(AppKit.scroll_momentum(ev))
                    let wmods = base_mods | (phase << 16u32) | (momentum << 19u32) | (if precise { 0x00400000u32 } else { 0u32 })
                    st.events[st.events_len.to_u64()] = HostEvent { kind: 6u32, mods: wmods, a: dx_wire, b: dy_wire, t_ns: CLib.clock_gettime_nsec_np(6u32) }
                    st.events_len += 1u32
                    total += 1u64
                }
            } else if t == 10u64 || t == 11u64 {
NEWV13

}

# v14: custom non-blocking edge resize on macOS so the app keeps rendering during
# drags; top bar reflows normally while only the terminal preview stretches, and
# the stale NSImageView image is never stretched over the whole window.
if (index($src, $marker_v14) < 0 && index($src, $marker_v15) < 0 && index($src, $marker_v16) < 0 && index($src, $marker_v17) < 0 && index($src, $marker_v18) < 0 && index($src, $marker_v19) < 0 && index($src, $marker_v20) < 0 && index($src, $marker_v21) < 0 && index($src, $marker_v22) < 0 && index($src, $marker_v23) < 0 && index($src, $marker_v24) < 0 && index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

replace_once(<<'OLDV14', <<'NEWV14', 'v14 marker');
// rterm mac-host patch v13: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, stable dragging and fill-scaling image view.
OLDV14
// rterm mac-host patch v14: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, stable dragging, scroll and live edge resize.
NEWV14

replace_once(<<'OLDV14', <<'NEWV14', 'v14 HostState resize fields');
    pub drag_grab_y: f64,
    pub events_len: u32,
OLDV14
    pub drag_grab_y: f64,
    pub resize_active: bool,
    pub resize_edges: u32,
    pub resize_x: f64,
    pub resize_y: f64,
    pub resize_w: f64,
    pub resize_h: f64,
    pub resize_mx: f64,
    pub resize_my: f64,
    pub events_len: u32,
NEWV14

replace_once(<<'OLDV14', <<'NEWV14', 'v14 make_state resize fields');
        drag_grab_y: 0.0
        events_len: 0u32
OLDV14
        drag_grab_y: 0.0
        resize_active: false
        resize_edges: 0u32
        resize_x: 0.0
        resize_y: 0.0
        resize_w: 0.0
        resize_h: 0.0
        resize_mx: 0.0
        resize_my: 0.0
        events_len: 0u32
NEWV14

replace_once(<<'OLDV14', <<'NEWV14', 'v14 AppKit resize/background selectors');
    @objc("momentumPhase") fn scroll_momentum(ev: ObjcId) -> u64;
}
OLDV14
    @objc("momentumPhase") fn scroll_momentum(ev: ObjcId) -> u64;
    @objc("setImageAlignment:") fn set_image_alignment(view: ObjcId, mode: u64);
    @objc("colorWithRed:green:blue:alpha:") fn color_red(cls: ObjcId, r: f64, g: f64, b: f64, a: f64) -> u64;
    @objc("setBackgroundColor:") fn set_background_color(win: ObjcId, color: ObjcId);
}
NEWV14

replace_once(<<'OLDV14', <<'NEWV14', 'v14 view scaling none dark bg');
        AppKit.set_content_view(win, view)
        AppKit.set_image_scaling(view, 1u64)
        AppKit.order_front(win, win)
OLDV14
        AppKit.set_content_view(win, view)
        AppKit.set_image_scaling(view, 3u64)
        AppKit.set_image_alignment(view, 2u64)
        let bgc = AppKit.color_red(CLib.get_class(std.ffi.cstr_static("NSColor")), 15.0 / 255.0, 17.0 / 255.0, 21.0 / 255.0, 1.0)
        if bgc != 0u64 { AppKit.set_background_color(win, ObjcId { raw: bgc }) }
        AppKit.order_front(win, win)
NEWV14

replace_once(<<'OLDV14', <<'NEWV14', 'v14 resize helpers');
fn screen_mouse() -> NsPoint needs { std.Unsafe, CLib, MacGfx } {
OLDV14
fn edge_bits(w: f32, h: f32, x: f32, y: f32) -> u32 {
    let margin = 7.0f32
    let bits = 0u32
    if x <= margin { bits = bits | 1u32 }
    if x >= w - margin { bits = bits | 2u32 }
    if y <= margin { bits = bits | 4u32 }
    if y >= h - margin { bits = bits | 8u32 }
    bits
}

fn set_window_frame_raw(win: u64, move frame: NsRect) needs { std.Unsafe, CLib, RawObjc } {
    let f_msg = raw_msg_send()
    if f_msg != 0u64 {
        RawObjc.frame_void(f_msg, pv(win), pv(sel_tok(std.ffi.cstr_static("setFrame:display:"))), move frame, true)
    }
}

fn screen_mouse() -> NsPoint needs { std.Unsafe, CLib, MacGfx } {
NEWV14

replace_once(<<'OLDV14', <<'NEWV14', 'v14 pump_events resize_event flag');
            let ev = ObjcId { raw: ev_raw }
            let t = AppKit.ev_type(ev)
            if t == 1u64 || t == 2u64 || t == 5u64 || t == 6u64 {
OLDV14
            let ev = ObjcId { raw: ev_raw }
            let t = AppKit.ev_type(ev)
            let resize_event = false
            if t == 1u64 || t == 2u64 || t == 5u64 || t == 6u64 {
NEWV14

replace_once(<<'OLDV14', <<'NEWV14', 'v14 pump_events custom resize branch');
            if t == 1u64 || t == 2u64 || t == 5u64 || t == 6u64 {
                if st.events_len < 8u32 {
                    let packed = mouse_pos_blood(host, ev.raw)
                    let x = (packed & 0xFFFFFFFFu64).to_u32().to_i32()
                    let y = (packed >> 32u64).to_u32().to_i32()
                    let kind: u32 = if t == 1u64 { 4u32 } else if t == 2u64 { 5u32 } else { 3u32 }
                    let mods = if t == 1u64 || t == 6u64 { translate_mods(AppKit.ev_mods(ev)) } else { 0u32 }
                    st.events[st.events_len.to_u64()] = HostEvent { kind, mods, a: x, b: y, t_ns: CLib.clock_gettime_nsec_np(6u32) }
                    st.events_len += 1u32
                    total += 1u64
                }
            } else if t == 22u64 && st.events_len < 8u32 {
OLDV14
            if t == 1u64 || t == 2u64 || t == 5u64 || t == 6u64 {
                if t == 1u64 && !st.resize_active {
                    let packed = mouse_pos_blood(host, ev.raw)
                    let px = (packed & 0xFFFFFFFFu64).to_u32().to_f32() / 16.0
                    let py = (packed >> 32u64).to_u32().to_f32() / 16.0
                    let edges = edge_bits(st.width.to_f32(), st.height.to_f32(), px, py)
                    if edges != 0u32 {
                        let frame = ns_rect_for_key(st.window.raw, std.ffi.cstr_static("frame"))
                        let p = screen_mouse()
                        st.resize_active = true
                        st.resize_edges = edges
                        st.resize_x = frame.x
                        st.resize_y = frame.y
                        st.resize_w = frame.w
                        st.resize_h = frame.h
                        st.resize_mx = p.x
                        st.resize_my = p.y
                        resize_event = true
                    }
                } else if st.resize_active {
                    if t == 2u64 {
                        st.resize_active = false
                        resize_event = true
                    } else if t == 6u64 || t == 5u64 {
                        let p = screen_mouse()
                        let dx = p.x - st.resize_mx
                        let dy = p.y - st.resize_my
                        let nx = st.resize_x
                        let ny = st.resize_y
                        let nw = st.resize_w
                        let nh = st.resize_h
                        if (st.resize_edges & 1u32) != 0u32 {
                            nx = st.resize_x + dx
                            nw = st.resize_w - dx
                        }
                        if (st.resize_edges & 2u32) != 0u32 {
                            nw = st.resize_w + dx
                        }
                        if (st.resize_edges & 4u32) != 0u32 {
                            nh = st.resize_h + dy
                        }
                        if (st.resize_edges & 8u32) != 0u32 {
                            ny = st.resize_y + dy
                            nh = st.resize_h - dy
                        }
                        let min_w = 360.0
                        let min_h = 240.0
                        if nw < min_w {
                            if (st.resize_edges & 1u32) != 0u32 { nx = st.resize_x + st.resize_w - min_w }
                            nw = min_w
                        }
                        if nh < min_h {
                            if (st.resize_edges & 8u32) != 0u32 { ny = st.resize_y + st.resize_h - min_h }
                            nh = min_h
                        }
                        set_window_frame_raw(st.window.raw, NsRect { x: nx, y: ny, w: nw, h: nh })
                        st.width = nw
                        st.height = nh
                        resize_event = true
                    }
                }
                if !resize_event && st.events_len < 8u32 {
                    let packed = mouse_pos_blood(host, ev.raw)
                    let x = (packed & 0xFFFFFFFFu64).to_u32().to_i32()
                    let y = (packed >> 32u64).to_u32().to_i32()
                    let kind: u32 = if t == 1u64 { 4u32 } else if t == 2u64 { 5u32 } else { 3u32 }
                    let mods = if t == 1u64 || t == 6u64 { translate_mods(AppKit.ev_mods(ev)) } else { 0u32 }
                    st.events[st.events_len.to_u64()] = HostEvent { kind, mods, a: x, b: y, t_ns: CLib.clock_gettime_nsec_np(6u32) }
                    st.events_len += 1u32
                    total += 1u64
                }
            } else if t == 22u64 && st.events_len < 8u32 {
NEWV14

replace_once(<<'OLDV14', <<'NEWV14', 'v14 skip AppKit mouse event during resize');
            if !(t == 10u64 || t == 11u64) {
                AppKit.send_event(app, ev)
            }
OLDV14
            if !(t == 10u64 || t == 11u64) && !resize_event {
                AppKit.send_event(app, ev)
            }
NEWV14


replace_once(<<'OLDV14', <<'NEWV14', 'v14 pump_events RawObjc');
fn pump_events(host: u64) -> u64 needs { std.Unsafe, std.mem.Arena, CLib, AppKit, MacGfx } {
OLDV14
fn pump_events(host: u64) -> u64 needs { std.Unsafe, std.mem.Arena, CLib, AppKit, MacGfx, RawObjc } {
NEWV14

replace_once(<<'OLDV14', <<'NEWV14', 'v14 poll RawObjc');
    provide { CLib, AppKit, MacGfx, std.mem.Arena } {
        if host == 0u64 { return 0u64 }
        let _ = pump_events(host)
OLDV14
    provide { CLib, AppKit, MacGfx, std.mem.Arena, RawObjc } {
        if host == 0u64 { return 0u64 }
        let _ = pump_events(host)
NEWV14

}

# v15: do not let AppKit scale the previous rendered frame (header included) to
# the new view bounds, and disable the native resizable style so edge drags stay
# on our non-blocking custom resize path where every size change renders the app.
if (index($src, $marker_v15) < 0 && index($src, $marker_v16) < 0 && index($src, $marker_v17) < 0 && index($src, $marker_v18) < 0 && index($src, $marker_v19) < 0 && index($src, $marker_v20) < 0 && index($src, $marker_v21) < 0 && index($src, $marker_v22) < 0 && index($src, $marker_v23) < 0 && index($src, $marker_v24) < 0 && index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

replace_once(<<'OLDV15', <<'NEWV15', 'v15 marker');
// rterm mac-host patch v14: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, stable dragging, scroll and live edge resize.
OLDV15
// rterm mac-host patch v15: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, stable dragging, scroll and custom-only edge resize without frame scaling.
NEWV15

replace_once(<<'OLDV15', <<'NEWV15', 'v15 disable native resizable style mask');
std.ffi.CULong.from_u64(32783u64), std.ffi.CULong.from_u64(2u64), 0i32))
OLDV15
std.ffi.CULong.from_u64(32775u64), std.ffi.CULong.from_u64(2u64), 0i32))
NEWV15

replace_once(<<'OLDV15', <<'NEWV15', 'v15 image view never scales stale frame');
        AppKit.set_image_scaling(view, 3u64)
        AppKit.set_image_alignment(view, 2u64)
OLDV15
        AppKit.set_image_scaling(view, 2u64)
        AppKit.set_image_alignment(view, 2u64)
NEWV15

}


# v16: keep window moves responsive by driving the frame origin from host polls
# while a header drag is active and suppress redundant move redraws; restore the
# edge resize cursor; add double-click header zoom binding in the app UI.
if (index($src, $marker_v16) < 0 && index($src, $marker_v17) < 0 && index($src, $marker_v18) < 0 && index($src, $marker_v19) < 0 && index($src, $marker_v20) < 0 && index($src, $marker_v21) < 0 && index($src, $marker_v22) < 0 && index($src, $marker_v23) < 0 && index($src, $marker_v24) < 0 && index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

replace_once(<<'OLDV16', <<'NEWV16', 'v16 marker');
// rterm mac-host patch v15: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, stable dragging, scroll and custom-only edge resize without frame scaling.
OLDV16
// rterm mac-host patch v16: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, edge cursors and custom-only edge resize.
NEWV16

replace_once(<<'OLDV16', <<'NEWV16', 'v16 HostState cursor kind');
    pub resize_my: f64,
    pub events_len: u32,
OLDV16
    pub resize_my: f64,
    pub cursor_kind: u32,
    pub events_len: u32,
NEWV16

replace_once(<<'OLDV16', <<'NEWV16', 'v16 make_state cursor kind');
        resize_my: 0.0
        events_len: 0u32
OLDV16
        resize_my: 0.0
        cursor_kind: 0u32
        events_len: 0u32
NEWV16

replace_once(<<'OLDV16', <<'NEWV16', 'v16 AppKit cursor and button selectors');
    @objc("momentumPhase") fn scroll_momentum(ev: ObjcId) -> u64;
    @objc("setImageAlignment:") fn set_image_alignment(view: ObjcId, mode: u64);
OLDV16
    @objc("momentumPhase") fn scroll_momentum(ev: ObjcId) -> u64;
    @objc("pressedMouseButtons") fn pressed_mouse_buttons(cls: ObjcId) -> u64;
    @objc("arrowCursor") fn arrow_cursor(cls: ObjcId) -> ObjcId;
    @objc("resizeLeftRightCursor") fn resize_lr_cursor(cls: ObjcId) -> ObjcId;
    @objc("resizeUpDownCursor") fn resize_ud_cursor(cls: ObjcId) -> ObjcId;
    @objc("set") fn cursor_set(cursor: ObjcId);
    @objc("setImageAlignment:") fn set_image_alignment(view: ObjcId, mode: u64);
NEWV16

replace_once(<<'OLDV16', <<'NEWV16', 'v16 suppress drag move flood');
                if !resize_event && st.events_len < 8u32 {
                    let packed = mouse_pos_blood(host, ev.raw)
OLDV16
                let suppress_drag_move = st.drag_active && (t == 5u64 || t == 6u64)
                if !resize_event && !suppress_drag_move && st.events_len < 8u32 {
                    let packed = mouse_pos_blood(host, ev.raw)
NEWV16

replace_once(<<'OLDV16', <<'NEWV16', 'v16 host drag pump and edge cursor');
        AppKit.update_windows(app)
OLDV16
        if st.closed == 0u32 && st.window.raw != 0u64 {
            if st.drag_active {
                let ne_cls = CLib.get_class(std.ffi.cstr_static("NSEvent"))
                if (AppKit.pressed_mouse_buttons(ne_cls) & 1u64) == 0u64 {
                    st.drag_active = false
                } else {
                    let f_msg = raw_msg_send()
                    if f_msg != 0u64 {
                        let p = screen_mouse()
                        RawObjc.point_void(f_msg, pv(st.window.raw), pv(sel_tok(std.ffi.cstr_static("setFrameOrigin:"))), p.x - st.drag_grab_x, p.y - st.drag_grab_y)
                    }
                }
            }
            let frame = ns_rect_for_key(st.window.raw, std.ffi.cstr_static("frame"))
            let p = screen_mouse()
            let lx = p.x - frame.x
            let ly_top = (frame.y + frame.h) - p.y
            let inside = lx >= 0.0 && lx <= frame.w && ly_top >= 0.0 && ly_top <= frame.h
            let desired = 0u32
            if st.resize_active {
                if (st.resize_edges & 3u32) != 0u32 { desired = 1u32 } else if (st.resize_edges & 12u32) != 0u32 { desired = 2u32 }
            } else if inside {
                let edges = edge_bits(frame.w.to_f32(), frame.h.to_f32(), lx.to_f32(), ly_top.to_f32())
                if (edges & 3u32) != 0u32 { desired = 1u32 } else if (edges & 12u32) != 0u32 { desired = 2u32 }
            }
            if desired != st.cursor_kind {
                let cls = CLib.get_class(std.ffi.cstr_static("NSCursor"))
                let cur = if desired == 1u32 { AppKit.resize_lr_cursor(cls) } else if desired == 2u32 { AppKit.resize_ud_cursor(cls) } else { AppKit.arrow_cursor(cls) }
                if cur.raw != 0u64 { AppKit.cursor_set(cur) }
                st.cursor_kind = desired
            }
        }
        AppKit.update_windows(app)
NEWV16

}


# v17: stop forwarding mouse events to AppKit (which started a conflicting
# native titlebar drag and made top-edge zoom snap back), activate the window
# explicitly on mouse down, and snap-maximize when a custom header drag ends at
# the top screen edge.
if (index($src, $marker_v17) < 0 && index($src, $marker_v18) < 0 && index($src, $marker_v19) < 0 && index($src, $marker_v20) < 0 && index($src, $marker_v21) < 0 && index($src, $marker_v22) < 0 && index($src, $marker_v23) < 0 && index($src, $marker_v24) < 0 && index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

replace_once(<<'OLDV17', <<'NEWV17', 'v17 marker');
// rterm mac-host patch v16: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, edge cursors and custom-only edge resize.
OLDV17
// rterm mac-host patch v17: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors and custom-only edge resize.
NEWV17

replace_once(<<'OLDV17', <<'NEWV17', 'v17 AppKit activate selector');
    @objc("updateWindows") fn update_windows(app: ObjcId);
OLDV17
    @objc("updateWindows") fn update_windows(app: ObjcId);
    @objc("activateIgnoringOtherApps:") fn activate_ignoring(app: ObjcId, flag: bool);
NEWV17

replace_once(<<'OLDV17', <<'NEWV17', 'v17 drag begin save restore frame');
        let p = screen_mouse()
        st.drag_active = true
        st.drag_grab_x = p.x - frame.x
        st.drag_grab_y = p.y - frame.y
OLDV17
        let p = screen_mouse()
        if !st.zoomed {
            st.zoom_x = frame.x
            st.zoom_y = frame.y
            st.zoom_w = frame.w
            st.zoom_h = frame.h
        }
        st.drag_active = true
        st.drag_grab_x = p.x - frame.x
        st.drag_grab_y = p.y - frame.y
NEWV17

replace_once(<<'OLDV17', <<'NEWV17', 'v17 activate on mouse down');
            let t = AppKit.ev_type(ev)
            let resize_event = false
OLDV17
            let t = AppKit.ev_type(ev)
            if t == 1u64 {
                AppKit.activate_ignoring(app, true)
            }
            let resize_event = false
NEWV17

replace_once(<<'OLDV17', <<'NEWV17', 'v17 stop AppKit mouse event forward');
            if !(t == 10u64 || t == 11u64) && !resize_event {
                AppKit.send_event(app, ev)
            }
OLDV17
            if !(t == 10u64 || t == 11u64 || t == 1u64 || t == 2u64 || t == 5u64 || t == 6u64 || t == 22u64) && !resize_event {
                AppKit.send_event(app, ev)
            }
NEWV17

replace_once(<<'OLDV17', <<'NEWV17', 'v17 top edge snap maximize on drag release');
                if (AppKit.pressed_mouse_buttons(ne_cls) & 1u64) == 0u64 {
                    st.drag_active = false
                } else {
                    let f_msg = raw_msg_send()
                    if f_msg != 0u64 {
                        let p = screen_mouse()
                        RawObjc.point_void(f_msg, pv(st.window.raw), pv(sel_tok(std.ffi.cstr_static("setFrameOrigin:"))), p.x - st.drag_grab_x, p.y - st.drag_grab_y)
                    }
                }
OLDV17
                if (AppKit.pressed_mouse_buttons(ne_cls) & 1u64) == 0u64 {
                    st.drag_active = false
                    if !st.zoomed {
                        let f_msg = raw_msg_send()
                        if f_msg != 0u64 {
                            let p = screen_mouse()
                            let screen_raw = opt_p(MacGfx.msg_u64_0(f_msg, pv(st.window.raw), pv(sel_tok(std.ffi.cstr_static("screen")))))
                            let scr = if screen_raw != 0u64 { screen_raw } else { AppKit.main_screen(CLib.get_class(std.ffi.cstr_static("NSScreen"))) }
                            if scr != 0u64 {
                                let sframe = ns_rect_for_key(scr, std.ffi.cstr_static("frame"))
                                let visible = ns_rect_for_key(scr, std.ffi.cstr_static("visibleFrame"))
                                let top = sframe.y + sframe.h
                                if visible.w > 1.0 && visible.h > 1.0 && p.x >= sframe.x && p.x <= sframe.x + sframe.w && p.y >= top - 8.0 {
                                    st.zoomed = true
                                    set_window_frame_raw(st.window.raw, move visible)
                                    st.width = visible.w
                                    st.height = visible.h
                                }
                            }
                        }
                    }
                } else {
                    let f_msg = raw_msg_send()
                    if f_msg != 0u64 {
                        let p = screen_mouse()
                        RawObjc.point_void(f_msg, pv(st.window.raw), pv(sel_tok(std.ffi.cstr_static("setFrameOrigin:"))), p.x - st.drag_grab_x, p.y - st.drag_grab_y)
                    }
                }
NEWV17

}


# v18: also key/order the window on mouse down after no longer forwarding the
# click to AppKit, so clicking an inactive window still focuses it reliably.
if (index($src, $marker_v18) < 0 && index($src, $marker_v19) < 0 && index($src, $marker_v20) < 0 && index($src, $marker_v21) < 0 && index($src, $marker_v22) < 0 && index($src, $marker_v23) < 0 && index($src, $marker_v24) < 0 && index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

replace_once(<<'OLDV18', <<'NEWV18', 'v18 marker');
// rterm mac-host patch v17: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors and custom-only edge resize.
OLDV18
// rterm mac-host patch v18: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation and custom-only edge resize.
NEWV18

replace_once(<<'OLDV18', <<'NEWV18', 'v18 order front on mouse down');
            if t == 1u64 {
                AppKit.activate_ignoring(app, true)
            }
OLDV18
            if t == 1u64 {
                AppKit.activate_ignoring(app, true)
                AppKit.order_front(st.window, st.window)
            }
NEWV18

}


# v19: render in the display's native color space with BGRA little-endian
# premultiplied-first pixels so CoreAnimation can adopt the frame bitmap directly
# without the full-frame vImage color/format conversion on every present.
if (index($src, $marker_v19) < 0 && index($src, $marker_v20) < 0 && index($src, $marker_v21) < 0 && index($src, $marker_v22) < 0 && index($src, $marker_v23) < 0 && index($src, $marker_v24) < 0 && index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

replace_once(<<'OLDV19', <<'NEWV19', 'v19 marker');
// rterm mac-host patch v18: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation and custom-only edge resize.
OLDV19
// rterm mac-host patch v19: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames and custom-only edge resize.
NEWV19

replace_once(<<'OLDV19', <<'NEWV19', 'v19 RenderState display color space');
    pub cg_bitmap_ctx_create: u64 = 0u64
OLDV19
    pub cg_bitmap_ctx_create: u64 = 0u64
    pub cg_main_display_id: u64 = 0u64
    pub cg_display_copy_space: u64 = 0u64
NEWV19

replace_once(<<'OLDV19', <<'NEWV19', 'v19 MacGfx display color space bindings');
    @indirect fn color_space_create(fp: u64) -> Option<std.ffi.Ptr<()>>;
OLDV19
    @indirect fn color_space_create(fp: u64) -> Option<std.ffi.Ptr<()>>;
    @indirect fn main_display_id(fp: u64) -> u32;
    @indirect fn display_copy_color_space(fp: u64, display: u32) -> Option<std.ffi.Ptr<()>>;
NEWV19

replace_once(<<'OLDV19', <<'NEWV19', 'v19 resolve display color space');
    rs.cg_color_space = dlsym_tok(lib_cg, std.ffi.cstr_static("CGColorSpaceCreateDeviceRGB"))
    rs.cg_bitmap_ctx_create = dlsym_tok(lib_cg, std.ffi.cstr_static("CGBitmapContextCreate"))
OLDV19
    rs.cg_color_space = dlsym_tok(lib_cg, std.ffi.cstr_static("CGColorSpaceCreateDeviceRGB"))
    rs.cg_bitmap_ctx_create = dlsym_tok(lib_cg, std.ffi.cstr_static("CGBitmapContextCreate"))
    rs.cg_main_display_id = dlsym_tok(lib_cg, std.ffi.cstr_static("CGMainDisplayID"))
    rs.cg_display_copy_space = dlsym_tok(lib_cg, std.ffi.cstr_static("CGDisplayCopyColorSpace"))
NEWV19

replace_once(<<'OLDV19', <<'NEWV19', 'v19 use display color space and native BGRA');
    rs.space = opt_p(MacGfx.color_space_create(rs.cg_color_space))
    if rs.space == 0u64 { return rs }
    let pw = w * 2u64
    let ph = h * 2u64
    rs.ctx = opt_p(MacGfx.bitmap_ctx_create(rs.cg_bitmap_ctx_create, Option<std.ffi.MutPtr<()>>.None, std.ffi.CSize.from_u64(pw), std.ffi.CSize.from_u64(ph), std.ffi.CSize.from_u64(8u64), std.ffi.CSize.from_u64(0u64), pv(rs.space), 1u32 | (4u32 << 12u32)))
OLDV19
    let display_space = if rs.cg_main_display_id != 0u64 && rs.cg_display_copy_space != 0u64 {
        let did = MacGfx.main_display_id(rs.cg_main_display_id)
        opt_p(MacGfx.display_copy_color_space(rs.cg_display_copy_space, did))
    } else {
        0u64
    }
    rs.space = if display_space != 0u64 { display_space } else { opt_p(MacGfx.color_space_create(rs.cg_color_space)) }
    if rs.space == 0u64 { return rs }
    let pw = w * 2u64
    let ph = h * 2u64
    rs.ctx = opt_p(MacGfx.bitmap_ctx_create(rs.cg_bitmap_ctx_create, Option<std.ffi.MutPtr<()>>.None, std.ffi.CSize.from_u64(pw), std.ffi.CSize.from_u64(ph), std.ffi.CSize.from_u64(8u64), std.ffi.CSize.from_u64(0u64), pv(rs.space), 2u32 | (3u32 << 12u32)))
NEWV19

replace_once(<<'OLDV19', <<'NEWV19', 'v19 blur context native BGRA');
            blur_ctx = opt_p(MacGfx.bitmap_ctx_create(rs.cg_bitmap_ctx_create, Option<std.ffi.MutPtr<()>>.None, std.ffi.CSize.from_u64(bw), std.ffi.CSize.from_u64(bh), std.ffi.CSize.from_u64(8u64), std.ffi.CSize.from_u64(0u64), pv(rs.space), 1u32 | (4u32 << 12u32)))
OLDV19
            blur_ctx = opt_p(MacGfx.bitmap_ctx_create(rs.cg_bitmap_ctx_create, Option<std.ffi.MutPtr<()>>.None, std.ffi.CSize.from_u64(bw), std.ffi.CSize.from_u64(bh), std.ffi.CSize.from_u64(8u64), std.ffi.CSize.from_u64(0u64), pv(rs.space), 2u32 | (3u32 << 12u32)))
NEWV19

}


# v20: some display color spaces cannot create an 8-bit bitmap context; fall
# back to DeviceRGB + native BGRA and finally the historical RGBA format instead
# of leaving RenderState.ctx null (which showed a black window).
if (index($src, $marker_v20) < 0 && index($src, $marker_v21) < 0 && index($src, $marker_v22) < 0 && index($src, $marker_v23) < 0 && index($src, $marker_v24) < 0 && index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

replace_once(<<'OLDV20', <<'NEWV20', 'v20 marker');
// rterm mac-host patch v19: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames and custom-only edge resize.
OLDV20
// rterm mac-host patch v20: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback and custom-only edge resize.
NEWV20

replace_once(<<'OLDV20', <<'NEWV20', 'v20 bitmap context fallback');
    let display_space = if rs.cg_main_display_id != 0u64 && rs.cg_display_copy_space != 0u64 {
        let did = MacGfx.main_display_id(rs.cg_main_display_id)
        opt_p(MacGfx.display_copy_color_space(rs.cg_display_copy_space, did))
    } else {
        0u64
    }
    rs.space = if display_space != 0u64 { display_space } else { opt_p(MacGfx.color_space_create(rs.cg_color_space)) }
    if rs.space == 0u64 { return rs }
    let pw = w * 2u64
    let ph = h * 2u64
    rs.ctx = opt_p(MacGfx.bitmap_ctx_create(rs.cg_bitmap_ctx_create, Option<std.ffi.MutPtr<()>>.None, std.ffi.CSize.from_u64(pw), std.ffi.CSize.from_u64(ph), std.ffi.CSize.from_u64(8u64), std.ffi.CSize.from_u64(0u64), pv(rs.space), 2u32 | (3u32 << 12u32)))
    if rs.ctx == 0u64 { return rs }
OLDV20
    let display_space = if rs.cg_main_display_id != 0u64 && rs.cg_display_copy_space != 0u64 {
        let did = MacGfx.main_display_id(rs.cg_main_display_id)
        opt_p(MacGfx.display_copy_color_space(rs.cg_display_copy_space, did))
    } else {
        0u64
    }
    let using_display = display_space != 0u64
    rs.space = if using_display { display_space } else { opt_p(MacGfx.color_space_create(rs.cg_color_space)) }
    if rs.space == 0u64 { return rs }
    let pw = w * 2u64
    let ph = h * 2u64
    rs.ctx = opt_p(MacGfx.bitmap_ctx_create(rs.cg_bitmap_ctx_create, Option<std.ffi.MutPtr<()>>.None, std.ffi.CSize.from_u64(pw), std.ffi.CSize.from_u64(ph), std.ffi.CSize.from_u64(8u64), std.ffi.CSize.from_u64(0u64), pv(rs.space), 2u32 | (3u32 << 12u32)))
    if rs.ctx == 0u64 && using_display {
        MacGfx.cf_release(rs.cf_release, pv(rs.space))
        rs.space = opt_p(MacGfx.color_space_create(rs.cg_color_space))
        if rs.space != 0u64 {
            rs.ctx = opt_p(MacGfx.bitmap_ctx_create(rs.cg_bitmap_ctx_create, Option<std.ffi.MutPtr<()>>.None, std.ffi.CSize.from_u64(pw), std.ffi.CSize.from_u64(ph), std.ffi.CSize.from_u64(8u64), std.ffi.CSize.from_u64(0u64), pv(rs.space), 2u32 | (3u32 << 12u32)))
        }
    }
    if rs.ctx == 0u64 {
        if rs.space != 0u64 {
            MacGfx.cf_release(rs.cf_release, pv(rs.space))
        }
        rs.space = opt_p(MacGfx.color_space_create(rs.cg_color_space))
        if rs.space != 0u64 {
            rs.ctx = opt_p(MacGfx.bitmap_ctx_create(rs.cg_bitmap_ctx_create, Option<std.ffi.MutPtr<()>>.None, std.ffi.CSize.from_u64(pw), std.ffi.CSize.from_u64(ph), std.ffi.CSize.from_u64(8u64), std.ffi.CSize.from_u64(0u64), pv(rs.space), 1u32 | (4u32 << 12u32)))
        }
    }
    if rs.ctx == 0u64 { return rs }
NEWV20

}


# v21: kCGBitmapByteOrder32Little is (2 << 12), not (3 << 12); the latter is
# 16-bit big-endian and made CGBitmapContextCreate fail -> black window.
if (index($src, $marker_v21) < 0 && index($src, $marker_v22) < 0 && index($src, $marker_v23) < 0 && index($src, $marker_v24) < 0 && index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

replace_once(<<'OLDV21', <<'NEWV21', 'v21 marker');
// rterm mac-host patch v20: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback and custom-only edge resize.
OLDV21
// rterm mac-host patch v21: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback and custom-only edge resize.
NEWV21

replace_once(<<'OLDV21', <<'NEWV21', 'v21 main context BGRA32 little');
    rs.ctx = opt_p(MacGfx.bitmap_ctx_create(rs.cg_bitmap_ctx_create, Option<std.ffi.MutPtr<()>>.None, std.ffi.CSize.from_u64(pw), std.ffi.CSize.from_u64(ph), std.ffi.CSize.from_u64(8u64), std.ffi.CSize.from_u64(0u64), pv(rs.space), 2u32 | (3u32 << 12u32)))
    if rs.ctx == 0u64 && using_display {
OLDV21
    rs.ctx = opt_p(MacGfx.bitmap_ctx_create(rs.cg_bitmap_ctx_create, Option<std.ffi.MutPtr<()>>.None, std.ffi.CSize.from_u64(pw), std.ffi.CSize.from_u64(ph), std.ffi.CSize.from_u64(8u64), std.ffi.CSize.from_u64(0u64), pv(rs.space), 2u32 | (2u32 << 12u32)))
    if rs.ctx == 0u64 && using_display {
NEWV21

replace_once(<<'OLDV21', <<'NEWV21', 'v21 fallback context BGRA32 little');
            rs.ctx = opt_p(MacGfx.bitmap_ctx_create(rs.cg_bitmap_ctx_create, Option<std.ffi.MutPtr<()>>.None, std.ffi.CSize.from_u64(pw), std.ffi.CSize.from_u64(ph), std.ffi.CSize.from_u64(8u64), std.ffi.CSize.from_u64(0u64), pv(rs.space), 2u32 | (3u32 << 12u32)))
        }
    }
    if rs.ctx == 0u64 {
OLDV21
            rs.ctx = opt_p(MacGfx.bitmap_ctx_create(rs.cg_bitmap_ctx_create, Option<std.ffi.MutPtr<()>>.None, std.ffi.CSize.from_u64(pw), std.ffi.CSize.from_u64(ph), std.ffi.CSize.from_u64(8u64), std.ffi.CSize.from_u64(0u64), pv(rs.space), 2u32 | (2u32 << 12u32)))
        }
    }
    if rs.ctx == 0u64 {
NEWV21

replace_once(<<'OLDV21', <<'NEWV21', 'v21 blur context BGRA32 little');
            blur_ctx = opt_p(MacGfx.bitmap_ctx_create(rs.cg_bitmap_ctx_create, Option<std.ffi.MutPtr<()>>.None, std.ffi.CSize.from_u64(bw), std.ffi.CSize.from_u64(bh), std.ffi.CSize.from_u64(8u64), std.ffi.CSize.from_u64(0u64), pv(rs.space), 2u32 | (3u32 << 12u32)))
OLDV21
            blur_ctx = opt_p(MacGfx.bitmap_ctx_create(rs.cg_bitmap_ctx_create, Option<std.ffi.MutPtr<()>>.None, std.ffi.CSize.from_u64(bw), std.ffi.CSize.from_u64(bh), std.ffi.CSize.from_u64(8u64), std.ffi.CSize.from_u64(0u64), pv(rs.space), 2u32 | (2u32 << 12u32)))
NEWV21

}


# v22: let dead-key composed characters win over named key codes (e.g. tilde
# dead key followed by space on ABNT2 must emit "~", not a plain space).
if (index($src, $marker_v22) < 0 && index($src, $marker_v23) < 0 && index($src, $marker_v24) < 0 && index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

replace_once(<<'OLDV22', <<'NEWV22', 'v22 marker');
// rterm mac-host patch v21: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback and custom-only edge resize.
OLDV22
// rterm mac-host patch v22: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback, dead-key composition and custom-only edge resize.
NEWV22

replace_once(<<'OLDV22', <<'NEWV22', 'v22 dead key composed text on space');
            } else if t == 10u64 || t == 11u64 {
                let code = AppKit.ev_keycode(ev)
                let kc = map_key(code)
                let mods = translate_mods(AppKit.ev_mods(ev))
                if kc != 0 && st.events_len < 8u32 {
                    let k: u32 = if t == 10u64 { 7u32 } else { 18u32 }
                    st.events[st.events_len.to_u64()] = HostEvent { kind: k, mods: mods, a: kc, b: code.to_i32(), t_ns: CLib.clock_gettime_nsec_np(6u32) }
                    st.events_len += 1u32
                    total += 1u64
                } else if t == 10u64 && st.events_len < 8u32 {
                    let scalar = event_text_scalar(host, ev.raw)
                    if scalar >= 32u32 && scalar != 127u32 && scalar < 0xF700u32 {
                        let chord = (mods & 0x9u32) != 0u32
                        if chord {
                            let ch: u32 = scalar
                            let ch: u32 = if ch >= 65u32 && ch <= 90u32 { ch + 32u32 } else { ch }
                            st.events[st.events_len.to_u64()] = HostEvent { kind: 7u32, mods: mods, a: ch.to_i32(), b: code.to_i32(), t_ns: CLib.clock_gettime_nsec_np(6u32) }
                        } else {
                            st.events[st.events_len.to_u64()] = HostEvent { kind: 8u32, mods: mods, a: 0i32, b: scalar.to_i32(), t_ns: CLib.clock_gettime_nsec_np(6u32) }
                        }
                        st.events_len += 1u32
                        total += 1u64
                    }
                }
            }
OLDV22
            } else if t == 10u64 || t == 11u64 {
                let code = AppKit.ev_keycode(ev)
                let kc = map_key(code)
                let mods = translate_mods(AppKit.ev_mods(ev))
                let scalar = if t == 10u64 { event_text_scalar(host, ev.raw) } else { 0u32 }
                let composed_text = scalar >= 32u32 && scalar != 127u32 && scalar < 0xF700u32 && (kc == 0i32 || (kc == 32i32 && scalar != 32u32))
                if kc != 0 && !composed_text && st.events_len < 8u32 {
                    let k: u32 = if t == 10u64 { 7u32 } else { 18u32 }
                    st.events[st.events_len.to_u64()] = HostEvent { kind: k, mods: mods, a: kc, b: code.to_i32(), t_ns: CLib.clock_gettime_nsec_np(6u32) }
                    st.events_len += 1u32
                    total += 1u64
                } else if t == 10u64 && composed_text && st.events_len < 8u32 {
                    let chord = (mods & 0x9u32) != 0u32
                    if chord {
                        let ch: u32 = scalar
                        let ch: u32 = if ch >= 65u32 && ch <= 90u32 { ch + 32u32 } else { ch }
                        st.events[st.events_len.to_u64()] = HostEvent { kind: 7u32, mods: mods, a: ch.to_i32(), b: code.to_i32(), t_ns: CLib.clock_gettime_nsec_np(6u32) }
                    } else {
                        st.events[st.events_len.to_u64()] = HostEvent { kind: 8u32, mods: mods, a: 0i32, b: scalar.to_i32(), t_ns: CLib.clock_gettime_nsec_np(6u32) }
                    }
                    st.events_len += 1u32
                    total += 1u64
                }
            }
NEWV22

}


# v23: emit every scalar produced by a dead-key composition (e.g. "~/" or a
# composed accent run) instead of only the first scalar of NSEvent.characters.
if (index($src, $marker_v23) < 0 && index($src, $marker_v24) < 0 && index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

replace_once(<<'OLDV23', <<'NEWV23', 'v23 marker');
// rterm mac-host patch v22: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback, dead-key composition and custom-only edge resize.
OLDV23
// rterm mac-host patch v23: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback, full dead-key composition and custom-only edge resize.
NEWV23

replace_once(<<'OLDV23', <<'NEWV23', 'v23 event text pointer and scalar decoder');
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
    if ns == 0u64 { return 0u32 }
    let ptr = opt_p(MacGfx.msg_u64_0(rs.f_msg, pv(ns), pv(rs.sel_utf8_string)))
    if ptr == 0u64 { return 0u32 }
    let p: std.ffi.Ptr<u8> = std.ffi.Ptr.from_raw(ptr)
    let b0 = p.read()
    if b0 < 0x80u8 { return b0.to_u32() }
    if (b0 & 0xE0u8) == 0xC0u8 {
        let b1 = p.byte_add(1u64).read()
        return (((b0 & 0x1Fu8).to_u32() << 6u32) | (b1 & 0x3Fu8).to_u32())
    }
    if (b0 & 0xF0u8) == 0xE0u8 {
        let b1 = p.byte_add(1u64).read()
        let b2 = p.byte_add(2u64).read()
        return (((b0 & 0x0Fu8).to_u32() << 12u32) | ((b1 & 0x3Fu8).to_u32() << 6u32) | (b2 & 0x3Fu8).to_u32())
    }
    if (b0 & 0xF8u8) == 0xF0u8 {
        let b1 = p.byte_add(1u64).read()
        let b2 = p.byte_add(2u64).read()
        let b3 = p.byte_add(3u64).read()
        return (((b0 & 0x07u8).to_u32() << 18u32) | ((b1 & 0x3Fu8).to_u32() << 12u32) | ((b2 & 0x3Fu8).to_u32() << 6u32) | (b3 & 0x3Fu8).to_u32())
    }
    0u32
}
OLDV23
fn event_text_ptr(host: u64, ev: u64) -> u64 needs { std.Unsafe, MacGfx, CLib, AppKit } {
    if host == 0u64 { return 0u64 }
    let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
    let st = sp.read()
    if st.render == 0u64 { return 0u64 }
    let rs = read_render(st.render)
    if rs.f_msg == 0u64 || rs.sel_characters == 0u64 || rs.sel_utf8_string == 0u64 { return 0u64 }
    let raw_flags = AppKit.ev_mods(ObjcId { raw: ev })
    let chord = ((raw_flags >> 20u64) & 1u64) != 0u64 || ((raw_flags >> 18u64) & 1u64) != 0u64
    let chars_sel = if chord {
        sel_tok(std.ffi.cstr_static("charactersIgnoringModifiers"))
    } else {
        rs.sel_characters
    }
    let ns = opt_p(MacGfx.msg_u64_0(rs.f_msg, pv(ev), pv(chars_sel)))
    if ns == 0u64 { return 0u64 }
    opt_p(MacGfx.msg_u64_0(rs.f_msg, pv(ns), pv(rs.sel_utf8_string)))
}

fn event_text_scalar_at(ptr: u64, off: u64) -> (u32, u64) needs { std.Unsafe } {
    if ptr == 0u64 { return (0u32, 0u64) }
    let p: std.ffi.Ptr<u8> = std.ffi.Ptr.from_raw(ptr)
    let b0 = p.byte_add(off).read()
    if b0 == 0u8 { return (0u32, 0u64) }
    if b0 < 0x80u8 { return (b0.to_u32(), 1u64) }
    if (b0 & 0xE0u8) == 0xC0u8 {
        let b1 = p.byte_add(off + 1u64).read()
        return ((((b0 & 0x1Fu8).to_u32() << 6u32) | (b1 & 0x3Fu8).to_u32()), 2u64)
    }
    if (b0 & 0xF0u8) == 0xE0u8 {
        let b1 = p.byte_add(off + 1u64).read()
        let b2 = p.byte_add(off + 2u64).read()
        return ((((b0 & 0x0Fu8).to_u32() << 12u32) | ((b1 & 0x3Fu8).to_u32() << 6u32) | (b2 & 0x3Fu8).to_u32()), 3u64)
    }
    if (b0 & 0xF8u8) == 0xF0u8 {
        let b1 = p.byte_add(off + 1u64).read()
        let b2 = p.byte_add(off + 2u64).read()
        let b3 = p.byte_add(off + 3u64).read()
        return ((((b0 & 0x07u8).to_u32() << 18u32) | ((b1 & 0x3Fu8).to_u32() << 12u32) | ((b2 & 0x3Fu8).to_u32() << 6u32) | (b3 & 0x3Fu8).to_u32()), 4u64)
    }
    (0u32, 1u64)
}
NEWV23

replace_once(<<'OLDV23', <<'NEWV23', 'v23 emit all composed text scalars');
                let scalar = if t == 10u64 { event_text_scalar(host, ev.raw) } else { 0u32 }
                let composed_text = scalar >= 32u32 && scalar != 127u32 && scalar < 0xF700u32 && (kc == 0i32 || (kc == 32i32 && scalar != 32u32))
                if kc != 0 && !composed_text && st.events_len < 8u32 {
                    let k: u32 = if t == 10u64 { 7u32 } else { 18u32 }
                    st.events[st.events_len.to_u64()] = HostEvent { kind: k, mods: mods, a: kc, b: code.to_i32(), t_ns: CLib.clock_gettime_nsec_np(6u32) }
                    st.events_len += 1u32
                    total += 1u64
                } else if t == 10u64 && composed_text && st.events_len < 8u32 {
                    let chord = (mods & 0x9u32) != 0u32
                    if chord {
                        let ch: u32 = scalar
                        let ch: u32 = if ch >= 65u32 && ch <= 90u32 { ch + 32u32 } else { ch }
                        st.events[st.events_len.to_u64()] = HostEvent { kind: 7u32, mods: mods, a: ch.to_i32(), b: code.to_i32(), t_ns: CLib.clock_gettime_nsec_np(6u32) }
                    } else {
                        st.events[st.events_len.to_u64()] = HostEvent { kind: 8u32, mods: mods, a: 0i32, b: scalar.to_i32(), t_ns: CLib.clock_gettime_nsec_np(6u32) }
                    }
                    st.events_len += 1u32
                    total += 1u64
                }
OLDV23
                let text_ptr = if t == 10u64 { event_text_ptr(host, ev.raw) } else { 0u64 }
                let (scalar, _) = if text_ptr != 0u64 { event_text_scalar_at(text_ptr, 0u64) } else { (0u32, 0u64) }
                let composed_text = scalar >= 32u32 && scalar != 127u32 && scalar < 0xF700u32 && (kc == 0i32 || (kc == 32i32 && scalar != 32u32))
                if kc != 0 && !composed_text && st.events_len < 8u32 {
                    let k: u32 = if t == 10u64 { 7u32 } else { 18u32 }
                    st.events[st.events_len.to_u64()] = HostEvent { kind: k, mods: mods, a: kc, b: code.to_i32(), t_ns: CLib.clock_gettime_nsec_np(6u32) }
                    st.events_len += 1u32
                    total += 1u64
                } else if t == 10u64 && composed_text {
                    let chord = (mods & 0x9u32) != 0u32
                    if chord && st.events_len < 8u32 {
                        let ch: u32 = scalar
                        let ch: u32 = if ch >= 65u32 && ch <= 90u32 { ch + 32u32 } else { ch }
                        st.events[st.events_len.to_u64()] = HostEvent { kind: 7u32, mods: mods, a: ch.to_i32(), b: code.to_i32(), t_ns: CLib.clock_gettime_nsec_np(6u32) }
                        st.events_len += 1u32
                        total += 1u64
                    } else if !chord {
                        let off = 0u64
                        let step = 1u64
                        while st.events_len < 8u32 && step > 0u64 {
                            let (sc, sz) = event_text_scalar_at(text_ptr, off)
                            if sz == 0u64 { break }
                            if sc >= 32u32 && sc != 127u32 && sc < 0xF700u32 {
                                st.events[st.events_len.to_u64()] = HostEvent { kind: 8u32, mods: mods, a: 0i32, b: sc.to_i32(), t_ns: CLib.clock_gettime_nsec_np(6u32) }
                                st.events_len += 1u32
                                total += 1u64
                            }
                            off += sz
                        }
                    }
                }
NEWV23

}


# v24: cache CTFont objects across frames (CoreText was rebuilding its ASCII
# advance cache on every text run because each run created/released a new font),
# avoid the redundant full-frame clear before the opaque background fill, and
# use FillRect for square quads without gstate save/restore when unclipped.
if (index($src, $marker_v24) < 0 && index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

replace_once(<<'OLDV24', <<'NEWV24', 'v24 marker');
// rterm mac-host patch v23: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback, full dead-key composition and custom-only edge resize.
OLDV24
// rterm mac-host patch v24: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback, full dead-key composition, cached fonts, fast opaque frames and custom-only edge resize.
NEWV24

replace_once(<<'OLDV24', <<'NEWV24', 'v24 FontCacheEntry');
struct PtrCell { pub raw: std.ffi.Ptr<()> }
OLDV24
struct PtrCell { pub raw: std.ffi.Ptr<()> }

@repr(C) @derive(Copy)
struct FontCacheEntry { pub key: u64, pub font: u64 }
NEWV24

replace_once(<<'OLDV24', <<'NEWV24', 'v24 RenderState font cache field');
    pub bounds_scratch: u64 = 0u64
    pub f_msg: u64 = 0u64
OLDV24
    pub bounds_scratch: u64 = 0u64
    pub font_cache: u64 = 0u64
    pub f_msg: u64 = 0u64
NEWV24

replace_once(<<'OLDV24', <<'NEWV24', 'v24 create font cache');
    let bounds_scratch = cmalloc(32u64)
    if color_scratch.raw() == 0u64 || keys_scratch.raw() == 0u64 || vals_scratch.raw() == 0u64 || bounds_scratch.raw() == 0u64 {
        return rs
    }
OLDV24
    let bounds_scratch = cmalloc(32u64)
    let font_cache = cmalloc(256u64)
    if color_scratch.raw() == 0u64 || keys_scratch.raw() == 0u64 || vals_scratch.raw() == 0u64 || bounds_scratch.raw() == 0u64 || font_cache.raw() == 0u64 {
        return rs
    }
    let fci = 0u64
    while fci < 16u64 {
        m_at<FontCacheEntry>(font_cache.raw() + fci * 16u64).write(FontCacheEntry { key: 0u64, font: 0u64 })
        fci += 1u64
    }
    rs.font_cache = font_cache.raw()
NEWV24

replace_once(<<'OLDV24', <<'NEWV24', 'v24 destroy font cache');
    free_raw(rs.color_scratch)
    free_raw(rs.keys_scratch)
OLDV24
    if rs.cf_release != 0u64 && rs.font_cache != 0u64 {
        let fci = 0u64
        while fci < 16u64 {
            let fce = m_at<FontCacheEntry>(rs.font_cache + fci * 16u64).read()
            if fce.font != 0u64 { MacGfx.cf_release(rs.cf_release, pv(fce.font)) }
            fci += 1u64
        }
    }
    free_raw(rs.font_cache)
    free_raw(rs.color_scratch)
    free_raw(rs.keys_scratch)
NEWV24

replace_once(<<'OLDV24', <<'NEWV24', 'v24 get_font cache lookup and store');
fn get_font(rs: RenderState, size_milli: u16, face: u8) -> u64 needs { MacGfx, std.Unsafe } {
    let pt = size_milli.to_f64() / 64.0
    let pt = if !(pt > 0.0) || pt < 6.0 { 6.0 } else { pt }
    let mono = face == 4u8 || face == 6u8
    if mono && rs.font_buf != 0u64 && rs.ct_font_name != 0u64 && rs.cf_str_bytes != 0u64 {
        let n = 0u64
        while n < 127u64 && p_at<u8>(rs.font_buf + n).read() != 0u8 {
            n += 1u64
        }
        if n > 0u64 {
            let str = opt_p(MacGfx.cf_str_bytes(rs.cf_str_bytes, Option<std.ffi.Ptr<()>>.None, p_at<u8>(rs.font_buf), std.ffi.CLong.from_i64(n.to_i64()), 0x08000100u32, 0u8))
            if str != 0u64 {
                let font = opt_p(MacGfx.font_create_name(rs.ct_font_name, pv(str), pt, Option<std.ffi.Ptr<()>>.None))
                MacGfx.cf_release(rs.cf_release, pv(str))
                if font != 0u64 { return font }
            }
        }
    }
    let kind: u32 = if face == 4u8 || face == 6u8 { 1u32 } else if face == 2u8 || face == 3u8 { 3u32 } else { 2u32 }
    opt_p(MacGfx.font_create_ui(rs.ct_font_ui, kind, pt, Option<std.ffi.Ptr<()>>.None))
}
OLDV24
fn font_cache_clear(rs: RenderState) needs { MacGfx, std.Unsafe } {
    if rs.font_cache == 0u64 { return }
    let i = 0u64
    while i < 16u64 {
        let addr = rs.font_cache + i * 16u64
        let e = m_at<FontCacheEntry>(addr).read()
        if e.font != 0u64 && rs.cf_release != 0u64 { MacGfx.cf_release(rs.cf_release, pv(e.font)) }
        m_at<FontCacheEntry>(addr).write(FontCacheEntry { key: 0u64, font: 0u64 })
        i += 1u64
    }
}

fn get_font(rs: RenderState, size_milli: u16, face: u8) -> u64 needs { MacGfx, std.Unsafe } {
    let key: u64 = (size_milli.to_u64() << 8u64) | face.to_u64()
    if rs.font_cache != 0u64 && key != 0u64 {
        let i = 0u64
        while i < 16u64 {
            let e = m_at<FontCacheEntry>(rs.font_cache + i * 16u64).read()
            if e.key == key && e.font != 0u64 { return e.font }
            i += 1u64
        }
    }
    let pt = size_milli.to_f64() / 64.0
    let pt = if !(pt > 0.0) || pt < 6.0 { 6.0 } else { pt }
    let mono = face == 4u8 || face == 6u8
    let font = 0u64
    if mono && rs.font_buf != 0u64 && rs.ct_font_name != 0u64 && rs.cf_str_bytes != 0u64 {
        let n = 0u64
        while n < 127u64 && p_at<u8>(rs.font_buf + n).read() != 0u8 {
            n += 1u64
        }
        if n > 0u64 {
            let str = opt_p(MacGfx.cf_str_bytes(rs.cf_str_bytes, Option<std.ffi.Ptr<()>>.None, p_at<u8>(rs.font_buf), std.ffi.CLong.from_i64(n.to_i64()), 0x08000100u32, 0u8))
            if str != 0u64 {
                font = opt_p(MacGfx.font_create_name(rs.ct_font_name, pv(str), pt, Option<std.ffi.Ptr<()>>.None))
                MacGfx.cf_release(rs.cf_release, pv(str))
            }
        }
    }
    if font == 0u64 {
        let kind: u32 = if face == 4u8 || face == 6u8 { 1u32 } else if face == 2u8 || face == 3u8 { 3u32 } else { 2u32 }
        font = opt_p(MacGfx.font_create_ui(rs.ct_font_ui, kind, pt, Option<std.ffi.Ptr<()>>.None))
    }
    if font != 0u64 && rs.font_cache != 0u64 && key != 0u64 {
        let i = 0u64
        let placed = false
        while i < 16u64 {
            let addr = rs.font_cache + i * 16u64
            let e = m_at<FontCacheEntry>(addr).read()
            if e.key == 0u64 {
                m_at<FontCacheEntry>(addr).write(FontCacheEntry { key: key, font: font })
                placed = true
                break
            }
            i += 1u64
        }
        if !placed {
            let e = m_at<FontCacheEntry>(rs.font_cache).read()
            if e.font != 0u64 && rs.cf_release != 0u64 { MacGfx.cf_release(rs.cf_release, pv(e.font)) }
            m_at<FontCacheEntry>(rs.font_cache).write(FontCacheEntry { key: key, font: font })
        }
    }
    font
}
NEWV24

replace_once(<<'OLDV24', <<'NEWV24', 'v24 invalidate font cache on font change');
@c_fn("blood_ui_font")
pub fn font(host: u64, face: u64, spec: [u8], weight: u64) -> u64 {
    let _ = (face, weight)
    provide { std.Unsafe } {
        if host == 0u64 { return 0u64 }
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        if st.font_buf == 0u64 { return 0u64 }
        let buf: std.ffi.MutPtr<u8> = std.ffi.MutPtr.from_raw(st.font_buf)
        let n = if spec.len < 127u64 { spec.len } else { 127u64 }
        let i = 0u64
        while i < n {
            buf.write_at(i, spec[i])
            i += 1u64
        }
        buf.write_at(n, 0u8)
        1u64
    }
}
OLDV24
@c_fn("blood_ui_font")
pub fn font(host: u64, face: u64, spec: [u8], weight: u64) -> u64 {
    let _ = (face, weight)
    provide { std.Unsafe, MacGfx } {
        if host == 0u64 { return 0u64 }
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        if st.font_buf == 0u64 { return 0u64 }
        let buf: std.ffi.MutPtr<u8> = std.ffi.MutPtr.from_raw(st.font_buf)
        let n = if spec.len < 127u64 { spec.len } else { 127u64 }
        let i = 0u64
        while i < n {
            buf.write_at(i, spec[i])
            i += 1u64
        }
        buf.write_at(n, 0u8)
        if st.render != 0u64 {
            let rs = read_render(st.render)
            font_cache_clear(rs)
        }
        1u64
    }
}
NEWV24

# remove ownership releases of the now-cached font in draw_run / measure paths
replace_once(<<'OLDV24', <<'NEWV24', 'v24 draw run no font release 1');
    let buf = cmalloc(byte_len)
    if buf.raw() == 0u64 { MacGfx.cf_release(rs.cf_release, pv(font)); return }
OLDV24
    let buf = cmalloc(byte_len)
    if buf.raw() == 0u64 { return }
NEWV24

replace_once(<<'OLDV24', <<'NEWV24', 'v24 draw run no font release 2');
    if str == 0u64 { MacGfx.cf_release(rs.cf_release, pv(font)); return }
    let comps = m_at<f64>(rs.color_scratch)
OLDV24
    if str == 0u64 { return }
    let comps = m_at<f64>(rs.color_scratch)
NEWV24

replace_once(<<'OLDV24', <<'NEWV24', 'v24 draw run no font release 3');
    if color == 0u64 {
        MacGfx.cf_release(rs.cf_release, pv(str))
        MacGfx.cf_release(rs.cf_release, pv(font))
        return
    }
OLDV24
    if color == 0u64 {
        MacGfx.cf_release(rs.cf_release, pv(str))
        return
    }
NEWV24

replace_once(<<'OLDV24', <<'NEWV24', 'v24 draw run no font release 4');
    MacGfx.cf_release(rs.cf_release, pv(color))
    MacGfx.cf_release(rs.cf_release, pv(str))
    MacGfx.cf_release(rs.cf_release, pv(font))
}
OLDV24
    MacGfx.cf_release(rs.cf_release, pv(color))
    MacGfx.cf_release(rs.cf_release, pv(str))
}
NEWV24

replace_once(<<'OLDV24', <<'NEWV24', 'v24 render measure no font release 1');
    let buf = cmalloc(text.len)
    if buf.raw() == 0u64 {
        MacGfx.cf_release(rs.cf_release, pv(font))
        return 0.0f32
    }
OLDV24
    let buf = cmalloc(text.len)
    if buf.raw() == 0u64 {
        return 0.0f32
    }
NEWV24

replace_once(<<'OLDV24', <<'NEWV24', 'v24 render measure no font release 2');
    if str == 0u64 {
        MacGfx.cf_release(rs.cf_release, pv(font))
        return 0.0f32
    }
OLDV24
    if str == 0u64 {
        return 0.0f32
    }
NEWV24

replace_once(<<'OLDV24', <<'NEWV24', 'v24 render measure no font release 3');
    MacGfx.cf_release(rs.cf_release, pv(str))
    MacGfx.cf_release(rs.cf_release, pv(font))
    width
OLDV24
    MacGfx.cf_release(rs.cf_release, pv(str))
    width
NEWV24

replace_once(<<'OLDV24', <<'NEWV24', 'v24 render font metrics no font release');
    out[3u64] = MacGfx.font_cap(rs.ct_font_cap, pv(font)).to_f32()
    MacGfx.cf_release(rs.cf_release, pv(font))
    4u64
OLDV24
    out[3u64] = MacGfx.font_cap(rs.ct_font_cap, pv(font)).to_f32()
    4u64
NEWV24

replace_once(<<'OLDV24', <<'NEWV24', 'v24 fast square rect fill');
fn fill_rrect(rs: RenderState, x: f64, y: f64, w: f64, h: f64, rtl: f32, rtr: f32, rbr: f32, rbl: f32, cr: f64, cg: f64, cb: f64, ca: f64) needs { MacGfx, std.Unsafe } {
    MacGfx.set_rgb_fill(rs.cg_rgb_fill, pv(rs.ctx), cr, cg, cb, ca)
    rrect_path(rs, x, y, w, h, rtl, rtr, rbr, rbl)
    MacGfx.fill_path(rs.cg_fill_path, pv(rs.ctx))
}
OLDV24
fn fill_rrect(rs: RenderState, x: f64, y: f64, w: f64, h: f64, rtl: f32, rtr: f32, rbr: f32, rbl: f32, cr: f64, cg: f64, cb: f64, ca: f64) needs { MacGfx, std.Unsafe } {
    let maxr = rtl
    let maxr = if rtr > maxr { rtr } else { maxr }
    let maxr = if rbr > maxr { rbr } else { maxr }
    let maxr = if rbl > maxr { rbl } else { maxr }
    MacGfx.set_rgb_fill(rs.cg_rgb_fill, pv(rs.ctx), cr, cg, cb, ca)
    if maxr <= 0.01f32 {
        MacGfx.fill_rect(rs.cg_fill_rect, pv(rs.ctx), x, rs.h.to_f64() - (y + h), w, h)
    } else {
        rrect_path(rs, x, y, w, h, rtl, rtr, rbr, rbl)
        MacGfx.fill_path(rs.cg_fill_path, pv(rs.ctx))
    }
}
NEWV24

replace_once(<<'OLDV24', <<'NEWV24', 'v24 draw_quad optional gstate');
    MacGfx.save_gstate(rs.cg_save, pv(rs.ctx))
    if has_clip { apply_clip(rs, clx, cly, clw, clh, cr0, cr1, cr2, cr3) }
    let bw64 = if bw > 0.0f32 { bw.to_f64() } else { 0.0 }
OLDV24
    if has_clip {
        MacGfx.save_gstate(rs.cg_save, pv(rs.ctx))
        apply_clip(rs, clx, cly, clw, clh, cr0, cr1, cr2, cr3)
    }
    let bw64 = if bw > 0.0f32 { bw.to_f64() } else { 0.0 }
NEWV24

replace_once(<<'OLDV24', <<'NEWV24', 'v24 draw_quad optional restore');
        } else {
            fill_rrect(rs, rx.to_f64(), ry.to_f64(), rw.to_f64(), rh.to_f64(), rtl, rtr, rbr, rbl, fr, fg, fb, fa)
        }
    }
    MacGfx.restore_gstate(rs.cg_restore, pv(rs.ctx))
}
OLDV24
        } else {
            fill_rrect(rs, rx.to_f64(), ry.to_f64(), rw.to_f64(), rh.to_f64(), rtl, rtr, rbr, rbl, fr, fg, fb, fa)
        }
    }
    if has_clip { MacGfx.restore_gstate(rs.cg_restore, pv(rs.ctx)) }
}
NEWV24

replace_once(<<'OLDV24', <<'NEWV24', 'v24 no redundant clear rect');
    MacGfx.save_gstate(rs.cg_save, pv(rs.ctx))
    MacGfx.clear_rect(rs.cg_clear_rect, pv(rs.ctx), 0.0, 0.0, w, h)
    MacGfx.set_rgb_fill(rs.cg_rgb_fill, pv(rs.ctx), 0.11, 0.11, 0.12, 1.0)
    MacGfx.fill_rect(rs.cg_fill_rect, pv(rs.ctx), 0.0, 0.0, w, h)
OLDV24
    MacGfx.save_gstate(rs.cg_save, pv(rs.ctx))
    MacGfx.set_rgb_fill(rs.cg_rgb_fill, pv(rs.ctx), 0.11, 0.11, 0.12, 1.0)
    MacGfx.fill_rect(rs.cg_fill_rect, pv(rs.ctx), 0.0, 0.0, w, h)
NEWV24

}


# v25: nest MacGfx under std.Unsafe in blood_ui_font as the service wiring requires.
if (index($src, $marker_v25) < 0 && index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

replace_once(<<'OLDV25', <<'NEWV25', 'v25 marker');
// rterm mac-host patch v24: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback, full dead-key composition, cached fonts, fast opaque frames and custom-only edge resize.
OLDV25
// rterm mac-host patch v25: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback, full dead-key composition, cached fonts, fast opaque frames and custom-only edge resize.
NEWV25

replace_once(<<'OLDV25', <<'NEWV25', 'v25 font provider nesting');
    provide { std.Unsafe, MacGfx } {
        if host == 0u64 { return 0u64 }
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        if st.font_buf == 0u64 { return 0u64 }
OLDV25
    provide { std.Unsafe } {
    provide { MacGfx } {
        if host == 0u64 { return 0u64 }
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        if st.font_buf == 0u64 { return 0u64 }
NEWV25

replace_once(<<'OLDV25', <<'NEWV25', 'v25 font provider close');
        if st.render != 0u64 {
            let rs = read_render(st.render)
            font_cache_clear(rs)
        }
        1u64
    }
}
OLDV25
        if st.render != 0u64 {
            let rs = read_render(st.render)
            font_cache_clear(rs)
        }
        1u64
    }
    }
}
NEWV25

}


# v26: write opaque background/quad fills straight into the BGRA bitmap, cache
# CTLine objects across frames using context-fill color, so animated terminals stop
# paying CoreGraphics fill and CoreText line construction costs every frame.
if (index($src, $marker_v26) < 0 && index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

replace_once(<<'OLDV26', <<'NEWV26', 'v26 marker');
// rterm mac-host patch v25: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback, full dead-key composition, cached fonts, fast opaque frames and custom-only edge resize.
OLDV26
// rterm mac-host patch v26: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback, full dead-key composition, cached fonts, direct bitmap fills, cached CoreText lines and custom-only edge resize.
NEWV26

replace_once(<<'OLDV26', <<'NEWV26', 'v26 CLib memset_pattern16');
    fn autorelease_pool_push() -> std.ffi.Ptr<()> = "objc_autoreleasePoolPush";
    fn autorelease_pool_pop(token: std.ffi.Ptr<()>) = "objc_autoreleasePoolPop";
}
OLDV26
    fn autorelease_pool_push() -> std.ffi.Ptr<()> = "objc_autoreleasePoolPush";
    fn autorelease_pool_pop(token: std.ffi.Ptr<()>) = "objc_autoreleasePoolPop";
    fn memset_pattern16(dst: std.ffi.MutPtr<u8>, pattern: std.ffi.Ptr<u8>, len: std.ffi.CSize) = "memset_pattern16";
}
NEWV26

replace_once(<<'OLDV26', <<'NEWV26', 'v26 LineCacheEntry');
@repr(C) @derive(Copy)
struct FontCacheEntry { pub key: u64, pub font: u64 }
OLDV26
@repr(C) @derive(Copy)
struct FontCacheEntry { pub key: u64, pub font: u64 }

@repr(C) @derive(Copy)
struct LineCacheEntry { pub hash: u64, pub font_key: u64, pub len: u64, pub bytes: u64, pub line: u64 }
NEWV26

replace_once(<<'OLDV26', <<'NEWV26', 'v26 RenderState fields');
    pub bounds_scratch: u64 = 0u64
    pub font_cache: u64 = 0u64
    pub f_msg: u64 = 0u64
OLDV26
    pub bounds_scratch: u64 = 0u64
    pub font_cache: u64 = 0u64
    pub line_cache: u64 = 0u64
    pub data: u64 = 0u64
    pub stride: u64 = 0u64
    pub pat_scratch: u64 = 0u64
    pub key_ctx_attr: u64 = 0u64
    pub bool_true: u64 = 0u64
    pub f_msg: u64 = 0u64
NEWV26

replace_once(<<'OLDV26', <<'NEWV26', 'v26 cg_bitmap_data field');
    pub cg_bitmap_ctx_create: u64 = 0u64
    pub cg_main_display_id: u64 = 0u64
OLDV26
    pub cg_bitmap_ctx_create: u64 = 0u64
    pub cg_bitmap_data: u64 = 0u64
    pub cg_set_fill_color: u64 = 0u64
    pub cg_main_display_id: u64 = 0u64
NEWV26

replace_once(<<'OLDV26', <<'NEWV26', 'v26 MacGfx bitmap_data');
    @indirect fn bitmap_ctx_create(fp: u64, data: Option<std.ffi.MutPtr<()>>, w: std.ffi.CSize, h: std.ffi.CSize, bpc: std.ffi.CSize, bpr: std.ffi.CSize, space: std.ffi.Ptr<()>, info: u32) -> Option<std.ffi.Ptr<()>>;
    @indirect fn scale_ctm(fp: u64, ctx: std.ffi.Ptr<()>, sx: f64, sy: f64);
OLDV26
    @indirect fn bitmap_ctx_create(fp: u64, data: Option<std.ffi.MutPtr<()>>, w: std.ffi.CSize, h: std.ffi.CSize, bpc: std.ffi.CSize, bpr: std.ffi.CSize, space: std.ffi.Ptr<()>, info: u32) -> Option<std.ffi.Ptr<()>>;
    @indirect fn bitmap_data(fp: u64, ctx: std.ffi.Ptr<()>) -> Option<std.ffi.Ptr<()>>;
    @indirect fn set_fill_color(fp: u64, ctx: std.ffi.Ptr<()>, color: std.ffi.Ptr<()>);
    @indirect fn scale_ctm(fp: u64, ctx: std.ffi.Ptr<()>, sx: f64, sy: f64);
NEWV26

replace_once(<<'OLDV26', <<'NEWV26', 'v26 dlsym data + attrs');
    rs.cg_bitmap_ctx_create = dlsym_tok(lib_cg, std.ffi.cstr_static("CGBitmapContextCreate"))
    rs.cg_main_display_id = dlsym_tok(lib_cg, std.ffi.cstr_static("CGMainDisplayID"))
OLDV26
    rs.cg_bitmap_ctx_create = dlsym_tok(lib_cg, std.ffi.cstr_static("CGBitmapContextCreate"))
    rs.cg_bitmap_data = dlsym_tok(lib_cg, std.ffi.cstr_static("CGBitmapContextGetData"))
    rs.cg_set_fill_color = dlsym_tok(lib_cg, std.ffi.cstr_static("CGContextSetFillColorWithColor"))
    rs.cg_main_display_id = dlsym_tok(lib_cg, std.ffi.cstr_static("CGMainDisplayID"))
NEWV26

replace_once(<<'OLDV26', <<'NEWV26', 'v26 dlsym ctx attr');
    rs.key_font_attr = dlsym_var_u64(lib_ct, std.ffi.cstr_static("kCTFontAttributeName"))
    rs.key_fg_attr = dlsym_var_u64(lib_ct, std.ffi.cstr_static("kCTForegroundColorAttributeName"))
OLDV26
    rs.key_font_attr = dlsym_var_u64(lib_ct, std.ffi.cstr_static("kCTFontAttributeName"))
    rs.key_fg_attr = dlsym_var_u64(lib_ct, std.ffi.cstr_static("kCTForegroundColorAttributeName"))
    rs.key_ctx_attr = dlsym_var_u64(lib_ct, std.ffi.cstr_static("kCTForegroundColorFromContextAttributeName"))
    rs.bool_true = dlsym_var_u64(lib_cf, std.ffi.cstr_static("kCFBooleanTrue"))
NEWV26

replace_once(<<'OLDV26', <<'NEWV26', 'v26 required symbols');
       rs.ct_line_draw == 0u64 || rs.key_font_attr == 0u64 || rs.key_fg_attr == 0u64 ||
       rs.cb_key == 0u64 || rs.cb_val == 0u64 {
OLDV26
       rs.ct_line_draw == 0u64 || rs.key_font_attr == 0u64 || rs.key_fg_attr == 0u64 ||
       rs.key_ctx_attr == 0u64 || rs.bool_true == 0u64 || rs.cg_bitmap_data == 0u64 || rs.cg_set_fill_color == 0u64 ||
       rs.cb_key == 0u64 || rs.cb_val == 0u64 {
NEWV26

replace_once(<<'OLDV26', <<'NEWV26', 'v26 allocate caches');
    let bounds_scratch = cmalloc(32u64)
    let font_cache = cmalloc(256u64)
    if color_scratch.raw() == 0u64 || keys_scratch.raw() == 0u64 || vals_scratch.raw() == 0u64 || bounds_scratch.raw() == 0u64 || font_cache.raw() == 0u64 {
        return rs
    }
    let fci = 0u64
    while fci < 16u64 {
        m_at<FontCacheEntry>(font_cache.raw() + fci * 16u64).write(FontCacheEntry { key: 0u64, font: 0u64 })
        fci += 1u64
    }
    rs.font_cache = font_cache.raw()
OLDV26
    let bounds_scratch = cmalloc(32u64)
    let font_cache = cmalloc(256u64)
    let line_cache = cmalloc(5120u64)
    let pat_scratch = cmalloc(16u64)
    if color_scratch.raw() == 0u64 || keys_scratch.raw() == 0u64 || vals_scratch.raw() == 0u64 || bounds_scratch.raw() == 0u64 || font_cache.raw() == 0u64 || line_cache.raw() == 0u64 || pat_scratch.raw() == 0u64 {
        return rs
    }
    let fci = 0u64
    while fci < 16u64 {
        m_at<FontCacheEntry>(font_cache.raw() + fci * 16u64).write(FontCacheEntry { key: 0u64, font: 0u64 })
        fci += 1u64
    }
    let lci = 0u64
    while lci < 5120u64 {
        m_at<u8>(line_cache.raw() + lci).write(0u8)
        lci += 1u64
    }
    let psi = 0u64
    while psi < 16u64 {
        m_at<u8>(pat_scratch.raw() + psi).write(0u8)
        psi += 1u64
    }
    rs.font_cache = font_cache.raw()
    rs.line_cache = line_cache.raw()
    rs.pat_scratch = pat_scratch.raw()
NEWV26

replace_once(<<'OLDV26', <<'NEWV26', 'v26 bitmap data ptr');
    if rs.ctx == 0u64 { return rs }
    MacGfx.scale_ctm(rs.cg_scale_ctm, pv(rs.ctx), 2.0, 2.0)
    rs
}
OLDV26
    if rs.ctx == 0u64 { return rs }
    rs.stride = pw * 4u64
    rs.data = opt_p(MacGfx.bitmap_data(rs.cg_bitmap_data, pv(rs.ctx)))
    MacGfx.scale_ctm(rs.cg_scale_ctm, pv(rs.ctx), 2.0, 2.0)
    rs
}
NEWV26

replace_once(<<'OLDV26', <<'NEWV26', 'v26 destroy line cache');
    free_raw(rs.font_cache)
    free_raw(rs.color_scratch)
OLDV26
    if rs.line_cache != 0u64 {
        let lci = 0u64
        while lci < 128u64 {
            let lce = m_at<LineCacheEntry>(rs.line_cache + lci * 40u64).read()
            if lce.line != 0u64 && rs.cf_release != 0u64 { MacGfx.cf_release(rs.cf_release, pv(lce.line)) }
            if lce.bytes != 0u64 { free_raw(lce.bytes) }
            lci += 1u64
        }
    }
    free_raw(rs.line_cache)
    free_raw(rs.pat_scratch)
    free_raw(rs.font_cache)
    free_raw(rs.color_scratch)
NEWV26

replace_once(<<'OLDV26', <<'NEWV26', 'v26 line cache clear helper');
fn font_cache_clear(rs: RenderState) needs { MacGfx, std.Unsafe } {
    if rs.font_cache == 0u64 { return }
    let i = 0u64
    while i < 16u64 {
        let addr = rs.font_cache + i * 16u64
        let e = m_at<FontCacheEntry>(addr).read()
        if e.font != 0u64 && rs.cf_release != 0u64 { MacGfx.cf_release(rs.cf_release, pv(e.font)) }
        m_at<FontCacheEntry>(addr).write(FontCacheEntry { key: 0u64, font: 0u64 })
        i += 1u64
    }
}
OLDV26
fn line_cache_clear(rs: RenderState) needs { MacGfx, CLib, std.Unsafe } {
    if rs.line_cache == 0u64 { return }
    let i = 0u64
    while i < 128u64 {
        let addr = rs.line_cache + i * 40u64
        let e = m_at<LineCacheEntry>(addr).read()
        if e.line != 0u64 && rs.cf_release != 0u64 { MacGfx.cf_release(rs.cf_release, pv(e.line)) }
        if e.bytes != 0u64 { free_raw(e.bytes) }
        m_at<LineCacheEntry>(addr).write(LineCacheEntry { hash: 0u64, font_key: 0u64, len: 0u64, bytes: 0u64, line: 0u64 })
        i += 1u64
    }
}

fn font_cache_clear(rs: RenderState) needs { MacGfx, CLib, std.Unsafe } {
    line_cache_clear(rs)
    if rs.font_cache == 0u64 { return }
    let i = 0u64
    while i < 16u64 {
        let addr = rs.font_cache + i * 16u64
        let e = m_at<FontCacheEntry>(addr).read()
        if e.font != 0u64 && rs.cf_release != 0u64 { MacGfx.cf_release(rs.cf_release, pv(e.font)) }
        m_at<FontCacheEntry>(addr).write(FontCacheEntry { key: 0u64, font: 0u64 })
        i += 1u64
    }
}
NEWV26

replace_once(<<'OLDV26', <<'NEWV26', 'v26 direct bitmap fill helper');
fn fill_rrect(rs: RenderState, x: f64, y: f64, w: f64, h: f64, rtl: f32, rtr: f32, rbr: f32, rbl: f32, cr: f64, cg: f64, cb: f64, ca: f64) needs { MacGfx, std.Unsafe } {
OLDV26
fn comp_byte(v: f64) -> u8 {
    if !(v > 0.0) { return 0u8 }
    if v >= 1.0 { return 255u8 }
    (v * 255.0 + 0.5).to_u32().to_u8()
}

fn fill_bitmap_rect(rs: RenderState, x: f64, y: f64, w: f64, h: f64, cr: f64, cg: f64, cb: f64, ca: f64) -> bool needs { CLib, std.Unsafe } {
    if rs.data == 0u64 || rs.stride == 0u64 || rs.pat_scratch == 0u64 { return false }
    if !(rs.scale > 0.0) || !(w > 0.0) || !(h > 0.0) || !(ca >= 0.999) { return false }
    let s = rs.scale
    let max_x = (rs.w * 2u64).to_i64()
    let max_y = (rs.h * 2u64).to_i64()
    let x0 = std.f64.floor(x * s + 0.5).to_i64()
    let x1 = std.f64.floor((x + w) * s + 0.5).to_i64()
    let y0 = std.f64.floor(y * s + 0.5).to_i64()
    let y1 = std.f64.floor((y + h) * s + 0.5).to_i64()
    if x0 < 0i64 { x0 = 0i64 }
    if y0 < 0i64 { y0 = 0i64 }
    if x1 > max_x { x1 = max_x }
    if y1 > max_y { y1 = max_y }
    if !(x1 > x0) || !(y1 > y0) { return true }
    let rb = comp_byte(cr).to_u32()
    let gb = comp_byte(cg).to_u32()
    let bb = comp_byte(cb).to_u32()
    let pixel: u32 = (bb) | (gb << 8u32) | (rb << 16u32) | (255u32 << 24u32)
    let pat = m_at<u32>(rs.pat_scratch)
    pat.write_at(0u64, pixel)
    pat.write_at(1u64, pixel)
    pat.write_at(2u64, pixel)
    pat.write_at(3u64, pixel)
    let row_bytes = (x1 - x0).to_u64() * 4u64
    let yy = y0
    while yy < y1 {
        let dst = rs.data + yy.to_u64() * rs.stride + x0.to_u64() * 4u64
        CLib.memset_pattern16(m_at<u8>(dst), p_at<u8>(rs.pat_scratch), std.ffi.CSize.from_u64(row_bytes))
        yy += 1i64
    }
    true
}

fn fill_rrect(rs: RenderState, x: f64, y: f64, w: f64, h: f64, rtl: f32, rtr: f32, rbr: f32, rbl: f32, cr: f64, cg: f64, cb: f64, ca: f64) needs { MacGfx, std.Unsafe } {
NEWV26

replace_once(<<'OLDV26', <<'NEWV26', 'v26 quad fast path');
    let (fr, fg, fb, fa) = premul_srgb(fr0, fg0, fb0, fa0)
    let (br, bg, bb, ba) = premul_srgb(sr0, sg0, sb0, sa0)
    if has_clip {
OLDV26
    let (fr, fg, fb, fa) = premul_srgb(fr0, fg0, fb0, fa0)
    let (br, bg, bb, ba) = premul_srgb(sr0, sg0, sb0, sa0)
    let maxr = rtl
    let maxr = if rtr > maxr { rtr } else { maxr }
    let maxr = if rbr > maxr { rbr } else { maxr }
    let maxr = if rbl > maxr { rbl } else { maxr }
    let bwchk = if bw > 0.0f32 { bw.to_f64() } else { 0.0 }
    let has_border = bwchk > 0.01 && ba > 0.001
    if !has_clip && !has_border && maxr <= 0.01f32 && fa >= 0.999 {
        if fill_bitmap_rect(rs, rx.to_f64(), ry.to_f64(), rw.to_f64(), rh.to_f64(), fr, fg, fb, fa) {
            return
        }
    }
    if has_clip {
NEWV26

replace_once(<<'OLDV26', <<'NEWV26', 'v26 draw_run cached line');
    let buf = cmalloc(byte_len)
    if buf.raw() == 0u64 { return }
    let k = 0u64
    while k < byte_len {
        buf.write_at(k, text_bytes[byte_off + k])
        k += 1u64
    }
    let str = opt_p(MacGfx.cf_str_bytes(rs.cf_str_bytes, Option<std.ffi.Ptr<()>>.None, std.ffi.Ptr.as_const(buf), std.ffi.CLong.from_i64(byte_len.to_i64()), 0x08000100u32, 0u8))
    CLib.free(buf)
    if str == 0u64 { return }
    let comps = m_at<f64>(rs.color_scratch)
    comps.write_at(0u64, ra)
    comps.write_at(1u64, ga)
    comps.write_at(2u64, ba)
    comps.write_at(3u64, aa)
    let color = opt_p(MacGfx.color_create(rs.cg_color_create, pv(rs.space), p_at<f64>(rs.color_scratch)))
    if color == 0u64 {
        MacGfx.cf_release(rs.cf_release, pv(str))
        return
    }
    let keyp = m_at<PtrCell>(rs.keys_scratch)
    keyp.write_at(0u64, PtrCell { raw: pv(rs.key_font_attr) })
    keyp.write_at(1u64, PtrCell { raw: pv(rs.key_fg_attr) })
    let valp = m_at<PtrCell>(rs.vals_scratch)
    valp.write_at(0u64, PtrCell { raw: pv(font) })
    valp.write_at(1u64, PtrCell { raw: pv(color) })
    let attrs = opt_p(MacGfx.cf_dict_create(rs.cf_dict_create, Option<std.ffi.Ptr<()>>.None, p_at<()>(rs.keys_scratch), p_at<()>(rs.vals_scratch), std.ffi.CLong.from_i64(2i64), pv(rs.cb_key), pv(rs.cb_val)))
    let astr = if attrs != 0u64 { opt_p(MacGfx.cf_attr_str_create(rs.cf_attr_str_create, Option<std.ffi.Ptr<()>>.None, pv(str), pv(attrs))) } else { 0u64 }
    let line = if astr != 0u64 { opt_p(MacGfx.line_create(rs.ct_line_create, pv(astr))) } else { 0u64 }
    if line != 0u64 {
        MacGfx.save_gstate(rs.cg_save, pv(rs.ctx))
        if has_extra {
            let maxr = er0
            let maxr = if er1 > maxr { er1 } else { maxr }
            let maxr = if er2 > maxr { er2 } else { maxr }
            let maxr = if er3 > maxr { er3 } else { maxr }
            if maxr > 0.01f32 {
                rrect_path(rs, ex, ey, ew, eh, er0, er1, er2, er3)
                MacGfx.clip(rs.cg_clip, pv(rs.ctx))
            }
        }
        MacGfx.clip_to_rect(rs.cg_clip_rect, pv(rs.ctx), ix, rs.h.to_f64() - (iy + ih), iw, ih)
        let asc = MacGfx.font_ascent(rs.ct_font_ascent, pv(font))
        let desc = MacGfx.font_descent(rs.ct_font_descent, pv(font))
        let cap = MacGfx.font_cap(rs.ct_font_cap, pv(font))
        let tw = MacGfx.line_width(rs.ct_line_width, pv(line), Option<std.ffi.MutPtr<f64>>.None, Option<std.ffi.MutPtr<f64>>.None, Option<std.ffi.MutPtr<f64>>.None)
        let al = align & 3u8
        let ox = rx.to_f64() + shx
        if al == 1u8 && tw < rw.to_f64() { ox += (rw.to_f64() - tw) * 0.5 }
        else if al == 2u8 && tw < rw.to_f64() { ox += rw.to_f64() - tw }
        let trim = (align & 4u8) != 0u8
        let by = if trim && cap > 0.0 {
            ry.to_f64() + shy + (rh.to_f64() + cap) * 0.5
        } else {
            ry.to_f64() + shy + (rh.to_f64() + asc - desc) * 0.5
        }
        MacGfx.set_text_pos(rs.cg_text_pos, pv(rs.ctx), ox, rs.h.to_f64() - by)
        MacGfx.line_draw(rs.ct_line_draw, pv(line), pv(rs.ctx))
        MacGfx.restore_gstate(rs.cg_restore, pv(rs.ctx))
        MacGfx.cf_release(rs.cf_release, pv(line))
    }
    if astr != 0u64 { MacGfx.cf_release(rs.cf_release, pv(astr)) }
    if attrs != 0u64 { MacGfx.cf_release(rs.cf_release, pv(attrs)) }
    MacGfx.cf_release(rs.cf_release, pv(color))
    MacGfx.cf_release(rs.cf_release, pv(str))
}
OLDV26
    let font_key: u64 = (size_milli.to_u64() << 8u64) | face.to_u64()
    let h: u64 = (1469598103934665603u64 ^ font_key) * 1099511628211u64
    let hi = 0u64
    while hi < byte_len {
        h = (h ^ text_bytes[byte_off + hi].to_u64()) * 1099511628211u64
        hi += 1u64
    }
    let line = 0u64
    let cache_ok = rs.line_cache != 0u64
    let slot_off = (h & 127u64) * 40u64
    if cache_ok {
        let ce = m_at<LineCacheEntry>(rs.line_cache + slot_off).read()
        if ce.line != 0u64 && ce.hash == h && ce.font_key == font_key && ce.len == byte_len && ce.bytes != 0u64 {
            let eq = true
            let ci = 0u64
            while ci < byte_len {
                if p_at<u8>(ce.bytes + ci).read() != text_bytes[byte_off + ci] {
                    eq = false
                    break
                }
                ci += 1u64
            }
            if eq { line = ce.line }
        }
    }
    let line_stored = false
    if line == 0u64 {
        let buf = cmalloc(byte_len)
        if buf.raw() == 0u64 { return }
        let k = 0u64
        while k < byte_len {
            buf.write_at(k, text_bytes[byte_off + k])
            k += 1u64
        }
        let str = opt_p(MacGfx.cf_str_bytes(rs.cf_str_bytes, Option<std.ffi.Ptr<()>>.None, std.ffi.Ptr.as_const(buf), std.ffi.CLong.from_i64(byte_len.to_i64()), 0x08000100u32, 0u8))
        if str == 0u64 {
            CLib.free(buf)
            return
        }
        let keyp = m_at<PtrCell>(rs.keys_scratch)
        keyp.write_at(0u64, PtrCell { raw: pv(rs.key_font_attr) })
        keyp.write_at(1u64, PtrCell { raw: pv(rs.key_ctx_attr) })
        let valp = m_at<PtrCell>(rs.vals_scratch)
        valp.write_at(0u64, PtrCell { raw: pv(font) })
        valp.write_at(1u64, PtrCell { raw: pv(rs.bool_true) })
        let attrs = opt_p(MacGfx.cf_dict_create(rs.cf_dict_create, Option<std.ffi.Ptr<()>>.None, p_at<()>(rs.keys_scratch), p_at<()>(rs.vals_scratch), std.ffi.CLong.from_i64(2i64), pv(rs.cb_key), pv(rs.cb_val)))
        let astr = if attrs != 0u64 { opt_p(MacGfx.cf_attr_str_create(rs.cf_attr_str_create, Option<std.ffi.Ptr<()>>.None, pv(str), pv(attrs))) } else { 0u64 }
        let new_line = if astr != 0u64 { opt_p(MacGfx.line_create(rs.ct_line_create, pv(astr))) } else { 0u64 }
        if astr != 0u64 { MacGfx.cf_release(rs.cf_release, pv(astr)) }
        if attrs != 0u64 { MacGfx.cf_release(rs.cf_release, pv(attrs)) }
        MacGfx.cf_release(rs.cf_release, pv(str))
        if new_line == 0u64 {
            CLib.free(buf)
            return
        }
        line = new_line
        if cache_ok {
            let old = m_at<LineCacheEntry>(rs.line_cache + slot_off).read()
            if old.line != 0u64 { MacGfx.cf_release(rs.cf_release, pv(old.line)) }
            if old.bytes != 0u64 { free_raw(old.bytes) }
            m_at<LineCacheEntry>(rs.line_cache + slot_off).write(LineCacheEntry { hash: h, font_key: font_key, len: byte_len, bytes: buf.raw(), line: line })
            line_stored = true
        } else {
            CLib.free(buf)
        }
    }
    if line != 0u64 {
        MacGfx.save_gstate(rs.cg_save, pv(rs.ctx))
        if has_extra {
            let maxr = er0
            let maxr = if er1 > maxr { er1 } else { maxr }
            let maxr = if er2 > maxr { er2 } else { maxr }
            let maxr = if er3 > maxr { er3 } else { maxr }
            if maxr > 0.01f32 {
                rrect_path(rs, ex, ey, ew, eh, er0, er1, er2, er3)
                MacGfx.clip(rs.cg_clip, pv(rs.ctx))
            }
        }
        MacGfx.clip_to_rect(rs.cg_clip_rect, pv(rs.ctx), ix, rs.h.to_f64() - (iy + ih), iw, ih)
        let asc = MacGfx.font_ascent(rs.ct_font_ascent, pv(font))
        let desc = MacGfx.font_descent(rs.ct_font_descent, pv(font))
        let cap = MacGfx.font_cap(rs.ct_font_cap, pv(font))
        let tw = MacGfx.line_width(rs.ct_line_width, pv(line), Option<std.ffi.MutPtr<f64>>.None, Option<std.ffi.MutPtr<f64>>.None, Option<std.ffi.MutPtr<f64>>.None)
        let al = align & 3u8
        let ox = rx.to_f64() + shx
        if al == 1u8 && tw < rw.to_f64() { ox += (rw.to_f64() - tw) * 0.5 }
        else if al == 2u8 && tw < rw.to_f64() { ox += rw.to_f64() - tw }
        let trim = (align & 4u8) != 0u8
        let by = if trim && cap > 0.0 {
            ry.to_f64() + shy + (rh.to_f64() + cap) * 0.5
        } else {
            ry.to_f64() + shy + (rh.to_f64() + asc - desc) * 0.5
        }
        let comps = m_at<f64>(rs.color_scratch)
        comps.write_at(0u64, ra)
        comps.write_at(1u64, ga)
        comps.write_at(2u64, ba)
        comps.write_at(3u64, aa)
        let color = opt_p(MacGfx.color_create(rs.cg_color_create, pv(rs.space), p_at<f64>(rs.color_scratch)))
        if color != 0u64 {
            MacGfx.set_fill_color(rs.cg_set_fill_color, pv(rs.ctx), pv(color))
            MacGfx.cf_release(rs.cf_release, pv(color))
        }
        MacGfx.set_text_pos(rs.cg_text_pos, pv(rs.ctx), ox, rs.h.to_f64() - by)
        MacGfx.line_draw(rs.ct_line_draw, pv(line), pv(rs.ctx))
        MacGfx.restore_gstate(rs.cg_restore, pv(rs.ctx))
    }
    if line != 0u64 && !line_stored { MacGfx.cf_release(rs.cf_release, pv(line)) }
}
NEWV26

replace_once(<<'OLDV26', <<'NEWV26', 'v26 font provider CLib');
    provide { std.Unsafe } {
    provide { MacGfx } {
        if host == 0u64 { return 0u64 }
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        if st.font_buf == 0u64 { return 0u64 }
OLDV26
    provide { std.Unsafe } {
    provide { CLib, MacGfx } {
        if host == 0u64 { return 0u64 }
        let sp: std.ffi.MutPtr<HostState> = std.ffi.MutPtr.from_raw(host)
        let st = sp.read()
        if st.font_buf == 0u64 { return 0u64 }
NEWV26

replace_once(<<'OLDV26', <<'NEWV26', 'v26 direct background fill');
    MacGfx.save_gstate(rs.cg_save, pv(rs.ctx))
    MacGfx.set_rgb_fill(rs.cg_rgb_fill, pv(rs.ctx), 0.11, 0.11, 0.12, 1.0)
    MacGfx.fill_rect(rs.cg_fill_rect, pv(rs.ctx), 0.0, 0.0, w, h)
OLDV26
    MacGfx.save_gstate(rs.cg_save, pv(rs.ctx))
    if !fill_bitmap_rect(rs, 0.0, 0.0, w, h, 0.11, 0.11, 0.12, 1.0) {
        MacGfx.set_rgb_fill(rs.cg_rgb_fill, pv(rs.ctx), 0.11, 0.11, 0.12, 1.0)
        MacGfx.fill_rect(rs.cg_fill_rect, pv(rs.ctx), 0.0, 0.0, w, h)
    }
NEWV26

}


# v27: FNV hashing must use wrapping multiplication (Blood traps on u64 overflow),
# matching the u64 hash contract of the CTLine cache; also guard non-finite rects.
if (index($src, $marker_v27) < 0 && index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

replace_once(<<'OLDV27', <<'NEWV27', 'v27 marker');
// rterm mac-host patch v26: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback, full dead-key composition, cached fonts, direct bitmap fills, cached CoreText lines and custom-only edge resize.
OLDV27
// rterm mac-host patch v27: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback, full dead-key composition, cached fonts, direct bitmap fills, cached CoreText lines and custom-only edge resize.
NEWV27

replace_once(<<'OLDV27', <<'NEWV27', 'v27 wrapping hash');
    let h: u64 = (1469598103934665603u64 ^ font_key) * 1099511628211u64
    let hi = 0u64
    while hi < byte_len {
        h = (h ^ text_bytes[byte_off + hi].to_u64()) * 1099511628211u64
        hi += 1u64
    }
OLDV27
    let h: u64 = (1469598103934665603u64 ^ font_key).wrapping_mul(1099511628211u64)
    let hi = 0u64
    while hi < byte_len {
        h = (h ^ text_bytes[byte_off + hi].to_u64()).wrapping_mul(1099511628211u64)
        hi += 1u64
    }
NEWV27

replace_once(<<'OLDV27', <<'NEWV27', 'v27 finite rect guard');
    if !(rs.scale > 0.0) || !(w > 0.0) || !(h > 0.0) || !(ca >= 0.999) { return false }
    let s = rs.scale
OLDV27
    if !(rs.scale > 0.0) || !(w > 0.0) || !(h > 0.0) || !(ca >= 0.999) { return false }
    if !std.f64.is_finite(x) || !std.f64.is_finite(y) || !std.f64.is_finite(w) || !std.f64.is_finite(h) { return false }
    let s = rs.scale
NEWV27

}


# v28: never release a CTLine retained by the line cache; only uncached fallback
# lines are owned by draw_run. Releasing a cached line after drawing left a dangling
# pointer in the cache and crashed a later frame in CoreText layout.
if (index($src, $marker_v28) < 0 && index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

replace_once(<<'OLDV28', <<'NEWV28', 'v28 marker');
// rterm mac-host patch v27: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback, full dead-key composition, cached fonts, direct bitmap fills, cached CoreText lines and custom-only edge resize.
OLDV28
// rterm mac-host patch v28: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback, full dead-key composition, cached fonts, direct bitmap fills, cached CoreText lines and custom-only edge resize.
NEWV28

replace_once(<<'OLDV28', <<'NEWV28', 'v28 drop line_stored decl');
    let line_stored = false
    if line == 0u64 {
OLDV28
    if line == 0u64 {
NEWV28

replace_once(<<'OLDV28', <<'NEWV28', 'v28 drop line_stored set');
            m_at<LineCacheEntry>(rs.line_cache + slot_off).write(LineCacheEntry { hash: h, font_key: font_key, len: byte_len, bytes: buf.raw(), line: line })
            line_stored = true
        } else {
OLDV28
            m_at<LineCacheEntry>(rs.line_cache + slot_off).write(LineCacheEntry { hash: h, font_key: font_key, len: byte_len, bytes: buf.raw(), line: line })
        } else {
NEWV28

replace_once(<<'OLDV28', <<'NEWV28', 'v28 release only uncached line');
    if line != 0u64 && !line_stored { MacGfx.cf_release(rs.cf_release, pv(line)) }
}
OLDV28
    if line != 0u64 && !cache_ok { MacGfx.cf_release(rs.cf_release, pv(line)) }
}
NEWV28

}


# v29: replace per-row memset_pattern16 calls with an inline 32-byte-span pixel
# writer and a single contiguous pass for full-width runs (the background fill);
# allow direct fills for rectangular clipped quads; enlarge the CTLine cache.
if (index($src, $marker_v29) < 0 && index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

replace_once(<<'OLDV29', <<'NEWV29', 'v29 marker');
// rterm mac-host patch v28: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback, full dead-key composition, cached fonts, direct bitmap fills, cached CoreText lines and custom-only edge resize.
OLDV29
// rterm mac-host patch v29: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback, full dead-key composition, cached fonts, fast direct bitmap fills, cached CoreText lines and custom-only edge resize.
NEWV29

replace_once(<<'OLDV29', <<'NEWV29', 'v29 line cache 1024 alloc');
    let line_cache = cmalloc(5120u64)
OLDV29
    let line_cache = cmalloc(40960u64)
NEWV29

replace_once(<<'OLDV29', <<'NEWV29', 'v29 line cache 1024 init');
    let lci = 0u64
    while lci < 5120u64 {
OLDV29
    let lci = 0u64
    while lci < 40960u64 {
NEWV29

replace_once(<<'OLDV29', <<'NEWV29', 'v29 line cache 1024 destroy');
        let lci = 0u64
        while lci < 128u64 {
            let lce = m_at<LineCacheEntry>(rs.line_cache + lci * 40u64).read()
OLDV29
        let lci = 0u64
        while lci < 1024u64 {
            let lce = m_at<LineCacheEntry>(rs.line_cache + lci * 40u64).read()
NEWV29

replace_once(<<'OLDV29', <<'NEWV29', 'v29 line cache 1024 clear');
    let i = 0u64
    while i < 128u64 {
        let addr = rs.line_cache + i * 40u64
OLDV29
    let i = 0u64
    while i < 1024u64 {
        let addr = rs.line_cache + i * 40u64
NEWV29

replace_once(<<'OLDV29', <<'NEWV29', 'v29 line cache 1024 mask');
    let slot_off = (h & 127u64) * 40u64
OLDV29
    let slot_off = (h & 1023u64) * 40u64
NEWV29

replace_once(<<'OLDV29', <<'NEWV29', 'v29 fill span and fast bitmap fill');
fn fill_bitmap_rect(rs: RenderState, x: f64, y: f64, w: f64, h: f64, cr: f64, cg: f64, cb: f64, ca: f64) -> bool needs { CLib, std.Unsafe } {
    if rs.data == 0u64 || rs.stride == 0u64 || rs.pat_scratch == 0u64 { return false }
    if !(rs.scale > 0.0) || !(w > 0.0) || !(h > 0.0) || !(ca >= 0.999) { return false }
    if !std.f64.is_finite(x) || !std.f64.is_finite(y) || !std.f64.is_finite(w) || !std.f64.is_finite(h) { return false }
    let s = rs.scale
    let max_x = (rs.w * 2u64).to_i64()
    let max_y = (rs.h * 2u64).to_i64()
    let x0 = std.f64.floor(x * s + 0.5).to_i64()
    let x1 = std.f64.floor((x + w) * s + 0.5).to_i64()
    let y0 = std.f64.floor(y * s + 0.5).to_i64()
    let y1 = std.f64.floor((y + h) * s + 0.5).to_i64()
    if x0 < 0i64 { x0 = 0i64 }
    if y0 < 0i64 { y0 = 0i64 }
    if x1 > max_x { x1 = max_x }
    if y1 > max_y { y1 = max_y }
    if !(x1 > x0) || !(y1 > y0) { return true }
    let rb = comp_byte(cr).to_u32()
    let gb = comp_byte(cg).to_u32()
    let bb = comp_byte(cb).to_u32()
    let pixel: u32 = (bb) | (gb << 8u32) | (rb << 16u32) | (255u32 << 24u32)
    let pat = m_at<u32>(rs.pat_scratch)
    pat.write_at(0u64, pixel)
    pat.write_at(1u64, pixel)
    pat.write_at(2u64, pixel)
    pat.write_at(3u64, pixel)
    let row_bytes = (x1 - x0).to_u64() * 4u64
    let yy = y0
    while yy < y1 {
        let dst = rs.data + yy.to_u64() * rs.stride + x0.to_u64() * 4u64
        CLib.memset_pattern16(m_at<u8>(dst), p_at<u8>(rs.pat_scratch), std.ffi.CSize.from_u64(row_bytes))
        yy += 1i64
    }
    true
}
OLDV29
@inline(always)
fn fill_span(base: u64, bytes: u64, p0: u64, pixel: u32) needs { std.Unsafe } {
    let o = 0u64
    let end32 = bytes - (bytes % 32u64)
    while o < end32 {
        m_at<u64>(base.wrapping_add(o)).write(p0)
        m_at<u64>(base.wrapping_add(o).wrapping_add(8u64)).write(p0)
        m_at<u64>(base.wrapping_add(o).wrapping_add(16u64)).write(p0)
        m_at<u64>(base.wrapping_add(o).wrapping_add(24u64)).write(p0)
        o = o.wrapping_add(32u64)
    }
    while o.wrapping_add(8u64) <= bytes {
        m_at<u64>(base.wrapping_add(o)).write(p0)
        o = o.wrapping_add(8u64)
    }
    if o.wrapping_add(4u64) <= bytes {
        m_at<u32>(base.wrapping_add(o)).write(pixel)
    }
}

fn fill_bitmap_rect(rs: RenderState, x: f64, y: f64, w: f64, h: f64, cr: f64, cg: f64, cb: f64, ca: f64) -> bool needs { std.Unsafe } {
    if rs.data == 0u64 || rs.stride == 0u64 { return false }
    if !(rs.scale > 0.0) || !(w > 0.0) || !(h > 0.0) || !(ca >= 0.999) { return false }
    if !std.f64.is_finite(x) || !std.f64.is_finite(y) || !std.f64.is_finite(w) || !std.f64.is_finite(h) { return false }
    let s = rs.scale
    let max_x = (rs.w * 2u64).to_i64()
    let max_y = (rs.h * 2u64).to_i64()
    let x0 = std.f64.floor(x * s + 0.5).to_i64()
    let x1 = std.f64.floor((x + w) * s + 0.5).to_i64()
    let y0 = std.f64.floor(y * s + 0.5).to_i64()
    let y1 = std.f64.floor((y + h) * s + 0.5).to_i64()
    if x0 < 0i64 { x0 = 0i64 }
    if y0 < 0i64 { y0 = 0i64 }
    if x1 > max_x { x1 = max_x }
    if y1 > max_y { y1 = max_y }
    if !(x1 > x0) || !(y1 > y0) { return true }
    let rb = comp_byte(cr).to_u32()
    let gb = comp_byte(cg).to_u32()
    let bb = comp_byte(cb).to_u32()
    let pixel: u32 = (bb) | (gb << 8u32) | (rb << 16u32) | (255u32 << 24u32)
    let p0: u64 = pixel.to_u64() | (pixel.to_u64() << 32u64)
    if x0 == 0i64 && x1 == max_x {
        let base = rs.data.wrapping_add(y0.to_u64().wrapping_mul(rs.stride))
        let total = (y1 - y0).to_u64().wrapping_mul(rs.stride)
        fill_span(base, total, p0, pixel)
        return true
    }
    let row_bytes = (x1 - x0).to_u64().wrapping_mul(4u64)
    let xoff = x0.to_u64().wrapping_mul(4u64)
    let row = y0.to_u64()
    let row_end = y1.to_u64()
    while row < row_end {
        let dst = rs.data.wrapping_add(row.wrapping_mul(rs.stride)).wrapping_add(xoff)
        fill_span(dst, row_bytes, p0, pixel)
        row = row.wrapping_add(1u64)
    }
    true
}
NEWV29

replace_once(<<'OLDV29', <<'NEWV29', 'v29 direct clipped quads');
    if !has_clip && !has_border && maxr <= 0.01f32 && fa >= 0.999 {
        if fill_bitmap_rect(rs, rx.to_f64(), ry.to_f64(), rw.to_f64(), rh.to_f64(), fr, fg, fb, fa) {
            return
        }
    }
OLDV29
    let clip_rect_ok = !has_clip || (cr0 <= 0.01f32 && cr1 <= 0.01f32 && cr2 <= 0.01f32 && cr3 <= 0.01f32)
    if !has_border && maxr <= 0.01f32 && fa >= 0.999 && clip_rect_ok {
        if !has_clip {
            if fill_bitmap_rect(rs, rx.to_f64(), ry.to_f64(), rw.to_f64(), rh.to_f64(), fr, fg, fb, fa) {
                return
            }
        } else {
            let rx0 = rx.to_f64()
            let ry0 = ry.to_f64()
            let rx1 = rx0 + rw.to_f64()
            let ry1 = ry0 + rh.to_f64()
            let cx1 = clx + clw
            let cy1 = cly + clh
            let ix0 = if rx0 > clx { rx0 } else { clx }
            let iy0 = if ry0 > cly { ry0 } else { cly }
            let ix1 = if rx1 < cx1 { rx1 } else { cx1 }
            let iy1 = if ry1 < cy1 { ry1 } else { cy1 }
            if !(ix1 > ix0) || !(iy1 > iy0) { return }
            if fill_bitmap_rect(rs, ix0, iy0, ix1 - ix0, iy1 - iy0, fr, fg, fb, fa) {
                return
            }
        }
    }
NEWV29

}


# v30: query CGBitmapContextGetBytesPerRow instead of assuming width*4 (CoreGraphics
# pads rows to 16/32 bytes, shearing direct fills on odd/maximized window widths);
# draw border-only rounded quads as a true even-odd ring.
if (index($src, $marker_v30) < 0 && index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

replace_once(<<'OLDV30', <<'NEWV30', 'v30 marker');
// rterm mac-host patch v29: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback, full dead-key composition, cached fonts, fast direct bitmap fills, cached CoreText lines and custom-only edge resize.
OLDV30
// rterm mac-host patch v30: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback, full dead-key composition, cached fonts, stride-correct direct bitmap fills, cached CoreText lines and custom-only edge resize.
NEWV30

replace_once(<<'OLDV30', <<'NEWV30', 'v30 RenderState bpr/eo fields');
    pub cg_bitmap_data: u64 = 0u64
    pub cg_set_fill_color: u64 = 0u64
OLDV30
    pub cg_bitmap_data: u64 = 0u64
    pub cg_bitmap_bpr: u64 = 0u64
    pub cg_set_fill_color: u64 = 0u64
    pub cg_eo_fill_path: u64 = 0u64
NEWV30

replace_once(<<'OLDV30', <<'NEWV30', 'v30 MacGfx bpr/eo bindings');
    @indirect fn bitmap_data(fp: u64, ctx: std.ffi.Ptr<()>) -> Option<std.ffi.Ptr<()>>;
    @indirect fn set_fill_color(fp: u64, ctx: std.ffi.Ptr<()>, color: std.ffi.Ptr<()>);
OLDV30
    @indirect fn bitmap_data(fp: u64, ctx: std.ffi.Ptr<()>) -> Option<std.ffi.Ptr<()>>;
    @indirect fn bitmap_bytes_per_row(fp: u64, ctx: std.ffi.Ptr<()>) -> u64;
    @indirect fn set_fill_color(fp: u64, ctx: std.ffi.Ptr<()>, color: std.ffi.Ptr<()>);
    @indirect fn eo_fill_path(fp: u64, ctx: std.ffi.Ptr<()>);
NEWV30

replace_once(<<'OLDV30', <<'NEWV30', 'v30 dlsym bpr/eo');
    rs.cg_bitmap_data = dlsym_tok(lib_cg, std.ffi.cstr_static("CGBitmapContextGetData"))
    rs.cg_set_fill_color = dlsym_tok(lib_cg, std.ffi.cstr_static("CGContextSetFillColorWithColor"))
OLDV30
    rs.cg_bitmap_data = dlsym_tok(lib_cg, std.ffi.cstr_static("CGBitmapContextGetData"))
    rs.cg_bitmap_bpr = dlsym_tok(lib_cg, std.ffi.cstr_static("CGBitmapContextGetBytesPerRow"))
    rs.cg_set_fill_color = dlsym_tok(lib_cg, std.ffi.cstr_static("CGContextSetFillColorWithColor"))
    rs.cg_eo_fill_path = dlsym_tok(lib_cg, std.ffi.cstr_static("CGContextEOFillPath"))
NEWV30

replace_once(<<'OLDV30', <<'NEWV30', 'v30 required symbols');
       rs.key_ctx_attr == 0u64 || rs.bool_true == 0u64 || rs.cg_bitmap_data == 0u64 || rs.cg_set_fill_color == 0u64 ||
OLDV30
       rs.key_ctx_attr == 0u64 || rs.bool_true == 0u64 || rs.cg_bitmap_data == 0u64 || rs.cg_bitmap_bpr == 0u64 || rs.cg_set_fill_color == 0u64 || rs.cg_eo_fill_path == 0u64 ||
NEWV30

replace_once(<<'OLDV30', <<'NEWV30', 'v30 create_render actual stride');
    if rs.ctx == 0u64 { return rs }
    rs.stride = pw * 4u64
    rs.data = opt_p(MacGfx.bitmap_data(rs.cg_bitmap_data, pv(rs.ctx)))
OLDV30
    if rs.ctx == 0u64 { return rs }
    rs.stride = MacGfx.bitmap_bytes_per_row(rs.cg_bitmap_bpr, pv(rs.ctx))
    if rs.stride == 0u64 { rs.stride = pw * 4u64 }
    rs.data = opt_p(MacGfx.bitmap_data(rs.cg_bitmap_data, pv(rs.ctx)))
NEWV30

replace_once(<<'OLDV30', <<'NEWV30', 'v30 rrect subpath and ring');
fn fill_rrect(rs: RenderState, x: f64, y: f64, w: f64, h: f64, rtl: f32, rtr: f32, rbr: f32, rbl: f32, cr: f64, cg: f64, cb: f64, ca: f64) needs { MacGfx, std.Unsafe } {
OLDV30
fn rrect_subpath(rs: RenderState, x: f64, y_top: f64, w: f64, h: f64, rtl: f32, rtr: f32, rbr: f32, rbl: f32) needs { MacGfx, std.Unsafe } {
    let x0 = x
    let x1 = x + w
    let y0 = rs.h.to_f64() - (y_top + h)
    let y1 = rs.h.to_f64() - y_top
    let m = if w < h { w * 0.5 } else { h * 0.5 }
    let maxr = if m > 0.0 { m } else { 0.0 }
    let tl = clamp_radius(rtl, maxr)
    let tr = clamp_radius(rtr, maxr)
    let br = clamp_radius(rbr, maxr)
    let bl = clamp_radius(rbl, maxr)
    MacGfx.move_to(rs.cg_move_to, pv(rs.ctx), x0 + tl, y1)
    MacGfx.arc_to(rs.cg_arc_to, pv(rs.ctx), x1, y1, x1, y0, tr)
    MacGfx.arc_to(rs.cg_arc_to, pv(rs.ctx), x1, y0, x0, y0, br)
    MacGfx.arc_to(rs.cg_arc_to, pv(rs.ctx), x0, y0, x0, y1, bl)
    MacGfx.arc_to(rs.cg_arc_to, pv(rs.ctx), x0, y1, x1, y1, tl)
    MacGfx.close_path(rs.cg_close_path, pv(rs.ctx))
}

fn fill_rrect_ring(rs: RenderState, x: f64, y: f64, w: f64, h: f64, rtl: f32, rtr: f32, rbr: f32, rbl: f32, ix: f64, iy: f64, iw: f64, ih: f64, irtl: f32, irtr: f32, irbr: f32, irbl: f32, cr: f64, cg: f64, cb: f64, ca: f64) needs { MacGfx, std.Unsafe } {
    MacGfx.set_rgb_fill(rs.cg_rgb_fill, pv(rs.ctx), cr, cg, cb, ca)
    MacGfx.begin_path(rs.cg_begin_path, pv(rs.ctx))
    rrect_subpath(rs, x, y, w, h, rtl, rtr, rbr, rbl)
    rrect_subpath(rs, ix, iy, iw, ih, irtl, irtr, irbr, irbl)
    MacGfx.eo_fill_path(rs.cg_eo_fill_path, pv(rs.ctx))
}

fn fill_rrect(rs: RenderState, x: f64, y: f64, w: f64, h: f64, rtl: f32, rtr: f32, rbr: f32, rbl: f32, cr: f64, cg: f64, cb: f64, ca: f64) needs { MacGfx, std.Unsafe } {
NEWV30

replace_once(<<'OLDV30', <<'NEWV30', 'v30 border-only ring');
    let bw64 = if bw > 0.0f32 { bw.to_f64() } else { 0.0 }
    if bw64 > 0.01 && ba > 0.001 {
        fill_rrect(rs, rx.to_f64(), ry.to_f64(), rw.to_f64(), rh.to_f64(), rtl, rtr, rbr, rbl, br, bg, bb, ba)
    }
OLDV30
    let bw64 = if bw > 0.0f32 { bw.to_f64() } else { 0.0 }
    if bw64 > 0.01 && ba > 0.001 {
        if fa <= 0.001 && rw.to_f64() > bw64 * 2.0 && rh.to_f64() > bw64 * 2.0 {
            let ir0 = if rtl > bw { rtl - bw } else { 0.0f32 }
            let ir1 = if rtr > bw { rtr - bw } else { 0.0f32 }
            let ir2 = if rbr > bw { rbr - bw } else { 0.0f32 }
            let ir3 = if rbl > bw { rbl - bw } else { 0.0f32 }
            fill_rrect_ring(rs, rx.to_f64(), ry.to_f64(), rw.to_f64(), rh.to_f64(), rtl, rtr, rbr, rbl,
                rx.to_f64() + bw64, ry.to_f64() + bw64, rw.to_f64() - bw64 * 2.0, rh.to_f64() - bw64 * 2.0,
                ir0, ir1, ir2, ir3, br, bg, bb, ba)
        } else {
            fill_rrect(rs, rx.to_f64(), ry.to_f64(), rw.to_f64(), rh.to_f64(), rtl, rtr, rbr, rbl, br, bg, bb, ba)
        }
    }
NEWV30

replace_once(<<'OLDV30', <<'NEWV30', 'v30 present_frame refresh stride/data');
        let rs = RenderState { font_buf: st.font_buf, ..read_render(st.render) }
        present_render(rs, quads, images, runs, text_bytes, clips, st.images)
OLDV30
        let rs = RenderState { font_buf: st.font_buf, ..read_render(st.render) }
        if rs.ctx != 0u64 && rs.cg_bitmap_data != 0u64 && rs.cg_bitmap_bpr != 0u64 {
            rs.data = opt_p(MacGfx.bitmap_data(rs.cg_bitmap_data, pv(rs.ctx)))
            let bpr = MacGfx.bitmap_bytes_per_row(rs.cg_bitmap_bpr, pv(rs.ctx))
            if bpr != 0u64 { rs.stride = bpr }
        }
        present_render(rs, quads, images, runs, text_bytes, clips, st.images)
NEWV30

}

# v31: enlarge the host input queue (8 was dropping events under load) and preserve
# unread events across polls when the runner passes a smaller buffer.
if (index($src, $marker_v31) < 0 && index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

replace_once(<<'OLDV31', <<'NEWV31', 'v31 marker');
// rterm mac-host patch v30: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback, full dead-key composition, cached fonts, stride-correct direct bitmap fills, cached CoreText lines and custom-only edge resize.
OLDV31
// rterm mac-host patch v31: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback, full dead-key composition, cached fonts, stride-correct direct bitmap fills, cached CoreText lines, large preserved input queue and custom-only edge resize.
NEWV31

replace_once(<<'OLDV31', <<'NEWV31', 'v31 HostState 256 events');
    pub images: [ImageSlot; 8],
    pub events: [HostEvent; 8],
}
OLDV31
    pub images: [ImageSlot; 8],
    pub events: [HostEvent; 256],
}
NEWV31

replace_once(<<'OLDV31', <<'NEWV31', 'v31 make_state allocation');
fn make_state_ptr() -> std.ffi.MutPtr<HostState> needs { CLib, std.Unsafe } {
    let p = cmalloc(1024u64)
OLDV31
fn make_state_ptr() -> std.ffi.MutPtr<HostState> needs { CLib, std.Unsafe } {
    let p = cmalloc(16384u64)
NEWV31

replace_once(<<'OLDV31', <<'NEWV31', 'v31 make_state events literal');
        events: [zero, zero, zero, zero, zero, zero, zero, zero]
OLDV31
        events: [zero; 256]
NEWV31

replace_once(<<'OLDV31', <<'NEWV31', 'v31 poll preserve remaining');
        let n: u64 = 0
        while n < st.events_len.to_u64() && n < ev.len {
            ev[n] = st.events[n]
            n += 1u64
        }
        if n == 0u64 && wait_ms > 0u64 {
            let us = if wait_ms > 10u64 { 10000u32 } else { (wait_ms * 1000u64).to_u32() }
            let _ = CLib.usleep(us)
        }
        st.events_len = 0u32
        sp.write(st)
        n
OLDV31
        let total: u64 = st.events_len.to_u64()
        let n: u64 = 0
        while n < total && n < ev.len {
            ev[n] = st.events[n]
            n += 1u64
        }
        let remain = total - n
        let ri = 0u64
        while ri < remain {
            st.events[ri] = st.events[n + ri]
            ri += 1u64
        }
        st.events_len = remain.to_u32()
        if n == 0u64 && wait_ms > 0u64 {
            let us = if wait_ms > 10u64 { 10000u32 } else { (wait_ms * 1000u64).to_u32() }
            let _ = CLib.usleep(us)
        }
        sp.write(st)
        n
NEWV31

$src =~ s{st\.events_len < 8u32}{st.events_len < 256u32}g;
}

# v32: avoid Blood's GC write-barrier call on every MutPtr store. Fill a reusable
# row template with C memset_pattern16, then blit with libc memcpy / geometric
# doubling for full-width regions.
if (index($src, $marker_v32) < 0 && index($src, $marker_v33) < 0) {

replace_once(<<'OLDV32', <<'NEWV32', 'v32 marker');
// rterm mac-host patch v31: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback, full dead-key composition, cached fonts, stride-correct direct bitmap fills, cached CoreText lines, large preserved input queue and custom-only edge resize.
OLDV32
// rterm mac-host patch v32: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback, full dead-key composition, cached fonts, template-blitted direct bitmap fills, cached CoreText lines, large preserved input queue and custom-only edge resize.
NEWV32

replace_once(<<'OLDV32', <<'NEWV32', 'v32 CLib memcpy');
    fn memset_pattern16(dst: std.ffi.MutPtr<u8>, pattern: std.ffi.Ptr<u8>, len: std.ffi.CSize) = "memset_pattern16";
}
OLDV32
    fn memset_pattern16(dst: std.ffi.MutPtr<u8>, pattern: std.ffi.Ptr<u8>, len: std.ffi.CSize) = "memset_pattern16";
    fn memcpy(dst: std.ffi.MutPtr<u8>, src: std.ffi.Ptr<u8>, len: std.ffi.CSize) -> std.ffi.MutPtr<u8> = "memcpy";
}
NEWV32

replace_once(<<'OLDV32', <<'NEWV32', 'v32 RenderState fill_template');
    pub pat_scratch: u64 = 0u64
OLDV32
    pub pat_scratch: u64 = 0u64
    pub fill_template: u64 = 0u64
NEWV32

replace_once(<<'OLDV32', <<'NEWV32', 'v32 allocate template after ctx');
    rs.stride = MacGfx.bitmap_bytes_per_row(rs.cg_bitmap_bpr, pv(rs.ctx))
    if rs.stride == 0u64 { rs.stride = pw * 4u64 }
    rs.data = opt_p(MacGfx.bitmap_data(rs.cg_bitmap_data, pv(rs.ctx)))
OLDV32
    rs.stride = MacGfx.bitmap_bytes_per_row(rs.cg_bitmap_bpr, pv(rs.ctx))
    if rs.stride == 0u64 { rs.stride = pw * 4u64 }
    rs.data = opt_p(MacGfx.bitmap_data(rs.cg_bitmap_data, pv(rs.ctx)))
    let fill_template = cmalloc(rs.stride)
    if fill_template.raw() != 0u64 { rs.fill_template = fill_template.raw() }
NEWV32

replace_once(<<'OLDV32', <<'NEWV32', 'v32 free template');
    free_raw(rs.line_cache)
    free_raw(rs.pat_scratch)
OLDV32
    free_raw(rs.line_cache)
    free_raw(rs.fill_template)
    free_raw(rs.pat_scratch)
NEWV32

replace_once(<<'OLDV32', <<'NEWV32', 'v32 memcpy template fill');
@inline(always)
fn fill_span(base: u64, bytes: u64, p0: u64, pixel: u32) needs { std.Unsafe } {
    let o = 0u64
    let end32 = bytes - (bytes % 32u64)
    while o < end32 {
        m_at<u64>(base.wrapping_add(o)).write(p0)
        m_at<u64>(base.wrapping_add(o).wrapping_add(8u64)).write(p0)
        m_at<u64>(base.wrapping_add(o).wrapping_add(16u64)).write(p0)
        m_at<u64>(base.wrapping_add(o).wrapping_add(24u64)).write(p0)
        o = o.wrapping_add(32u64)
    }
    while o.wrapping_add(8u64) <= bytes {
        m_at<u64>(base.wrapping_add(o)).write(p0)
        o = o.wrapping_add(8u64)
    }
    if o.wrapping_add(4u64) <= bytes {
        m_at<u32>(base.wrapping_add(o)).write(pixel)
    }
}

fn fill_bitmap_rect(rs: RenderState, x: f64, y: f64, w: f64, h: f64, cr: f64, cg: f64, cb: f64, ca: f64) -> bool needs { std.Unsafe } {
    if rs.data == 0u64 || rs.stride == 0u64 { return false }
OLDV32
fn fill_bitmap_rect(rs: RenderState, x: f64, y: f64, w: f64, h: f64, cr: f64, cg: f64, cb: f64, ca: f64) -> bool needs { CLib, std.Unsafe } {
    if rs.data == 0u64 || rs.stride == 0u64 || rs.fill_template == 0u64 || rs.pat_scratch == 0u64 { return false }
NEWV32

replace_once(<<'OLDV32', <<'NEWV32', 'v32 fill body');
    let p0: u64 = pixel.to_u64() | (pixel.to_u64() << 32u64)
    if x0 == 0i64 && x1 == max_x {
        let base = rs.data.wrapping_add(y0.to_u64().wrapping_mul(rs.stride))
        let total = (y1 - y0).to_u64().wrapping_mul(rs.stride)
        fill_span(base, total, p0, pixel)
        return true
    }
    let row_bytes = (x1 - x0).to_u64().wrapping_mul(4u64)
    let xoff = x0.to_u64().wrapping_mul(4u64)
    let row = y0.to_u64()
    let row_end = y1.to_u64()
    while row < row_end {
        let dst = rs.data.wrapping_add(row.wrapping_mul(rs.stride)).wrapping_add(xoff)
        fill_span(dst, row_bytes, p0, pixel)
        row = row.wrapping_add(1u64)
    }
    true
}
OLDV32
    let p0: u64 = pixel.to_u64() | (pixel.to_u64() << 32u64)
    let pat = m_at<u64>(rs.pat_scratch)
    pat.write_at(0u64, p0)
    pat.write_at(1u64, p0)
    if x0 == 0i64 && x1 == max_x {
        let base = rs.data.wrapping_add(y0.to_u64().wrapping_mul(rs.stride))
        let total = (y1 - y0).to_u64().wrapping_mul(rs.stride)
        CLib.memset_pattern16(m_at<u8>(rs.fill_template), p_at<u8>(rs.pat_scratch), std.ffi.CSize.from_u64(rs.stride))
        let _ = CLib.memcpy(m_at<u8>(base), p_at<u8>(rs.fill_template), std.ffi.CSize.from_u64(rs.stride))
        let filled = rs.stride
        while filled < total {
            let remain = total - filled
            let chunk = if remain < filled { remain } else { filled }
            let _ = CLib.memcpy(m_at<u8>(base.wrapping_add(filled)), p_at<u8>(base), std.ffi.CSize.from_u64(chunk))
            filled = filled.wrapping_add(chunk)
        }
        return true
    }
    let row_bytes = (x1 - x0).to_u64().wrapping_mul(4u64)
    let xoff = x0.to_u64().wrapping_mul(4u64)
    CLib.memset_pattern16(m_at<u8>(rs.fill_template), p_at<u8>(rs.pat_scratch), std.ffi.CSize.from_u64(row_bytes))
    let row = y0.to_u64()
    let row_end = y1.to_u64()
    while row < row_end {
        let dst = rs.data.wrapping_add(row.wrapping_mul(rs.stride)).wrapping_add(xoff)
        let _ = CLib.memcpy(m_at<u8>(dst), p_at<u8>(rs.fill_template), std.ffi.CSize.from_u64(row_bytes))
        row = row.wrapping_add(1u64)
    }
    true
}
NEWV32

}

# v33: skip the generic host background fill when the app's display list already
# starts with an opaque borderless full-window quad (the root background).
if (index($src, $marker_v33) < 0) {

replace_once(<<'OLDV33', <<'NEWV33', 'v33 marker');
// rterm mac-host patch v32: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback, full dead-key composition, cached fonts, template-blitted direct bitmap fills, cached CoreText lines, large preserved input queue and custom-only edge resize.
OLDV33
// rterm mac-host patch v33: resize, chords, icon pack images, layers, blur, custom mono font, clipboard, frameless chrome, zoom, responsive host drag, top-edge drag maximize, edge cursors, explicit click activation, display-native BGRA frames with context fallback, full dead-key composition, cached fonts, template-blitted direct bitmap fills, cached CoreText lines, full-cover background elision, large preserved input queue and custom-only edge resize.
NEWV33

replace_once(<<'OLDV33', <<'NEWV33', 'v33 skip host base fill');
    MacGfx.save_gstate(rs.cg_save, pv(rs.ctx))
    if !fill_bitmap_rect(rs, 0.0, 0.0, w, h, 0.11, 0.11, 0.12, 1.0) {
        MacGfx.set_rgb_fill(rs.cg_rgb_fill, pv(rs.ctx), 0.11, 0.11, 0.12, 1.0)
        MacGfx.fill_rect(rs.cg_fill_rect, pv(rs.ctx), 0.0, 0.0, w, h)
    }
OLDV33
    MacGfx.save_gstate(rs.cg_save, pv(rs.ctx))
    let has_full_cover = false
    let fqi = 0u64
    while fqi < quads.len {
        let fq = quads[fqi].b
        if prim_layer_quad(fq) == 0u64 && (b_u32(fq, 36u64) & 32u32) == 0u32 {
            let fx = b_f32(fq, 0u64)
            let fy = b_f32(fq, 4u64)
            let fw = b_f32(fq, 8u64)
            let fh = b_f32(fq, 12u64)
            let fc0 = b_f32(fq, 16u64)
            let fc1 = b_f32(fq, 20u64)
            let fc2 = b_f32(fq, 24u64)
            let fc3 = b_f32(fq, 28u64)
            let fmaxr = b_half(fq, 40u64)
            let fr1 = b_half(fq, 42u64)
            let fr2 = b_half(fq, 44u64)
            let fr3 = b_half(fq, 46u64)
            let fmaxr = if fr1 > fmaxr { fr1 } else { fmaxr }
            let fmaxr = if fr2 > fmaxr { fr2 } else { fmaxr }
            let fmaxr = if fr3 > fmaxr { fr3 } else { fmaxr }
            let fbw = b_half(fq, 48u64)
            let falpha = b_half(fq, 62u64)
            if fc0 == 0.0f32 && fc1 == 0.0f32 && fc2 == 0.0f32 && fc3 == 0.0f32
                && falpha >= 0.999f32 && fbw <= 0.01f32 && fmaxr <= 0.01f32
                && fx <= 0.5 && fy <= 0.5 && fx + fw >= w.to_f32() - 0.5 && fy + fh >= h.to_f32() - 0.5
            {
                has_full_cover = true
                break
            }
        }
        fqi += 1u64
    }
    if !has_full_cover {
        if !fill_bitmap_rect(rs, 0.0, 0.0, w, h, 0.11, 0.11, 0.12, 1.0) {
            MacGfx.set_rgb_fill(rs.cg_rgb_fill, pv(rs.ctx), 0.11, 0.11, 0.12, 1.0)
            MacGfx.fill_rect(rs.cg_fill_rect, pv(rs.ctx), 0.0, 0.0, w, h)
        }
    }
NEWV33

}

open my $out, '>:raw', $path or die "cannot write $path: $!\n";
print {$out} $src;
close $out;
