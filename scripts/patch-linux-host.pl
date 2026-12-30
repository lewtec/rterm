#!/usr/bin/env perl
# Patch the pinned bloody-apps Linux pure-Blood host before building the CLI.
#
# The X11 host drops Ctrl chords whose XLookupString result is non-printable
# (Ctrl+C, Ctrl+1, ...), so terminal control keys and Ctrl+number shortcuts
# never reach the UI. Fall back to the layout keysym for modified chords.
#
# The patch is idempotent: a marker comment records that this revision is
# already applied.
use strict;
use warnings;

my $path = shift @ARGV // die "usage: patch-linux-host.pl <linux_ffi.blood>\n";
open my $in, '<:raw', $path or die "cannot read $path: $!\n";
my $src = do { local $/; <$in> };
close $in;

my $marker_v1 = "// rterm linux-host patch v1";
my $marker_v2 = "// rterm linux-host patch v2";
my $marker_v3 = "// rterm linux-host patch v3";
my $marker_v4 = "// rterm linux-host patch v4";
my $marker_v5 = "// rterm linux-host patch v5";
my $marker_v6 = "// rterm linux-host patch v6";
my $marker_v7 = "// rterm linux-host patch v7";
if (index($src, $marker_v7) >= 0) {
    exit 0;
}

sub replace_once {
    my ($old, $new, $label) = @_;
    my $first = index($src, $old);
    die "patch-linux-host: anchor not found: $label\n" if $first < 0;
    my $second = index($src, $old, $first + length($old));
    die "patch-linux-host: anchor is ambiguous: $label\n" if $second >= 0;
    substr($src, $first, length($old)) = $new;
}

if (index($src, $marker_v1) < 0 && index($src, $marker_v2) < 0 && index($src, $marker_v3) < 0 && index($src, $marker_v4) < 0 && index($src, $marker_v5) < 0 && index($src, $marker_v6) < 0 && index($src, $marker_v7) < 0) {

replace_once(<<'OLD', <<'NEW', 'marker');
    r##"namespace bloody_linux_ffi
OLD
    r##"// rterm linux-host patch v1: printable fallback for Ctrl/Super chords.
namespace bloody_linux_ffi
NEW

replace_once(<<'OLD', <<'NEW', 'ctrl chord keysym fallback');
                let n = XCall.lookup_string(fn_at(host, F_XLOOKUPSTR), key_ev, cur.key_buf, 8i32, cur.lookup_ks, cur.lookup_status)
                if n > 0i32 {
                    let scalar = cur.key_buf.read().to_u32()
                    if scalar >= 32u32 && scalar < 127u32 {
                        if (mods & 0x9u32) != 0u32 {
                            let ch = if scalar >= 65u32 && scalar <= 90u32 { scalar + 32u32 } else { scalar }
                            push_ev(host, 7u32, mods, ch.to_i32(), keycode.to_i32())
                        } else {
                            push_ev(host, 8u32, mods, 0i32, scalar.to_i32())
                        }
                    }
                }
OLD
                let n = XCall.lookup_string(fn_at(host, F_XLOOKUPSTR), key_ev, cur.key_buf, 8i32, cur.lookup_ks, cur.lookup_status)
                let scalar = if n > 0i32 { cur.key_buf.read().to_u32() } else { 0u32 }
                if scalar >= 32u32 && scalar < 127u32 {
                    if (mods & 0x9u32) != 0u32 {
                        let ch = if scalar >= 65u32 && scalar <= 90u32 { scalar + 32u32 } else { scalar }
                        push_ev(host, 7u32, mods, ch.to_i32(), keycode.to_i32())
                    } else {
                        push_ev(host, 8u32, mods, 0i32, scalar.to_i32())
                    }
                } else if (mods & 0x9u32) != 0u32 && ks >= 32u64 && ks < 127u64 {
                    let raw = ks.to_u32()
                    let ch = if raw >= 65u32 && raw <= 90u32 { raw + 32u32 } else { raw }
                    push_ev(host, 7u32, mods, ch.to_i32(), keycode.to_i32())
                }
NEW

}

