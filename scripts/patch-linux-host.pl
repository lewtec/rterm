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
if (index($src, $marker_v4) >= 0) {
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

if (index($src, $marker_v1) < 0) {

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
if (index($src, $marker_v2) < 0) {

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

open my $out, '>:raw', $path or die "cannot write $path: $!\n";
print {$out} $src;
close $out;
