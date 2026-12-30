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

my $marker = "// rterm linux-host patch v1";
if (index($src, $marker) >= 0) {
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

open my $out, '>:raw', $path or die "cannot write $path: $!\n";
print {$out} $src;
close $out;