# v2: two-layer rendering (base then overlay) with draw bands and QUAD_FROST
# backdrop blur, matching ui.engine's frame contract on the pure-Blood Cairo host.
if (index($src, $marker_v2) < 0 && index($src, $marker_v3) < 0 && index($src, $marker_v4) < 0 && index($src, $marker_v5) < 0 && index($src, $marker_v6) < 0 && index($src, $marker_v7) < 0) {

replace_once(<<'OLD', <<'NEW', 'v2 marker');
// rterm linux-host patch v1: printable fallback for Ctrl/Super chords.
OLD
// rterm linux-host patch v2: printable chords, two-layer bands and frosted backdrop blur.
NEW

replace_once(<<'OLD', <<'NEW', 'v2 layer helpers');
@c_fn("blood_ui_present_frame")
OLD
fn prim_layer_quad(b: [u8]) -> u64 {
    if (b_u32(b, 36u64) & 4u32) != 0u32 { 1u64 } else { 0u64 }
}
fn prim_band_quad(b: [u8]) -> u64 {
    ((b_u32(b, 36u64) >> 8u32) & 0xFFu32).to_u64()
}
fn prim_layer_tri(b: [u8]) -> u64 {
    if (b_u32(b, 52u64) & 4u32) != 0u32 { 1u64 } else { 0u64 }
}
fn prim_band_tri(b: [u8]) -> u64 {
    ((b_u32(b, 52u64) >> 8u32) & 0xFFu32).to_u64()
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
fn draw_frost(host: u64, cr: std.ffi.MutPtr<()>, b: [u8], clips: [ClipRect], clip_count: u64,
    blur_surf: std.ffi.MutPtr<()>, sw: u64, sh: u64) needs { std.Unsafe, XCall, CairoCall } {
    let flags = b_u32(b, 36u64)
    if (flags & 16u32) == 0u32 { return }
    let frost_a = b_half(b, 54u64).to_f64()
    if !(frost_a > 0.004) { return }
    if blur_surf.is_null() || sw == 0u64 || sh == 0u64 { return }
    let rx = b_f32(b, 0u64).to_f64()
    let ry = b_f32(b, 4u64).to_f64()
    let rw = b_f32(b, 8u64).to_f64()
    let rh = b_f32(b, 12u64).to_f64()
    if !(rw > 1.0) || !(rh > 1.0) { return }
    let rtl = b_half(b, 40u64).to_f64()
    let rtr = b_half(b, 42u64).to_f64()
    let rbr = b_half(b, 44u64).to_f64()
    let rbl = b_half(b, 46u64).to_f64()
    let cur = st_read(host)
    let w = cur.width.to_f64()
    let h = cur.height.to_f64()
    let clx = 0.0
    let cly = 0.0
    let clw = w
    let clh = h
    if (flags & 32u32) != 0u32 {
        let slot = (flags >> 16u32).to_u64()
        if slot >= clip_count { return }
        let cb = clips[slot].b
        let x = b_f32(cb, 0u64).to_f64()
        let y = b_f32(cb, 4u64).to_f64()
        let cw = b_f32(cb, 8u64).to_f64()
        let ch = b_f32(cb, 12u64).to_f64()
        if !(cw > 0.0) || !(ch > 0.0) { return }
        let x0 = std.f64.max(clx, x)
        let y0 = std.f64.max(cly, y)
        let x1 = std.f64.min(clx + clw, x + cw)
        let y1 = std.f64.min(clh + cly, y + ch)
        clx = x0; cly = y0; clw = x1 - x0; clh = y1 - y0
    } else {
        let c0 = b_f32(b, 16u64)
        let c1 = b_f32(b, 20u64)
        let c2 = b_f32(b, 24u64)
        let c3 = b_f32(b, 28u64)
        if c0 != 0.0f32 || c1 != 0.0f32 || c2 != 0.0f32 || c3 != 0.0f32 {
            if !(c2 > 0.0f32) || !(c3 > 0.0f32) { return }
            let x0 = std.f64.max(clx, c0.to_f64())
            let y0 = std.f64.max(cly, c1.to_f64())
            let x1 = std.f64.min(clx + clw, c0.to_f64() + c2.to_f64())
            let y1 = std.f64.min(cly + clh, c1.to_f64() + c3.to_f64())
            clx = x0; cly = y0; clw = x1 - x0; clh = y1 - y0
        }
    }
    if !(clw > 0.0) || !(clh > 0.0) { return }
    let _ = CairoCall.save(fn_at(host, F_CSAVE), cr)
    clip_rect(host, cr, clx, cly, clw, clh)
    rounded_path(host, cr, rx, ry, rw, rh, rtl, rtr, rbr, rbl)
    let _ = CairoCall.clip(fn_at(host, F_CCLIP), cr)
    let pat = CairoCall.pattern_for_surface(fn_at(host, F_CPATSURF), blur_surf)
    if !pat.is_null() {
        let mat = cur.matrix
        mat.write_at(0u64, sw.to_f64() / w)
        mat.write_at(1u64, 0.0)
        mat.write_at(2u64, 0.0)
        mat.write_at(3u64, sh.to_f64() / h)
        mat.write_at(4u64, 0.0)
        mat.write_at(5u64, 0.0)
        let _ = CairoCall.pattern_set_matrix(fn_at(host, F_CPATMAT), pat, mat)
        let _ = CairoCall.pattern_set_filter(fn_at(host, F_CPATFILTER), pat, 4i32)
        let _ = CairoCall.source(fn_at(host, F_CSOURCE), cr, pat)
        let _ = CairoCall.paint_alpha(fn_at(host, F_CPAINT_A), cr, frost_a)
        let _ = CairoCall.pattern_destroy(fn_at(host, F_CPATDESTROY), pat)
    }
    let _ = CairoCall.restore(fn_at(host, F_CRESTORE), cr)
}

fn present_layer(host: u64, cr: std.ffi.MutPtr<()>, layer: u64, max_band: u64,
    quads: [QuadInst], tris: [TriInst], images: [ImageInst], runs: [TextRun],
    text_bytes: [u8], clips: [ClipRect], blur_surf: std.ffi.MutPtr<()>, sw: u64, sh: u64)
    needs { std.Unsafe, XCall, CairoCall } {
    let band = 0u64
    while band <= max_band {
        let qi = 0u64
        while qi < quads.len {
            let qb = quads[qi].b
            if prim_layer_quad(qb) == layer && prim_band_quad(qb) == band {
                if layer == 1u64 {
                    draw_frost(host, cr, qb, clips, clips.len, blur_surf, sw, sh)
                }
                draw_quad(host, cr, qb, clips, clips.len)
            }
            qi += 1u64
        }
        let ti = 0u64
        while ti < tris.len {
            let tb = tris[ti].b
            if prim_layer_tri(tb) == layer && prim_band_tri(tb) == band {
                draw_tri(host, cr, tb, clips, clips.len)
            }
            ti += 1u64
        }
        let ii = 0u64
        while ii < images.len {
            let ib = images[ii].b
            if prim_layer_image(ib) == layer && prim_band_image(ib) == band {
                draw_image(host, cr, ib, clips, clips.len)
            }
            ii += 1u64
        }
        let ri = 0u64
        while ri < runs.len {
            let rb = runs[ri].b
            if prim_layer_run(rb) == layer && prim_band_run(rb) == band {
                draw_text(host, cr, rb, clips, clips.len, text_bytes)
            }
            ri += 1u64
        }
        band += 1u64
    }
}

@c_fn("blood_ui_present_frame")
NEW

replace_once(<<'OLD', <<'NEW', 'v2 present_frame');
@c_fn("blood_ui_present_frame")
pub fn present_frame(host: u64, quads: [QuadInst], tris: [TriInst], icons: [u8], runs: [TextRun], text_bytes: [u8], strokes: [u8], images: [ImageInst], clips: [ClipRect], flags: u64, sidebar_w_milli: u64) -> u64 {
    let _ = (icons, strokes, flags, sidebar_w_milli)
    provide { std.Unsafe } {
        provide { XCall, CairoCall } {
            if host == 0u64 { return 0u64 }
            let cur = st_read(host)
            let cr = cur.cr
            if cr.is_null() { return 0u64 }
            let surf = cur.surf
            let _ = CairoCall.save(fn_at(host, F_CSAVE), cr)
            let cw = cur.width.to_f64()
            let ch = cur.height.to_f64()
            rgba(host, cr, 0.0, 0.0, 0.0, 1.0)
            let _ = CairoCall.paint(fn_at(host, F_CPAINT), cr)
            let i = 0u64
            while i < quads.len { draw_quad(host, cr, quads[i].b, clips, clips.len); i += 1u64 }
            let ti = 0u64
            while ti < tris.len { draw_tri(host, cr, tris[ti].b, clips, clips.len); ti += 1u64 }
            let ii = 0u64
            while ii < images.len { draw_image(host, cr, images[ii].b, clips, clips.len); ii += 1u64 }
            let ri = 0u64
            while ri < runs.len { draw_text(host, cr, runs[ri].b, clips, clips.len, text_bytes); ri += 1u64 }
            let _ = CairoCall.restore(fn_at(host, F_CRESTORE), cr)
            let _ = CairoCall.surface_flush(fn_at(host, F_CFLUSH), surf)
            if !cur.display.is_null() && cur.pixmap.to_u64() != 0u64 && cur.win.to_u64() != 0u64 && !cur.gc.is_null() {
                let _ = XCall.copy_area(fn_at(host, F_XCOPYAREA), cur.display, cur.pixmap, cur.win, cur.gc, 0i32, 0i32, cur.width, cur.height, 0i32, 0i32)
            }
            if !cur.display.is_null() {
                let _ = XCall.flush(fn_at(host, F_XFLUSH), cur.display)
            }
            let _ = (cw, ch)
            1u64
        }
    }
}
OLD
@c_fn("blood_ui_present_frame")
pub fn present_frame(host: u64, quads: [QuadInst], tris: [TriInst], icons: [u8], runs: [TextRun], text_bytes: [u8], strokes: [u8], images: [ImageInst], clips: [ClipRect], flags: u64, sidebar_w_milli: u64) -> u64 {
    let _ = (icons, strokes, flags, sidebar_w_milli)
    provide { std.Unsafe, LinuxSys } {
        provide { XCall, CairoCall } {
            if host == 0u64 { return 0u64 }
            let cur = st_read(host)
            let cr = cur.cr
            if cr.is_null() { return 0u64 }
            let surf = cur.surf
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
            let tn = 0u64
            while tn < tris.len {
                let tb = tris[tn].b
                let band = prim_band_tri(tb)
                if band > max_band { max_band = band }
                if prim_layer_tri(tb) == 1u64 { has_overlay = true }
                tn += 1u64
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
            let _ = CairoCall.save(fn_at(host, F_CSAVE), cr)
            if !has_overlay {
                rgba(host, cr, 0.0, 0.0, 0.0, 1.0)
                let _ = CairoCall.paint(fn_at(host, F_CPAINT), cr)
                present_layer(host, cr, 0u64, max_band, quads, tris, images, runs, text_bytes, clips, std.ffi.MutPtr.null<()>(), 0u64, 0u64)
            } else {
                let w64 = cur.width.to_u64()
                let h64 = cur.height.to_u64()
                let base_buf = alloc_bytes(w64 * h64 * 4u64)
                let base_surf = if base_buf.is_null() {
                    std.ffi.MutPtr.null<()>()
                } else {
                    CairoCall.image_surface_create(fn_at(host, F_CIMGSURF), base_buf, 0i32, cur.width.to_i32(), cur.height.to_i32(), cur.width.to_i32() * 4i32)
                }
                let base_cr = if base_surf.is_null() { std.ffi.MutPtr.null<()>() } else { CairoCall.create(fn_at(host, F_CCREATE), base_surf) }
                if base_surf.is_null() || base_cr.is_null() {
                    rgba(host, cr, 0.0, 0.0, 0.0, 1.0)
                    let _ = CairoCall.paint(fn_at(host, F_CPAINT), cr)
                    present_layer(host, cr, 0u64, max_band, quads, tris, images, runs, text_bytes, clips, std.ffi.MutPtr.null<()>(), 0u64, 0u64)
                    present_layer(host, cr, 1u64, max_band, quads, tris, images, runs, text_bytes, clips, std.ffi.MutPtr.null<()>(), 0u64, 0u64)
                } else {
                    rgba(host, base_cr, 0.0, 0.0, 0.0, 1.0)
                    let _ = CairoCall.paint(fn_at(host, F_CPAINT), base_cr)
                    present_layer(host, base_cr, 0u64, max_band, quads, tris, images, runs, text_bytes, clips, std.ffi.MutPtr.null<()>(), 0u64, 0u64)
                    let base_pat = CairoCall.pattern_for_surface(fn_at(host, F_CPATSURF), base_surf)
                    if !base_pat.is_null() {
                        let _ = CairoCall.source(fn_at(host, F_CSOURCE), cr, base_pat)
                        let _ = CairoCall.paint(fn_at(host, F_CPAINT), cr)
                        let _ = CairoCall.pattern_destroy(fn_at(host, F_CPATDESTROY), base_pat)
                    }
                    let bw_u = cur.width / 6u32
                    let bh_u = cur.height / 6u32
                    let bw = if bw_u == 0u32 { 1u32 } else { bw_u }
                    let bh = if bh_u == 0u32 { 1u32 } else { bh_u }
                    let blur_buf = if has_frost { alloc_bytes(bw.to_u64() * bh.to_u64() * 4u64) } else { std.ffi.MutPtr.null<u8>() }
                    let blur_surf = if blur_buf.is_null() {
                        std.ffi.MutPtr.null<()>()
                    } else {
                        CairoCall.image_surface_create(fn_at(host, F_CIMGSURF), blur_buf, 0i32, bw.to_i32(), bh.to_i32(), bw.to_i32() * 4i32)
                    }
                    if !blur_surf.is_null() {
                        let blur_cr = CairoCall.create(fn_at(host, F_CCREATE), blur_surf)
                        if !blur_cr.is_null() {
                            let bpat = CairoCall.pattern_for_surface(fn_at(host, F_CPATSURF), base_surf)
                            if !bpat.is_null() {
                                let mat = cur.matrix
                                mat.write_at(0u64, cur.width.to_f64() / bw.to_f64())
                                mat.write_at(1u64, 0.0)
                                mat.write_at(2u64, 0.0)
                                mat.write_at(3u64, cur.height.to_f64() / bh.to_f64())
                                mat.write_at(4u64, 0.0)
                                mat.write_at(5u64, 0.0)
                                let _ = CairoCall.pattern_set_matrix(fn_at(host, F_CPATMAT), bpat, mat)
                                let _ = CairoCall.pattern_set_filter(fn_at(host, F_CPATFILTER), bpat, 1i32)
                                let _ = CairoCall.source(fn_at(host, F_CSOURCE), blur_cr, bpat)
                                let _ = CairoCall.paint(fn_at(host, F_CPAINT), blur_cr)
                                let _ = CairoCall.pattern_destroy(fn_at(host, F_CPATDESTROY), bpat)
                            }
                            let _ = CairoCall.destroy(fn_at(host, F_CDESTROY), blur_cr)
                        }
                    }
                    present_layer(host, cr, 1u64, max_band, quads, tris, images, runs, text_bytes, clips, blur_surf, bw.to_u64(), bh.to_u64())
                    let _ = CairoCall.destroy(fn_at(host, F_CDESTROY), base_cr)
                    let _ = CairoCall.surface_destroy(fn_at(host, F_CSDESTROY), base_surf)
                    let _ = LinuxSys.free(base_buf)
                    if !blur_surf.is_null() {
                        let _ = CairoCall.surface_destroy(fn_at(host, F_CSDESTROY), blur_surf)
                    }
                    if !blur_buf.is_null() {
                        let _ = LinuxSys.free(blur_buf)
                    }
                }
            }
            let _ = CairoCall.restore(fn_at(host, F_CRESTORE), cr)
            let _ = CairoCall.surface_flush(fn_at(host, F_CFLUSH), surf)
            if !cur.display.is_null() && cur.pixmap.to_u64() != 0u64 && cur.win.to_u64() != 0u64 && !cur.gc.is_null() {
                let _ = XCall.copy_area(fn_at(host, F_XCOPYAREA), cur.display, cur.pixmap, cur.win, cur.gc, 0i32, 0i32, cur.width, cur.height, 0i32, 0i32)
            }
            if !cur.display.is_null() {
                let _ = XCall.flush(fn_at(host, F_XFLUSH), cur.display)
            }
            1u64
        }
    }
}
NEW

}

if (index($src, $marker_v3) < 0 && index($src, $marker_v4) < 0 && index($src, $marker_v5) < 0 && index($src, $marker_v6) < 0 && index($src, $marker_v7) < 0) {

# v3: keep enough image slots for the app icon and the UI icon pack.
replace_once(<<'OLDV3', <<'NEWV3', 'v3 marker');
// rterm linux-host patch v2: printable chords, two-layer bands and frosted backdrop blur.
OLDV3
// rterm linux-host patch v3: printable chords, layers, blur and image slots.
NEWV3

replace_once(<<'OLDV3', <<'NEWV3', 'v3 image slots');
const S_IMG_SLOTS: u64 = 4u64
OLDV3
const S_IMG_SLOTS: u64 = 8u64
NEWV3

}

if (index($src, $marker_v4) < 0 && index($src, $marker_v5) < 0 && index($src, $marker_v6) < 0 && index($src, $marker_v7) < 0) {

# v4: honor WindowHost.font on the monospace slot for custom terminal fonts.
replace_once(<<'OLDV4', <<'NEWV4', 'v4 marker');
// rterm linux-host patch v3: printable chords, layers, blur and image slots.
OLDV4
// rterm linux-host patch v4: printable chords, layers, blur, images and custom mono font.
NEWV4

replace_once(<<'OLDV4', <<'NEWV4', 'v4 HostState font_buf');
    pub text_ext: std.ffi.MutPtr<f64>,
    pub font_ext: std.ffi.MutPtr<f64>,
    pub lookup_ks: std.ffi.MutPtr<XWordCell>,
OLDV4
    pub text_ext: std.ffi.MutPtr<f64>,
    pub font_ext: std.ffi.MutPtr<f64>,
    pub font_buf: std.ffi.MutPtr<u8>,
    pub lookup_ks: std.ffi.MutPtr<XWordCell>,
NEWV4

replace_once(<<'OLDV4', <<'NEWV4', 'v4 empty_host font_buf');
        text_ext: std.ffi.MutPtr.null<f64>(),
        font_ext: std.ffi.MutPtr.null<f64>(),
        lookup_ks: std.ffi.MutPtr.null<XWordCell>(),
OLDV4
        text_ext: std.ffi.MutPtr.null<f64>(),
        font_ext: std.ffi.MutPtr.null<f64>(),
        font_buf: std.ffi.MutPtr.null<u8>(),
        lookup_ks: std.ffi.MutPtr.null<XWordCell>(),
NEWV4

replace_once(<<'OLDV4', <<'NEWV4', 'v4 release font_buf');
    free_typed(st.font_ext)
    free_typed(st.lookup_ks)
OLDV4
    free_typed(st.font_ext)
    free_typed(st.font_buf)
    free_typed(st.lookup_ks)
NEWV4

replace_once(<<'OLDV4', <<'NEWV4', 'v4 alloc font_buf');
    st.font_ext = alloc_typed<f64>(8u64)
    st.lookup_ks = alloc_typed<XWordCell>(1u64)
OLDV4
    st.font_ext = alloc_typed<f64>(8u64)
    st.font_buf = alloc_bytes(128u64)
    st.lookup_ks = alloc_typed<XWordCell>(1u64)
NEWV4

replace_once(<<'OLDV4', <<'NEWV4', 'v4 check font_buf');
        || st.font_ext.is_null() || st.lookup_ks.is_null() || st.lookup_status.is_null() || st.proto_cell.is_null()
    {
        release_host_state(st)
        let _ = LinuxSys.free(m)
        return 0u64
    }
OLDV4
        || st.font_ext.is_null() || st.font_buf.is_null() || st.lookup_ks.is_null() || st.lookup_status.is_null() || st.proto_cell.is_null()
    {
        release_host_state(st)
        let _ = LinuxSys.free(m)
        return 0u64
    }
    st.font_buf.write_at(0u64, 0u8)
NEWV4

replace_once(<<'OLDV4', <<'NEWV4', 'v4 CairoCall font_face pointer');
    @indirect fn font_face(fp: u64, cr: std.ffi.MutPtr<()>, family: std.ffi.CStr, slant: i32, weight: i32);
OLDV4
    @indirect fn font_face(fp: u64, cr: std.ffi.MutPtr<()>, family: std.ffi.Ptr<u8>, slant: i32, weight: i32);
NEWV4

replace_once(<<'OLDV4', <<'NEWV4', 'v4 font_for custom family');
fn font_for(host: u64, cr: std.ffi.MutPtr<()>, face: u8, size_pt: f64) needs { std.Unsafe, XCall, CairoCall } {
    let mono = face == 4u8 || face == 6u8
    let family = if mono { std.ffi.cstr_static("monospace") } else { std.ffi.cstr_static("sans") }
    let bold = face == 1u8 || face == 2u8 || face == 3u8 || face == 6u8
    CairoCall.font_face(fn_at(host, F_CFONT), cr, family, 0i32, if bold { 1i32 } else { 0i32 })
    CairoCall.font_size(fn_at(host, F_CFONTSIZE), cr, size_pt)
}
OLDV4
fn font_for(host: u64, cr: std.ffi.MutPtr<()>, face: u8, size_pt: f64) needs { std.Unsafe, XCall, CairoCall } {
    let mono = face == 4u8 || face == 6u8
    let cur = st_read(host)
    let family: std.ffi.Ptr<u8> = if mono && !cur.font_buf.is_null() && cur.font_buf.read() != 0u8 {
        std.ffi.Ptr.as_const(cur.font_buf)
    } else if mono {
        std.ffi.Ptr.from_raw<u8>(std.ffi.CStr.as_ptr(std.ffi.cstr_static("monospace")))
    } else {
        std.ffi.Ptr.from_raw<u8>(std.ffi.CStr.as_ptr(std.ffi.cstr_static("sans")))
    }
    let bold = face == 1u8 || face == 2u8 || face == 3u8 || face == 6u8
    CairoCall.font_face(fn_at(host, F_CFONT), cr, family, 0i32, if bold { 1i32 } else { 0i32 })
    CairoCall.font_size(fn_at(host, F_CFONTSIZE), cr, size_pt)
}
NEWV4

replace_once(<<'OLDV4', <<'NEWV4', 'v4 font binding');
@c_fn("blood_ui_font")
pub fn font(host: u64, face: u64, spec: [u8], weight: u64) -> u64 { let _ = (host, face, spec, weight); 1u64 }
OLDV4
@c_fn("blood_ui_font")
pub fn font(host: u64, face: u64, spec: [u8], weight: u64) -> u64 {
    let _ = (face, weight)
    provide { std.Unsafe } {
        if host == 0u64 { return 0u64 }
        let st = st_read(host)
        if st.font_buf.is_null() { return 0u64 }
        let n = if spec.len < 127u64 { spec.len } else { 127u64 }
        let i = 0u64
        while i < n {
            st.font_buf.write_at(i, spec[i])
            i += 1u64
        }
        st.font_buf.write_at(n, 0u8)
        1u64
    }
}
NEWV4

}

if (index($src, $marker_v5) < 0 && index($src, $marker_v6) < 0 && index($src, $marker_v7) < 0) {

# v5: real X11 CLIPBOARD/PRIMARY selection read/write for terminal and field copy/paste.
replace_once(<<'OLDV5', <<'NEWV5', 'v5 marker');
// rterm linux-host patch v4: printable chords, layers, blur, images and custom mono font.
OLDV5
// rterm linux-host patch v5: printable chords, layers, blur, images, custom mono font and X11 clipboard.
NEWV5

replace_once(<<'OLDV5', <<'NEWV5', 'v5 HostState clipboard fields');
    pub font_buf: std.ffi.MutPtr<u8>,
    pub lookup_ks: std.ffi.MutPtr<XWordCell>,
OLDV5
    pub font_buf: std.ffi.MutPtr<u8>,
    pub clip_buf: std.ffi.MutPtr<u8>,
    pub clip_len: u64,
    pub clip_read: std.ffi.MutPtr<u8>,
    pub clip_read_len: u64,
    pub clip_read_fresh: bool,
    pub clip_read_done: bool,
    pub clip_read_ok: bool,
    pub atom_clip: u64,
    pub atom_primary: u64,
    pub atom_utf8: u64,
    pub atom_targets: u64,
    pub atom_string: u64,
    pub atom_text: u64,
    pub atom_prop: u64,
    pub lookup_ks: std.ffi.MutPtr<XWordCell>,
NEWV5

replace_once(<<'OLDV5', <<'NEWV5', 'v5 empty_host clipboard fields');
        font_buf: std.ffi.MutPtr.null<u8>(),
        lookup_ks: std.ffi.MutPtr.null<XWordCell>(),
OLDV5
        font_buf: std.ffi.MutPtr.null<u8>(),
        clip_buf: std.ffi.MutPtr.null<u8>(),
        clip_len: 0u64,
        clip_read: std.ffi.MutPtr.null<u8>(),
        clip_read_len: 0u64,
        clip_read_fresh: false,
        clip_read_done: false,
        clip_read_ok: false,
        atom_clip: 0u64,
        atom_primary: 0u64,
        atom_utf8: 0u64,
        atom_targets: 0u64,
        atom_string: 0u64,
        atom_text: 0u64,
        atom_prop: 0u64,
        lookup_ks: std.ffi.MutPtr.null<XWordCell>(),
NEWV5

replace_once(<<'OLDV5', <<'NEWV5', 'v5 release clipboard buffers');
    free_typed(st.font_buf)
    free_typed(st.lookup_ks)
OLDV5
    free_typed(st.font_buf)
    free_typed(st.clip_buf)
    free_typed(st.clip_read)
    free_typed(st.lookup_ks)
NEWV5

replace_once(<<'OLDV5', <<'NEWV5', 'v5 selection event structs');
/// One pointer-width word for C out-parameters declared as `unsigned long *` (KeySym, Atom).
@repr(C) @derive(Copy)
struct XWordCell { pub bits: std.ffi.Ptr<()> }
OLDV5
/// One pointer-width word for C out-parameters declared as `unsigned long *` (KeySym, Atom).
@repr(C) @derive(Copy)
struct XWordCell { pub bits: std.ffi.Ptr<()> }
@repr(C) @derive(Copy)
struct XSelectionRequestEvent {
    pub ty: i32,
    pub serial: std.ffi.Ptr<()>,
    pub send_event: i32,
    pub display: std.ffi.MutPtr<()>,
    pub owner: std.ffi.Ptr<()>,
    pub requestor: std.ffi.Ptr<()>,
    pub selection: std.ffi.Ptr<()>,
    pub target: std.ffi.Ptr<()>,
    pub property: std.ffi.Ptr<()>,
    pub time: std.ffi.Ptr<()>,
}
@repr(C) @derive(Copy)
struct XSelectionEvent {
    pub ty: i32,
    pub serial: std.ffi.Ptr<()>,
    pub send_event: i32,
    pub display: std.ffi.MutPtr<()>,
    pub requestor: std.ffi.Ptr<()>,
    pub selection: std.ffi.Ptr<()>,
    pub target: std.ffi.Ptr<()>,
    pub property: std.ffi.Ptr<()>,
    pub time: std.ffi.Ptr<()>,
}
NEWV5

replace_once(<<'OLDV5', <<'NEWV5', 'v5 modbits primary ctrl');
fn modbits(state: u32) -> u32 {
    let m = 0u32
    if (state & 1u32) != 0u32 { m |= 2u32 }
    if (state & 4u32) != 0u32 { m |= 8u32 }
    if (state & 8u32) != 0u32 { m |= 4u32 }
    if (state & 64u32) != 0u32 { m |= 1u32 }
    m
}
OLDV5
fn modbits(state: u32) -> u32 {
    let m = 0u32
    if (state & 1u32) != 0u32 { m |= 2u32 }
    if (state & 4u32) != 0u32 { m |= 1u32 }
    if (state & 8u32) != 0u32 { m |= 4u32 }
    if (state & 64u32) != 0u32 { m |= 8u32 }
    m
}
NEWV5

replace_once(<<'OLDV5', <<'NEWV5', 'v5 XCall clipboard bindings');
    @indirect fn free_gc(fp: u64, display: std.ffi.MutPtr<()>, gc: std.ffi.MutPtr<()>) -> i32;
}
OLDV5
    @indirect fn free_gc(fp: u64, display: std.ffi.MutPtr<()>, gc: std.ffi.MutPtr<()>) -> i32;
    @indirect fn set_selection_owner(fp: u64, display: std.ffi.MutPtr<()>, selection: std.ffi.CULong, owner: std.ffi.CULong, time: std.ffi.CULong) -> i32;
    @indirect fn get_selection_owner(fp: u64, display: std.ffi.MutPtr<()>, selection: std.ffi.CULong) -> std.ffi.CULong;
    @indirect fn convert_selection(fp: u64, display: std.ffi.MutPtr<()>, selection: std.ffi.CULong, target: std.ffi.CULong, property: std.ffi.CULong, requestor: std.ffi.CULong, time: std.ffi.CULong) -> i32;
    @indirect fn change_property(fp: u64, display: std.ffi.MutPtr<()>, win: std.ffi.CULong, property: std.ffi.CULong, ty: std.ffi.CULong, format: i32, mode: i32, data: std.ffi.Ptr<u8>, nelements: i32) -> i32;
    @indirect fn get_window_property(fp: u64, display: std.ffi.MutPtr<()>, win: std.ffi.CULong, property: std.ffi.CULong, offset: std.ffi.CLong, length: std.ffi.CLong, delete: i32, req_type: std.ffi.CULong, actual_type: std.ffi.MutPtr<XWordCell>, actual_format: std.ffi.MutPtr<i32>, nitems: std.ffi.MutPtr<XWordCell>, bytes_after: std.ffi.MutPtr<XWordCell>, prop_return: std.ffi.MutPtr<XWordCell>) -> i32;
    @indirect fn delete_property(fp: u64, display: std.ffi.MutPtr<()>, win: std.ffi.CULong, property: std.ffi.CULong) -> i32;
    @indirect fn send_event(fp: u64, display: std.ffi.MutPtr<()>, win: std.ffi.CULong, propagate: i32, event_mask: std.ffi.CLong, ev: std.ffi.MutPtr<()>) -> i32;
    @indirect fn xfree(fp: u64, p: std.ffi.MutPtr<()>) -> i32;
}
NEWV5

replace_once(<<'OLDV5', <<'NEWV5', 'v5 XCall slot constants');
const F_XFREEGC: u64 = 88u64
OLDV5
const F_XFREEGC: u64 = 88u64
const F_XSETOWN: u64 = 89u64
const F_XGETOWN: u64 = 90u64
const F_XCONVERT: u64 = 91u64
const F_XCHANGEPROP: u64 = 92u64
const F_XGETPROP: u64 = 93u64
const F_XDELPROP: u64 = 94u64
const F_XSEND: u64 = 95u64
const F_XFREE: u64 = 96u64
NEWV5

replace_once(<<'OLDV5', <<'NEWV5', 'v5 load_x11 clipboard symbols');
        && load_fn(host, lib, F_XFREEGC, std.ffi.cstr_static("XFreeGC"))
}
OLDV5
        && load_fn(host, lib, F_XFREEGC, std.ffi.cstr_static("XFreeGC"))
        && load_fn(host, lib, F_XSETOWN, std.ffi.cstr_static("XSetSelectionOwner"))
        && load_fn(host, lib, F_XGETOWN, std.ffi.cstr_static("XGetSelectionOwner"))
        && load_fn(host, lib, F_XCONVERT, std.ffi.cstr_static("XConvertSelection"))
        && load_fn(host, lib, F_XCHANGEPROP, std.ffi.cstr_static("XChangeProperty"))
        && load_fn(host, lib, F_XGETPROP, std.ffi.cstr_static("XGetWindowProperty"))
        && load_fn(host, lib, F_XDELPROP, std.ffi.cstr_static("XDeleteProperty"))
        && load_fn(host, lib, F_XSEND, std.ffi.cstr_static("XSendEvent"))
        && load_fn(host, lib, F_XFREE, std.ffi.cstr_static("XFree"))
}
NEWV5

replace_once(<<'OLDV5', <<'NEWV5', 'v5 clipboard helper functions');
fn destroy_backing(host: u64) needs { std.Unsafe, XCall, CairoCall } {
OLDV5
fn clipboard_clear_read(host: u64) needs { std.Unsafe, LinuxSys } {
    let cur = st_read(host)
    if !cur.clip_read.is_null() {
        let _ = LinuxSys.free(cur.clip_read)
        cur.clip_read = std.ffi.MutPtr.null<u8>()
    }
    cur.clip_read_len = 0u64
    cur.clip_read_done = false
    cur.clip_read_ok = false
    st_write(host, cur)
}

fn serve_selection_request(host: u64, req: XSelectionRequestEvent) needs { std.Unsafe, XCall } {
    let cur = st_read(host)
    if cur.display.is_null() || cur.xevent.is_null() { return }
    let target = req.target.raw()
    let property = if req.property.raw() != 0u64 { req.property.raw() } else { target }
    let out_prop = property
    let ok = false
    if target == cur.atom_targets && !cur.scratch.is_null() {
        let words: std.ffi.MutPtr<u64> = mut_at<u64>(cur.scratch.raw())
        words.write_at(0u64, cur.atom_utf8)
        words.write_at(1u64, cur.atom_string)
        words.write_at(2u64, cur.atom_text)
        let _ = XCall.change_property(fn_at(host, F_XCHANGEPROP), cur.display, xcu(req.requestor.raw()), xcu(property), xcu(cur.atom_targets), 32i32, 0i32, std.ffi.Ptr.from_raw<u8>(cur.scratch.raw()), 3i32)
        ok = true
    } else if target == cur.atom_utf8 || target == cur.atom_string || target == cur.atom_text {
        if !cur.clip_buf.is_null() && cur.clip_len > 0u64 {
            let ty = if target == cur.atom_string { cur.atom_string } else { cur.atom_utf8 }
            let _ = XCall.change_property(fn_at(host, F_XCHANGEPROP), cur.display, xcu(req.requestor.raw()), xcu(property), xcu(ty), 8i32, 0i32, std.ffi.Ptr.as_const(cur.clip_buf), cur.clip_len.to_i32())
            ok = true
        }
    }
    if !ok { out_prop = 0u64 }
    let notify = XSelectionEvent {
        ty: 31i32,
        serial: std.ffi.Ptr.null<()>(),
        send_event: 0i32,
        display: cur.display,
        requestor: req.requestor,
        selection: req.selection,
        target: req.target,
        property: std.ffi.Ptr.from_raw<()>(out_prop),
        time: req.time,
    }
    mut_at<XSelectionEvent>(cur.xevent.raw()).write(notify)
    let _ = XCall.send_event(fn_at(host, F_XSEND), cur.display, xcu(req.requestor.raw()), 0i32, std.ffi.CLong.from_i64(0i64), cur.xevent)
    let _ = XCall.flush(fn_at(host, F_XFLUSH), cur.display)
}

fn finish_selection_read(host: u64, sev: XSelectionEvent) needs { std.Unsafe, LinuxSys, XCall } {
    let cur = st_read(host)
    if cur.display.is_null() || cur.scratch.is_null() { return }
    let prop = sev.property.raw()
    let data: std.ffi.MutPtr<u8> = std.ffi.MutPtr.null<u8>()
    let nbytes = 0u64
    let ok = false
    if prop != 0u64 && sev.selection.raw() == cur.atom_clip {
        let aux = cur.scratch.raw()
        let atype_p = mut_at<XWordCell>(aux + 0u64)
        let fmt_p = mut_at<i32>(aux + 8u64)
        let nitems_p = mut_at<XWordCell>(aux + 16u64)
        let after_p = mut_at<XWordCell>(aux + 24u64)
        let prop_p = mut_at<XWordCell>(aux + 32u64)
        atype_p.write(xword_cell(0u64))
        fmt_p.write(0i32)
        nitems_p.write(xword_cell(0u64))
        after_p.write(xword_cell(0u64))
        prop_p.write(xword_cell(0u64))
        let status = XCall.get_window_property(fn_at(host, F_XGETPROP), cur.display, cur.win, xcu(prop), std.ffi.CLong.from_i64(0i64), std.ffi.CLong.from_i64(4_194_304i64), 1i32, xcu(0u64), atype_p, fmt_p, nitems_p, after_p, prop_p)
        let fmt = fmt_p.read()
        let nitems = nitems_p.read().bits.raw()
        let raw = prop_p.read().bits.raw()
        if raw != 0u64 {
            if status == 0i32 && fmt == 8i32 && nitems > 0u64 && nitems <= 16_777_216u64 {
                let buf = alloc_bytes(nitems)
                if !buf.is_null() {
                    let src: std.ffi.Ptr<u8> = std.ffi.Ptr.from_raw<u8>(raw)
                    let i = 0u64
                    while i < nitems {
                        buf.write_at(i, src.read_at(i))
                        i += 1u64
                    }
                    data = buf
                    nbytes = nitems
                    ok = true
                }
            }
            let _ = XCall.xfree(fn_at(host, F_XFREE), mut_at<()>(raw))
        } else if status == 0i32 {
            ok = true
        }
    }
    if !cur.clip_read.is_null() {
        let _ = LinuxSys.free(cur.clip_read)
    }
    cur.clip_read = data
    cur.clip_read_len = nbytes
    cur.clip_read_done = true
    cur.clip_read_ok = ok
    st_write(host, cur)
}

fn clipboard_fetch(host: u64) -> bool needs { std.Unsafe, LinuxSys, XCall, CairoCall } {
    let cur = st_read(host)
    if cur.display.is_null() || cur.win.to_u64() == 0u64 || cur.atom_clip == 0u64 { return false }
    clipboard_clear_read(host)
    let owner = XCall.get_selection_owner(fn_at(host, F_XGETOWN), cur.display, xcu(cur.atom_clip)).to_u64()
    if owner == 0u64 { return false }
    if owner == cur.win.to_u64() {
        if cur.clip_buf.is_null() || cur.clip_len == 0u64 || cur.clip_len > 16_777_216u64 { return false }
        let buf = alloc_bytes(cur.clip_len)
        if buf.is_null() { return false }
        let i = 0u64
        while i < cur.clip_len {
            buf.write_at(i, cur.clip_buf.read_at(i))
            i += 1u64
        }
        let now = st_read(host)
        now.clip_read = buf
        now.clip_read_len = cur.clip_len
        now.clip_read_ok = true
        now.clip_read_done = true
        st_write(host, now)
        return true
    }
    let _ = XCall.delete_property(fn_at(host, F_XDELPROP), cur.display, cur.win, xcu(cur.atom_prop))
    let _ = XCall.convert_selection(fn_at(host, F_XCONVERT), cur.display, xcu(cur.atom_clip), xcu(cur.atom_utf8), xcu(cur.atom_prop), cur.win, xcu(0u64))
    let _ = XCall.flush(fn_at(host, F_XFLUSH), cur.display)
    let i = 0u64
    while i < 1000u64 {
        process_x(host)
        let now = st_read(host)
        if now.clip_read_done { return now.clip_read_ok }
        let _ = LinuxSys.usleep(1000u32)
        i += 1u64
    }
    false
}

fn destroy_backing(host: u64) needs { std.Unsafe, XCall, CairoCall } {
NEWV5

replace_once(<<'OLDV5', <<'NEWV5', 'v5 process_x needs LinuxSys');
fn process_x(host: u64) needs { std.Unsafe, XCall, CairoCall } {
OLDV5
fn process_x(host: u64) needs { std.Unsafe, XCall, CairoCall, LinuxSys } {
NEWV5

replace_once(<<'OLDV5', <<'NEWV5', 'v5 process_x selection events');
        let ty = ev_read<i32>(xev)
        if ty == 22i32 {
OLDV5
        let ty = ev_read<i32>(xev)
        if ty == 30i32 {
            let req = ev_read<XSelectionRequestEvent>(xev)
            serve_selection_request(host, req)
        } else if ty == 31i32 {
            let sev = ev_read<XSelectionEvent>(xev)
            finish_selection_read(host, sev)
        } else if ty == 22i32 {
NEWV5

replace_once(<<'OLDV5', <<'NEWV5', 'v5 setup_host clipboard atoms');
    st.win = win
    st_write(host, st)
    let title_ptr = put_cstr(host, title)
OLDV5
    st.win = win
    st.atom_clip = XCall.intern_atom(fn_at(host, F_XINTERN), display, std.ffi.cstr_static("CLIPBOARD"), 0i32).to_u64()
    st.atom_primary = XCall.intern_atom(fn_at(host, F_XINTERN), display, std.ffi.cstr_static("PRIMARY"), 0i32).to_u64()
    st.atom_utf8 = XCall.intern_atom(fn_at(host, F_XINTERN), display, std.ffi.cstr_static("UTF8_STRING"), 0i32).to_u64()
    st.atom_targets = XCall.intern_atom(fn_at(host, F_XINTERN), display, std.ffi.cstr_static("TARGETS"), 0i32).to_u64()
    st.atom_string = XCall.intern_atom(fn_at(host, F_XINTERN), display, std.ffi.cstr_static("STRING"), 0i32).to_u64()
    st.atom_text = XCall.intern_atom(fn_at(host, F_XINTERN), display, std.ffi.cstr_static("TEXT"), 0i32).to_u64()
    st.atom_prop = XCall.intern_atom(fn_at(host, F_XINTERN), display, std.ffi.cstr_static("RTERM_CLIPBOARD"), 0i32).to_u64()
    st_write(host, st)
    let title_ptr = put_cstr(host, title)
NEWV5

replace_once(<<'OLDV5', <<'NEWV5', 'v5 clipboard bindings');
@c_fn("blood_ui_clipboard_read")
pub fn clipboard_read(host: u64, mut out: [u8]) -> u64 { let _ = (host, out); 0u64 }
@c_fn("blood_ui_clipboard_write")
pub fn clipboard_write(host: u64, text: [u8]) -> u64 { let _ = (host, text); 0u64 }
OLDV5
@c_fn("blood_ui_clipboard_read")
pub fn clipboard_read(host: u64, mut out: [u8]) -> u64 {
    provide { std.Unsafe } {
        provide { LinuxSys, XCall, CairoCall } {
            if host == 0u64 { return 0u64 }
            let st = st_read(host)
            let use_cache = out.len > 0u64 && st.clip_read_fresh && !st.clip_read.is_null() && st.clip_read_len > 0u64
            if !use_cache {
                let ok = clipboard_fetch(host)
                if !ok { return 0u64 }
            }
            let cur = st_read(host)
            let n = cur.clip_read_len
            if out.len == 0u64 {
                if n > 0u64 && !cur.clip_read.is_null() {
                    cur.clip_read_fresh = true
                    st_write(host, cur)
                    return n
                }
                return 0u64
            }
            if n == 0u64 || n > out.len || cur.clip_read.is_null() { return 0u64 }
            let i = 0u64
            while i < n {
                out[i] = cur.clip_read.read_at(i)
                i += 1u64
            }
            cur.clip_read_fresh = false
            st_write(host, cur)
            n
        }
    }
}
@c_fn("blood_ui_clipboard_write")
pub fn clipboard_write(host: u64, text: [u8]) -> u64 {
    provide { std.Unsafe } {
        provide { LinuxSys, XCall, CairoCall } {
            if host == 0u64 { return 0u64 }
            let cur = st_read(host)
            if cur.display.is_null() || cur.win.to_u64() == 0u64 || cur.atom_clip == 0u64 { return 0u64 }
            if !cur.clip_buf.is_null() {
                let _ = LinuxSys.free(cur.clip_buf)
                cur.clip_buf = std.ffi.MutPtr.null<u8>()
            }
            cur.clip_len = 0u64
            cur.clip_read_fresh = false
            if text.len == 0u64 {
                let _ = XCall.set_selection_owner(fn_at(host, F_XSETOWN), cur.display, xcu(cur.atom_clip), xcu(0u64), xcu(0u64))
                let _ = XCall.set_selection_owner(fn_at(host, F_XSETOWN), cur.display, xcu(cur.atom_primary), xcu(0u64), xcu(0u64))
                let _ = XCall.flush(fn_at(host, F_XFLUSH), cur.display)
                st_write(host, cur)
                return 1u64
            }
            if text.len > 67_108_864u64 { return 0u64 }
            let buf = alloc_bytes(text.len)
            if buf.is_null() { return 0u64 }
            let i = 0u64
            while i < text.len {
                buf.write_at(i, text[i])
                i += 1u64
            }
            cur.clip_buf = buf
            cur.clip_len = text.len
            st_write(host, cur)
            let _ = XCall.set_selection_owner(fn_at(host, F_XSETOWN), cur.display, xcu(cur.atom_clip), cur.win, xcu(0u64))
            let _ = XCall.set_selection_owner(fn_at(host, F_XSETOWN), cur.display, xcu(cur.atom_primary), cur.win, xcu(0u64))
            let _ = XCall.flush(fn_at(host, F_XFLUSH), cur.display)
            1u64
        }
    }
}
NEWV5

}

# v6: borderless X11 window with custom header minimize/zoom/move support.
if (index($src, $marker_v6) < 0 && index($src, $marker_v7) < 0) {

replace_once(<<'OLDV6', <<'NEWV6', 'v6 marker');
// rterm linux-host patch v5: printable chords, layers, blur, images, custom mono font and X11 clipboard.
OLDV6
// rterm linux-host patch v6: printable chords, layers, blur, images, custom mono font, X11 clipboard and frameless chrome.
NEWV6

replace_once(<<'OLDV6', <<'NEWV6', 'v6 HostState geometry fields');
    pub atom_prop: u64,
    pub lookup_ks: std.ffi.MutPtr<XWordCell>,
OLDV6
    pub atom_prop: u64,
    pub win_x: i32,
    pub win_y: i32,
    pub win_w: u32,
    pub win_h: u32,
    pub zoomed: bool,
    pub restore_x: i32,
    pub restore_y: i32,
    pub restore_w: u32,
    pub restore_h: u32,
    pub lookup_ks: std.ffi.MutPtr<XWordCell>,
NEWV6

replace_once(<<'OLDV6', <<'NEWV6', 'v6 empty_host geometry fields');
        atom_prop: 0u64,
        lookup_ks: std.ffi.MutPtr.null<XWordCell>(),
OLDV6
        atom_prop: 0u64,
        win_x: 0i32,
        win_y: 0i32,
        win_w: 0u32,
        win_h: 0u32,
        zoomed: false,
        restore_x: 0i32,
        restore_y: 0i32,
        restore_w: 0u32,
        restore_h: 0u32,
        lookup_ks: std.ffi.MutPtr.null<XWordCell>(),
NEWV6

replace_once(<<'OLDV6', <<'NEWV6', 'v6 XCall chrome bindings');
    @indirect fn xfree(fp: u64, p: std.ffi.MutPtr<()>) -> i32;
}
OLDV6
    @indirect fn xfree(fp: u64, p: std.ffi.MutPtr<()>) -> i32;
    @indirect fn move_window(fp: u64, display: std.ffi.MutPtr<()>, win: std.ffi.CULong, x: i32, y: i32) -> i32;
    @indirect fn iconify_window(fp: u64, display: std.ffi.MutPtr<()>, win: std.ffi.CULong, screen: i32) -> i32;
    @indirect fn get_geometry(fp: u64, display: std.ffi.MutPtr<()>, drawable: std.ffi.CULong, root: std.ffi.MutPtr<XWordCell>, x: std.ffi.MutPtr<i32>, y: std.ffi.MutPtr<i32>, width: std.ffi.MutPtr<u32>, height: std.ffi.MutPtr<u32>, border: std.ffi.MutPtr<u32>, depth: std.ffi.MutPtr<u32>) -> i32;
}
NEWV6

replace_once(<<'OLDV6', <<'NEWV6', 'v6 XCall chrome slots');
const F_XFREE: u64 = 96u64
OLDV6
const F_XFREE: u64 = 96u64
const F_XMOVE: u64 = 97u64
const F_XICONIFY: u64 = 98u64
const F_XGEOM: u64 = 99u64
NEWV6

replace_once(<<'OLDV6', <<'NEWV6', 'v6 load X11 chrome symbols');
        && load_fn(host, lib, F_XFREE, std.ffi.cstr_static("XFree"))
}
OLDV6
        && load_fn(host, lib, F_XFREE, std.ffi.cstr_static("XFree"))
        && load_fn(host, lib, F_XMOVE, std.ffi.cstr_static("XMoveWindow"))
        && load_fn(host, lib, F_XICONIFY, std.ffi.cstr_static("XIconifyWindow"))
        && load_fn(host, lib, F_XGEOM, std.ffi.cstr_static("XGetGeometry"))
}
NEWV6

replace_once(<<'OLDV6', <<'NEWV6', 'v6 setup_host borderless and geometry');
    st.atom_prop = XCall.intern_atom(fn_at(host, F_XINTERN), display, std.ffi.cstr_static("RTERM_CLIPBOARD"), 0i32).to_u64()
    st_write(host, st)
OLDV6
    st.atom_prop = XCall.intern_atom(fn_at(host, F_XINTERN), display, std.ffi.cstr_static("RTERM_CLIPBOARD"), 0i32).to_u64()
    st.win_x = 0i32
    st.win_y = 0i32
    st.win_w = w.to_u32()
    st.win_h = h.to_u32()
    st.zoomed = false
    st.restore_x = 0i32
    st.restore_y = 0i32
    st.restore_w = w.to_u32()
    st.restore_h = h.to_u32()
    let motif = XCall.intern_atom(fn_at(host, F_XINTERN), display, std.ffi.cstr_static("_MOTIF_WM_HINTS"), 0i32).to_u64()
    if motif != 0u64 && !st.scratch.is_null() {
        let words: std.ffi.MutPtr<u64> = mut_at<u64>(st.scratch.raw())
        words.write_at(0u64, 2u64)
        words.write_at(1u64, 0u64)
        words.write_at(2u64, 0u64)
        words.write_at(3u64, 0u64)
        words.write_at(4u64, 0u64)
        let _ = XCall.change_property(fn_at(host, F_XCHANGEPROP), display, win, xcu(motif), xcu(motif), 32i32, 0i32, std.ffi.Ptr.from_raw<u8>(st.scratch.raw()), 5i32)
    }
    st_write(host, st)
NEWV6

replace_once(<<'OLDV6', <<'NEWV6', 'v6 process_x configure geometry');
        } else if ty == 22i32 {
            let cfg = ev_read<XConfigureEvent>(xev)
            let nw = cfg.width
            let nh = cfg.height
            let cur = st_read(host)
            if nw > 1 && nh > 1 && (nw.to_u32() != cur.width || nh.to_u32() != cur.height) {
                destroy_backing(host)
                let _ = create_backing(host, nw.to_u64(), nh.to_u64())
                push_ev(host, 2u32, 0u32, nw * 16, nh * 16)
            }
        } else if ty == 12i32 {
OLDV6
        } else if ty == 22i32 {
            let cfg = ev_read<XConfigureEvent>(xev)
            let nw = cfg.width
            let nh = cfg.height
            let cur = st_read(host)
            if nw > 1 && nh > 1 && (nw.to_u32() != cur.width || nh.to_u32() != cur.height) {
                destroy_backing(host)
                let _ = create_backing(host, nw.to_u64(), nh.to_u64())
                push_ev(host, 2u32, 0u32, nw * 16, nh * 16)
            }
            let geo = st_read(host)
            geo.win_x = cfg.x
            geo.win_y = cfg.y
            if nw > 0 { geo.win_w = nw.to_u32() }
            if nh > 0 { geo.win_h = nh.to_u32() }
            st_write(host, geo)
        } else if ty == 12i32 {
NEWV6

replace_once(<<'OLDV6', <<'NEWV6', 'v6 window chrome bindings');
@c_fn("blood_ui_toggle_fullscreen")
pub fn toggle_fullscreen(host: u64) -> u64 { let _ = host; 0u64 }
OLDV6
@c_fn("blood_ui_toggle_fullscreen")
pub fn toggle_fullscreen(host: u64) -> u64 { let _ = host; 0u64 }
@c_fn("blood_ui_window_minimize")
pub fn window_minimize(host: u64) -> u64 {
    provide { std.Unsafe } {
    provide { XCall } {
        if host == 0u64 { return 0u64 }
        let st = st_read(host)
        if st.display.is_null() || st.win.to_u64() == 0u64 { return 0u64 }
        let _ = XCall.iconify_window(fn_at(host, F_XICONIFY), st.display, st.win, st.screen)
        let _ = XCall.flush(fn_at(host, F_XFLUSH), st.display)
        1u64
    }
    }
}
@c_fn("blood_ui_window_zoom")
pub fn window_zoom(host: u64) -> u64 {
    provide { std.Unsafe } {
    provide { XCall } {
        if host == 0u64 { return 0u64 }
        let st = st_read(host)
        if st.display.is_null() || st.win.to_u64() == 0u64 || st.scratch.is_null() { return 0u64 }
        if st.zoomed {
            let _ = XCall.move_window(fn_at(host, F_XMOVE), st.display, st.win, st.restore_x, st.restore_y)
            let _ = XCall.resize_window(fn_at(host, F_XRESIZE), st.display, st.win, st.restore_w, st.restore_h)
            let cur = st_read(host)
            cur.zoomed = false
            st_write(host, cur)
            let _ = XCall.flush(fn_at(host, F_XFLUSH), cur.display)
            return 1u64
        }
        let root = XCall.default_root_window(fn_at(host, F_XROOT), st.display)
        let aux = st.scratch.raw()
        let rootp = mut_at<XWordCell>(aux + 0u64)
        let xp = mut_at<i32>(aux + 8u64)
        let yp = mut_at<i32>(aux + 12u64)
        let wp = mut_at<u32>(aux + 16u64)
        let hp = mut_at<u32>(aux + 20u64)
        let bp = mut_at<u32>(aux + 24u64)
        let dp = mut_at<u32>(aux + 28u64)
        rootp.write(xword_cell(0u64))
        xp.write(0i32)
        yp.write(0i32)
        wp.write(0u32)
        hp.write(0u32)
        bp.write(0u32)
        dp.write(0u32)
        let rc = XCall.get_geometry(fn_at(host, F_XGEOM), st.display, root, rootp, xp, yp, wp, hp, bp, dp)
        let sw = wp.read()
        let sh = hp.read()
        if rc == 0i32 || sw == 0u32 || sh == 0u32 { return 0u64 }
        let cur = st_read(host)
        cur.restore_x = cur.win_x
        cur.restore_y = cur.win_y
        cur.restore_w = cur.win_w
        cur.restore_h = cur.win_h
        cur.zoomed = true
        st_write(host, cur)
        let _ = XCall.move_window(fn_at(host, F_XMOVE), cur.display, cur.win, 0i32, 0i32)
        let _ = XCall.resize_window(fn_at(host, F_XRESIZE), cur.display, cur.win, sw, sh)
        let _ = XCall.flush(fn_at(host, F_XFLUSH), cur.display)
        1u64
    }
    }
}
@c_fn("blood_ui_window_move_by")
pub fn window_move_by(host: u64, dx: f32, dy: f32) -> u64 {
    provide { std.Unsafe } {
    provide { XCall } {
        if host == 0u64 || !std.f32.is_finite(dx) || !std.f32.is_finite(dy) { return 0u64 }
        let st = st_read(host)
        if st.display.is_null() || st.win.to_u64() == 0u64 { return 0u64 }
        let nx = st.win_x + dx.to_i32()
        let ny = st.win_y + dy.to_i32()
        let _ = XCall.move_window(fn_at(host, F_XMOVE), st.display, st.win, nx, ny)
        let _ = XCall.flush(fn_at(host, F_XFLUSH), st.display)
        let cur = st_read(host)
        cur.win_x = nx
        cur.win_y = ny
        st_write(host, cur)
        1u64
    }
    }
}
NEWV6

}

# v7: root-coordinate window dragging using XQueryPointer (no local coordinate feedback shake).
if (index($src, $marker_v7) < 0) {

replace_once(<<'OLDV7', <<'NEWV7', 'v7 marker');
// rterm linux-host patch v6: printable chords, layers, blur, images, custom mono font, X11 clipboard and frameless chrome.
OLDV7
// rterm linux-host patch v7: printable chords, layers, blur, images, custom mono font, X11 clipboard, frameless chrome and stable window dragging.
NEWV7

replace_once(<<'OLDV7', <<'NEWV7', 'v7 HostState drag fields');
    pub restore_h: u32,
    pub lookup_ks: std.ffi.MutPtr<XWordCell>,
OLDV7
    pub restore_h: u32,
    pub drag_active: bool,
    pub drag_grab_x: i32,
    pub drag_grab_y: i32,
    pub mouse_root_x: i32,
    pub mouse_root_y: i32,
    pub lookup_ks: std.ffi.MutPtr<XWordCell>,
NEWV7

replace_once(<<'OLDV7', <<'NEWV7', 'v7 empty_host drag fields');
        restore_h: 0u32,
        lookup_ks: std.ffi.MutPtr.null<XWordCell>(),
OLDV7
        restore_h: 0u32,
        drag_active: false,
        drag_grab_x: 0i32,
        drag_grab_y: 0i32,
        mouse_root_x: 0i32,
        mouse_root_y: 0i32,
        lookup_ks: std.ffi.MutPtr.null<XWordCell>(),
NEWV7

replace_once(<<'OLDV7', <<'NEWV7', 'v7 button motion events');
    let mask = 0x0022804Fu64
OLDV7
    let mask = 0x0022A04Fu64
NEWV7

replace_once(<<'OLDV7', <<'NEWV7', 'v7 process_x button root coords');
        } else if ty == 4i32 || ty == 5i32 {
            let ev = ev_read<XButtonEvent>(xev)
            let x = ev.x
OLDV7
        } else if ty == 4i32 || ty == 5i32 {
            let ev = ev_read<XButtonEvent>(xev)
            set_mouse_root(host, ev.x_root, ev.y_root)
            let x = ev.x
NEWV7

replace_once(<<'OLDV7', <<'NEWV7', 'v7 process_x motion root coords');
        } else if ty == 6i32 {
            let ev = ev_read<XMotionEvent>(xev)
            let x = ev.x
OLDV7
        } else if ty == 6i32 {
            let ev = ev_read<XMotionEvent>(xev)
            set_mouse_root(host, ev.x_root, ev.y_root)
            let x = ev.x
NEWV7

replace_once(<<'OLDV7', <<'NEWV7', 'v7 drag bindings');
@c_fn("blood_ui_post_event")
OLDV7
fn set_mouse_root(host: u64, rx: i32, ry: i32) needs { std.Unsafe } {
    let cur = st_read(host)
    cur.mouse_root_x = rx
    cur.mouse_root_y = ry
    st_write(host, cur)
}

@c_fn("blood_ui_window_drag_begin")
pub fn window_drag_begin(host: u64) -> u64 {
    provide { std.Unsafe } {
        if host == 0u64 { return 0u64 }
        let st = st_read(host)
        if st.display.is_null() || st.win.to_u64() == 0u64 { return 0u64 }
        st.drag_active = true
        st.drag_grab_x = st.win_x - st.mouse_root_x
        st.drag_grab_y = st.win_y - st.mouse_root_y
        st_write(host, st)
        1u64
    }
}

@c_fn("blood_ui_window_drag_step")
pub fn window_drag_step(host: u64) -> u64 {
    provide { std.Unsafe } {
    provide { XCall } {
        if host == 0u64 { return 0u64 }
        let st = st_read(host)
        if st.display.is_null() || st.win.to_u64() == 0u64 || !st.drag_active { return 0u64 }
        let nx = st.mouse_root_x + st.drag_grab_x
        let ny = st.mouse_root_y + st.drag_grab_y
        if nx != st.win_x || ny != st.win_y {
            let _ = XCall.move_window(fn_at(host, F_XMOVE), st.display, st.win, nx, ny)
            let _ = XCall.flush(fn_at(host, F_XFLUSH), st.display)
            let cur = st_read(host)
            cur.win_x = nx
            cur.win_y = ny
            st_write(host, cur)
        }
        1u64
    }
    }
}

@c_fn("blood_ui_window_drag_end")
pub fn window_drag_end(host: u64) -> u64 {
    provide { std.Unsafe } {
        if host == 0u64 { return 0u64 }
        let st = st_read(host)
        st.drag_active = false
        st_write(host, st)
        1u64
    }
}

@c_fn("blood_ui_post_event")
NEWV7

}

open my $out, '>:raw', $path or die "cannot write $path: $!\n";
print {$out} $src;
close $out;
