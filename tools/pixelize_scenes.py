#!/usr/bin/env python3
"""Pixelize Sea Garden raw 16:9 base plates into moody 480x270 indexed PNGs with vivid accents.

Also produces:
  - title_street.png (deep twilight dusk street with warm glowing BOMIDO window & puddle reflection)
  - lakas_este.png (cobalt rain window vs rich amber lamp-lit evening apartment)
  - utca_plaza_fg.png (RGBA storefront frame/glass mullions mask)
  - utca_flida_echo.png (RGBA 1988 FLIDA reflection strip for morning focus echo)
  - kantin_asztal.png (RGBA moody steel table, terracotta tray, emerald cucumber salad & aquamarine glass)
  - lift.png (programmatically pixel-drawn cramped slate-navy elevator with warm amber lunchbox)

Usage: python3 tools/pixelize_scenes.py <raw_dir>
"""
from __future__ import annotations

import glob
import math
import os
import sys
from PIL import Image, ImageDraw, ImageFilter

W, H = 480, 270
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "art", "scenes")

BAYER4 = [
    [0, 8, 2, 10],
    [12, 4, 14, 6],
    [3, 11, 1, 9],
    [15, 7, 13, 5],
]

# Crisp 5x7 pixel font subset for world signage (BOMIDO, FLIDA)
SIGN_FONT = {
    "B": ["11110", "10001", "10001", "11110", "10001", "10001", "11110"],
    "O": ["01110", "10001", "10001", "10001", "10001", "10001", "01110"],
    "M": ["10001", "11011", "10101", "10101", "10001", "10001", "10001"],
    "I": ["111", "010", "010", "010", "010", "010", "111"],
    "D": ["11110", "10001", "10001", "10001", "10001", "10001", "11110"],
    "F": ["11111", "10000", "10000", "11110", "10000", "10000", "10000"],
    "L": ["10000", "10000", "10000", "10000", "10000", "10000", "11111"],
    "A": ["01110", "10001", "10001", "11111", "10001", "10001", "10001"],
    " ": ["00", "00", "00", "00", "00", "00", "00"],
}


def find_raw(raw_dir: str, prefix: str) -> str:
    hits = sorted(glob.glob(os.path.join(raw_dir, f"{prefix}_*.jpg")))
    if not hits:
        hits = sorted(glob.glob(os.path.join(raw_dir, f"{prefix}.png")))
    if not hits:
        raise FileNotFoundError(f"Missing raw plate for {prefix} in {raw_dir}")
    return hits[-1]


def fit_480x270(im: Image.Image) -> Image.Image:
    im = im.convert("RGB")
    tw, th = im.size
    target_ratio = W / H
    cur_ratio = tw / th
    if cur_ratio > target_ratio:
        nw = int(round(th * target_ratio))
        off = (tw - nw) // 2
        im = im.crop((off, 0, off + nw, th))
    elif cur_ratio < target_ratio:
        nh = int(round(tw / target_ratio))
        off = (th - nh) // 2
        im = im.crop((0, off, tw, off + nh))
    im = im.filter(ImageFilter.UnsharpMask(radius=1.0, percent=70, threshold=3))
    return im.resize((W, H), Image.Resampling.LANCZOS)


def ordered_dither_pre(im: Image.Image, strength: float = 5.0) -> Image.Image:
    """Apply subtle 4x4 Bayer bias only on low-gradient areas before palette mapping."""
    px = im.load()
    out = im.copy()
    opx = out.load()
    for y in range(H):
        by = BAYER4[y & 3]
        for x in range(W):
            r, g, b = px[x, y]
            diff = 0
            if x > 0:
                lr, lg, lb = px[x - 1, y]
                diff = max(diff, abs(r - lr) + abs(g - lg) + abs(b - lb))
            if y > 0:
                ur, ug, ub = px[x, y - 1]
                diff = max(diff, abs(r - ur) + abs(g - ug) + abs(b - ub))
            if diff < 26:
                bias = ((by[x & 3] + 0.5) / 16.0 - 0.5) * strength
                opx[x, y] = (
                    max(0, min(255, int(round(r + bias)))),
                    max(0, min(255, int(round(g + bias)))),
                    max(0, min(255, int(round(b + bias)))),
                )
    return out


def quantize_clean(im: Image.Image, colors: int = 38, dither_strength: float = 5.0) -> Image.Image:
    pre = ordered_dither_pre(im, dither_strength) if dither_strength > 0 else im
    pal = im.quantize(colors=colors, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    return pre.quantize(palette=pal, dither=Image.Dither.NONE)


def clamp8(v: float) -> int:
    return max(0, min(255, int(round(v))))


def grade_scene(
    im: Image.Image,
    contrast: float = 1.0,
    sat: float = 1.0,
    shadow_tint: tuple[float, float, float] = (0, 0, 0),
    mid_mul: tuple[float, float, float] = (1.0, 1.0, 1.0),
    hi_tint: tuple[float, float, float] = (0, 0, 0),
    vignette: float = 0.0,
) -> Image.Image:
    """Smooth S-curve contrast + split-toned cool shadows / warm highlights + optional vignette."""
    rgb = im.convert("RGB").copy()
    px = rgb.load()
    w, h = rgb.size
    cx, cy = w * 0.5, h * 0.48
    for y in range(h):
        ny = (y - cy) / (h * 0.58)
        for x in range(w):
            r, g, b = px[x, y]
            # Smooth S-curve contrast around midpoint 0.48
            nr = r / 255.0
            ng = g / 255.0
            nb = b / 255.0
            if contrast != 1.0:
                nr = 0.48 + (nr - 0.48) * contrast
                ng = 0.48 + (ng - 0.48) * contrast
                nb = 0.48 + (nb - 0.48) * contrast
            # Clamp softly before luminance blend
            nr = max(0.0, min(1.0, nr))
            ng = max(0.0, min(1.0, ng))
            nb = max(0.0, min(1.0, nb))
            lum = 0.299 * nr + 0.587 * ng + 0.114 * nb
            if sat != 1.0:
                nr = lum + (nr - lum) * sat
                ng = lum + (ng - lum) * sat
                nb = lum + (nb - lum) * sat
            sh_w = (1.0 - lum) ** 1.7
            hi_w = lum ** 1.6
            r_out = (nr * 255.0) * mid_mul[0] + shadow_tint[0] * sh_w + hi_tint[0] * hi_w
            g_out = (ng * 255.0) * mid_mul[1] + shadow_tint[1] * sh_w + hi_tint[1] * hi_w
            b_out = (nb * 255.0) * mid_mul[2] + shadow_tint[2] * sh_w + hi_tint[2] * hi_w
            if vignette > 0.0:
                nx = (x - cx) / (w * 0.62)
                dist = math.sqrt(nx * nx + ny * ny)
                v = 1.0 - vignette * max(0.0, min(1.0, dist - 0.35)) ** 1.5
                r_out *= v
                g_out *= v
                b_out *= v
            px[x, y] = (clamp8(r_out), clamp8(g_out), clamp8(b_out))
    return rgb


def apply_radial_light(
    im: Image.Image,
    cx: int,
    cy: int,
    rx: float,
    ry: float,
    rgb_add: tuple[float, float, float],
    power: float = 1.7,
    box: tuple[int, int, int, int] | None = None,
) -> Image.Image:
    """Apply smooth warm/cool localized lamp cone falloff."""
    rgb = im.convert("RGB").copy()
    px = rgb.load()
    x0, y0, x1, y1 = box if box else (0, 0, W, H)
    for y in range(max(0, y0), min(H, y1)):
        dy = (y - cy) / ry
        for x in range(max(0, x0), min(W, x1)):
            dx = (x - cx) / rx
            dist = math.sqrt(dx * dx + dy * dy)
            if dist >= 1.0:
                continue
            glow = (1.0 - dist) ** power
            r, g, b = px[x, y]
            px[x, y] = (
                clamp8(r + rgb_add[0] * glow),
                clamp8(g + rgb_add[1] * glow),
                clamp8(b + rgb_add[2] * glow),
            )
    return rgb


def draw_sign_text(draw: ImageDraw.ImageDraw, text: str, cx: int, cy: int, color, shadow=None, spacing: int = 2, scale: int = 1):
    glyphs = [SIGN_FONT[ch] for ch in text]
    total_w = sum(len(g[0]) * scale for g in glyphs) + spacing * scale * (len(glyphs) - 1)
    x = cx - total_w // 2
    y = cy - (7 * scale) // 2
    for g in glyphs:
        gw = len(g[0])
        for ry, row in enumerate(g):
            for rx, bit in enumerate(row):
                if bit == "1":
                    if shadow is not None:
                        draw.rectangle(
                            [x + rx * scale + 1, y + ry * scale + 1, x + (rx + 1) * scale, y + (ry + 1) * scale],
                            fill=shadow,
                        )
                    draw.rectangle(
                        [x + rx * scale, y + ry * scale, x + (rx + 1) * scale - 1, y + (ry + 1) * scale - 1],
                        fill=color,
                    )
        x += (gw + spacing) * scale


def warm_lamp_variant(im: Image.Image) -> Image.Image:
    """Create evening cobalt-rain + rich honey-amber lamp-lit Pest apartment."""
    rgb = grade_scene(
        im,
        contrast=1.18,
        sat=1.08,
        shadow_tint=(-14, -10, 8),
        mid_mul=(0.68, 0.65, 0.72),
        hi_tint=(10, 4, -6),
        vignette=0.22,
    )
    px = rgb.load()
    lx, ly = 320, 156
    raw_px = im.convert("RGB").load()
    for y in range(H):
        for x in range(W):
            r, g, b = px[x, y]
            in_win = 151 <= x <= 219 and 60 <= y <= 172
            if in_win:
                px[x, y] = (
                    clamp8(r * 0.30 + 4),
                    clamp8(g * 0.40 + 12),
                    clamp8(b * 0.68 + 26),
                )
            else:
                dx = (x - lx) / 148.0
                dy = (y - ly) / 114.0
                dist = math.sqrt(dx * dx + dy * dy)
                glow = max(0.0, 1.0 - dist) ** 1.65
                px[x, y] = (
                    clamp8(r * (0.72 + glow * 0.46) + glow * 38),
                    clamp8(g * (0.68 + glow * 0.38) + glow * 19),
                    clamp8(b * (0.76 + glow * 0.12) - glow * 4),
                )
    # Restore crisp warm-lit lampshade silhouette directly from source plate
    for y in range(145, 165):
        for x in range(310, 333):
            sr, sg, sb = raw_px[x, y]
            sl = (sr + sg + sb) / 3.0
            if sl > 168:
                px[x, y] = (clamp8(min(252, sr * 1.06 + 38)), clamp8(min(234, sg * 0.98 + 24)), clamp8(min(182, sb * 0.78)))
            elif sl < 90 and y < 163:
                px[x, y] = (clamp8(sr * 0.85), clamp8(sg * 0.74), clamp8(sb * 0.58))
    return rgb


def make_utca_fg(utca_rgb: Image.Image) -> Image.Image:
    """Storefront mullions/outer walls mask so Bluem walks INSIDE behind the glass."""
    fg = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = utca_rgb.load()
    fpx = fg.load()
    for y in range(118, 228):
        for x in range(158, 322):
            inside_opening = 171 <= x <= 308 and 144 <= y <= 221
            if not inside_opening:
                r, g, b = px[x, y]
                fpx[x, y] = (r, g, b, 255)
    draw = ImageDraw.Draw(fg)
    for mx in (221, 258):
        for y in range(143, 223):
            draw.line([(mx, y), (mx + 1, y)], fill=(22, 26, 36, 244))
    # Subtle glass specular reflection tint across window panes (skip doorway x 223..256)
    for y in range(145, 220):
        for x in range(172, 308):
            if 223 <= x <= 256:
                continue
            if (x + y) % 19 in (0, 1) and ((x & 1) == (y & 1)):
                fpx[x, y] = (176, 198, 212, 34)
    return fg


def make_flida_echo(flida_rgb: Image.Image) -> Image.Image:
    """Subtle ghostly 1988 FLIDA reflection strip sized to BOMIDO's glass panes."""
    crop = flida_rgb.crop((130, 80, 475, 240)).resize((138, 78), Image.Resampling.LANCZOS)
    echo = Image.new("RGBA", (138, 78), (0, 0, 0, 0))
    cpx = crop.load()
    epx = echo.load()
    for y in range(78):
        for x in range(138):
            r, g, b = cpx[x, y]
            tr = int(r * 0.72 + 24)
            tg = int(g * 0.84 + 40)
            tb = int(b * 0.90 + 48)
            a = 185 if y < 62 else int(185 * (78 - y) / 16)
            epx[x, y] = (min(255, tr), min(255, tg), min(255, tb), a)
    return echo


def make_kantin_asztal() -> Image.Image:
    """Crisp 480x270 RGBA moody steel canteen table + terracotta tray + vivid emerald cucumber salad + aquamarine glass."""
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Deep floor shadow under table
    d.rectangle([144, 260, 336, 269], fill=(10, 16, 22, 155))
    # Legs (deep slate steel)
    for lx in (150, 322):
        d.rectangle([lx, 232, lx + 7, 269], fill=(20, 26, 32, 255))
        d.rectangle([lx + 1, 232, lx + 2, 268], fill=(40, 50, 58, 255))
    # Table surface (moody cool slate steel)
    poly = [(146, 204), (334, 204), (348, 231), (132, 231)]
    d.polygon(poly, fill=(52, 62, 66, 255))
    # Backlit cool window sheen strip across table (water caustics anchor)
    light_poly = [(186, 204), (254, 204), (266, 231), (174, 231)]
    d.polygon(light_poly, fill=(84, 102, 108, 255))
    d.line([(146, 204), (334, 204)], fill=(108, 126, 130, 255))
    d.rectangle([132, 231, 348, 239], fill=(30, 36, 42, 255))
    d.line([(132, 231), (348, 231)], fill=(68, 82, 86, 255))
    d.line([(132, 239), (348, 239)], fill=(18, 22, 28, 255))

    # Rich warm terracotta tray
    tpoly = [(194, 211), (262, 211), (268, 226), (188, 226)]
    d.polygon(tpoly, fill=(138, 72, 54, 255))
    d.line([(194, 211), (262, 211)], fill=(176, 98, 74, 255))
    d.rectangle([188, 226, 268, 228], fill=(84, 42, 32, 255))

    # Cream bowl holding THE vivid green centerpiece accent: cucumber salad!
    bx, by = 224, 214
    d.ellipse([bx - 13, by - 4, bx + 13, by + 9], fill=(220, 208, 162, 255), outline=(52, 46, 38, 255))
    d.ellipse([bx - 10, by - 4, bx + 10, by + 4], fill=(78, 186, 76, 255))
    d.ellipse([bx - 8, by - 3, bx - 1, by + 2], fill=(138, 224, 96, 255))
    d.ellipse([bx + 0, by - 3, bx + 7, by + 2], fill=(116, 206, 86, 255))
    d.rectangle([bx - 4, by - 1, bx - 1, by + 1], fill=(240, 118, 126, 255))  # crisp coral radish
    d.rectangle([bx + 4, by - 2, bx + 5, by - 1], fill=(42, 112, 48, 255))     # dill speck
    d.rectangle([bx - 6, by + 0, bx - 5, by + 1], fill=(238, 248, 222, 255))  # wet sheen

    # Bright aquamarine water glass
    gx, gy = 276, 206
    d.rectangle([gx, gy, gx + 8, gy + 14], fill=(142, 214, 212, 215), outline=(42, 74, 82, 255))
    d.rectangle([gx + 1, gy + 5, gx + 7, gy + 13], fill=(108, 206, 204, 238))
    d.line([(gx + 1, gy + 5), (gx + 7, gy + 5)], fill=(220, 250, 246, 255))
    d.line([(gx + 2, gy + 2), (gx + 2, gy + 11)], fill=(236, 252, 250, 230))

    # Small metal fork beside bowl
    d.line([(245, 222), (259, 217)], fill=(186, 198, 202, 255))
    d.rectangle([244, 221, 246, 223], fill=(148, 160, 164, 255))

    return im


def make_lift() -> Image.Image:
    """Programmatically pixel-drawn cramped slate-navy corporate elevator (480x270)."""
    im = Image.new("RGB", (W, H), (11, 16, 24))
    d = ImageDraw.Draw(im)

    box_l, box_r, box_t, box_b = 88, 392, 12, 258
    d.rectangle([box_l, box_t, box_r, box_b], fill=(40, 50, 62))

    # Ceiling panel with cold pale-mint fluorescent strip
    d.polygon([(box_l, box_t), (box_r, box_t), (box_r - 24, 38), (box_l + 24, 38)], fill=(50, 62, 72))
    d.rectangle([176, 20, 304, 28], fill=(168, 208, 196))
    d.rectangle([184, 22, 296, 26], fill=(222, 244, 234))

    back_l, back_r, back_t, back_b = box_l + 24, box_r - 24, 38, 218
    pw = (back_r - back_l) // 4
    for i in range(4):
        px0 = back_l + i * pw
        px1 = px0 + pw - 2
        d.rectangle([px0, back_t, px1, back_b], fill=(64, 78, 88) if i in (1, 2) else (48, 60, 72))
        d.line([(px0, back_t), (px0, back_b)], fill=(84, 98, 108))
    d.rectangle([190, 44, 290, 218], fill=(74, 88, 98), outline=(30, 38, 46))
    d.line([(240, 44), (240, 218)], fill=(24, 30, 38), width=2)
    # Vivid warm-amber floor indicator box above doors
    d.rectangle([226, 33, 254, 41], fill=(18, 22, 28))
    d.rectangle([235, 35, 239, 39], fill=(242, 182, 76))
    d.rectangle([243, 35, 245, 39], fill=(242, 182, 76))

    d.rectangle([back_l + 4, 152, back_r - 4, 156], fill=(70, 84, 94))
    d.line([(back_l + 4, 152), (back_r - 4, 152)], fill=(96, 112, 120))

    d.polygon([(box_l, box_t), (back_l, back_t), (back_l, back_b), (box_l, box_b)], fill=(28, 36, 48))
    d.polygon([(box_r, box_t), (back_r, back_t), (back_r, back_b), (box_r, box_b)], fill=(28, 36, 48))

    d.rectangle([372, 116, 386, 182], fill=(20, 26, 34))
    for i in range(6):
        by = 123 + i * 9
        c = (242, 182, 76) if i == 2 else (78, 90, 100)
        d.rectangle([377, by, 381, by + 4], fill=c)

    d.polygon([(back_l, back_b), (back_r, back_b), (box_r, box_b), (box_l, box_b)], fill=(22, 28, 36))
    for y in range(back_b + 5, box_b, 9):
        for x in range(box_l + 24, box_r - 24, 14):
            if (x + y) % 28 == 0:
                d.line([(x, y), (x + 6, y)], fill=(38, 46, 56))

    px = im.load()
    for y in range(38, 218):
        t = (y - 38) / 180.0
        for x in range(back_l, back_r):
            r, g, b = px[x, y]
            bias = (BAYER4[y & 3][x & 3] / 16.0 - 0.5) * 6.5
            sh = 1.14 - t * 0.40
            px[x, y] = (
                clamp8(r * sh + bias),
                clamp8(g * sh + bias),
                clamp8(b * sh + bias),
            )

    def draw_sil(cx: int, feet_y: int, bw: int, h: int, color, rim, lunchbox: bool = False):
        hw = max(9, bw // 3 + 1)
        hh = hw + 2
        head_top = feet_y - h
        d.ellipse([cx - hw // 2, head_top, cx + hw // 2, head_top + hh], fill=color)
        d.rectangle([cx - 3, head_top + hh - 2, cx + 3, head_top + hh + 3], fill=color)
        bt = head_top + hh + 2
        d.rounded_rectangle([cx - bw // 2, bt, cx + bw // 2, feet_y - 28], radius=5, fill=color)
        d.line([(cx - bw // 2 + 4, bt), (cx + bw // 2 - 4, bt)], fill=rim)
        d.rectangle([cx - bw // 2 + 2, bt + 10, cx - bw // 2 + 6, feet_y - 24], fill=color)
        d.rectangle([cx - bw // 3, feet_y - 30, cx - 2, feet_y], fill=color)
        d.rectangle([cx + 2, feet_y - 30, cx + bw // 3, feet_y], fill=color)
        d.rectangle([cx - bw // 3 - 1, feet_y - 3, cx - 2, feet_y], fill=(12, 16, 22))
        d.rectangle([cx + 2, feet_y - 3, cx + bw // 3 + 1, feet_y], fill=(12, 16, 22))
        if lunchbox:
            lx, ly = cx - bw // 2 - 2, feet_y - 44
            d.rectangle([lx - 8, ly - 5, lx + 8, ly + 5], fill=(224, 174, 72), outline=(38, 28, 16))
            d.rectangle([lx - 7, ly - 2, lx + 7, ly + 1], fill=(248, 210, 108))
            d.rectangle([lx - 7, ly + 3, lx + 7, ly + 5], fill=(160, 114, 44))
            d.line([(lx - 7, ly - 4), (lx + 7, ly - 4)], fill=(254, 236, 178))

    draw_sil(162, 234, 20, 66, (20, 26, 38), (54, 66, 78))
    draw_sil(202, 230, 18, 61, (26, 34, 46), (62, 74, 86))
    draw_sil(282, 231, 19, 63, (24, 32, 44), (58, 70, 82))
    draw_sil(322, 235, 21, 68, (18, 24, 36), (50, 62, 74), lunchbox=True)

    d.rectangle([box_l - 4, box_t - 4, box_r + 4, box_b + 4], outline=(16, 20, 28), width=4)
    return im.quantize(colors=36, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)


def apply_utca_mood(raw: Image.Image, dusk_title: bool = False) -> Image.Image:
    """Twilight slate-indigo street with vivid amber BOMIDO glow & wet street reflections."""
    if dusk_title:
        graded = grade_scene(
            raw, contrast=1.18, sat=1.08,
            shadow_tint=(-18, -8, 18), mid_mul=(0.64, 0.72, 0.90), hi_tint=(-4, 2, 14), vignette=0.22,
        )
    else:
        graded = grade_scene(
            raw, contrast=1.16, sat=1.08,
            shadow_tint=(-14, -6, 12), mid_mul=(0.86, 0.90, 1.00), hi_tint=(4, 4, 8), vignette=0.14,
        )
    px = graded.load()
    upx = raw.load()
    # Keep BOMIDO interior glowing vivid warm amber-gold
    for y in range(142, 224):
        for x in range(170, 310):
            r, g, b = upx[x, y]
            px[x, y] = (
                clamp8(r * 1.12 + 16),
                clamp8(g * 1.02 + 6),
                clamp8(b * 0.80),
            )
    # Broken warm amber reflection across wet street pavement below storefront
    for y in range(228, 266):
        band_fade = (1.0 - (y - 228) / 40.0) ** 1.15
        for x in range(174, 306):
            r, g, b = px[x, y]
            edge = 1.0 - abs(x - 240) / 70.0
            ripple = 0.55 + 0.45 * math.sin(y * 0.9 + x * 0.12)
            k = max(0.0, edge) * band_fade * ripple
            px[x, y] = (
                clamp8(r + 128 * k),
                clamp8(g + 88 * k),
                clamp8(b + 24 * k),
            )
    # Subtle vivid teal-emerald reflection glint inside left wet gutter puddle
    for y in range(248, 265):
        for x in range(56, 114):
            dx = (x - 85) / 29.0
            dy = (y - 256) / 8.5
            d = dx * dx + dy * dy
            if d < 1.0 and ((x + y * 2) % 3 != 0):
                k = (1.0 - d) * 0.52
                r, g, b = px[x, y]
                px[x, y] = (clamp8(r * (1 - k) + 22 * k), clamp8(g * (1 - k) + 158 * k), clamp8(b * (1 - k) + 146 * k))
    draw_u = ImageDraw.Draw(graded)
    draw_sign_text(draw_u, "BOMIDO", 240, 130, (244, 224, 174), shadow=(18, 20, 28), spacing=2, scale=1)
    return graded


def main():
    if len(sys.argv) < 2:
        raise SystemExit("Usage: python3 tools/pixelize_scenes.py <raw_dir>")
    raw_dir = sys.argv[1]
    os.makedirs(OUT, exist_ok=True)

    # 1. Apartment (morning moody slate-plum + amber lamp glow; evening cobalt + honey pool)
    lakas_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_lakas")))
    lakas_g = grade_scene(
        lakas_raw, contrast=1.14, sat=1.08,
        shadow_tint=(-10, -8, 6), mid_mul=(0.94, 0.92, 0.98), hi_tint=(8, 4, -2), vignette=0.14,
    )
    lpx = lakas_g.load()
    for y in range(56, 177):
        for x in range(147, 224):
            r, g, b = lpx[x, y]
            lpx[x, y] = (clamp8(r * 0.80 - 4), clamp8(g * 0.90 + 2), clamp8(b * 1.10 + 18))
    lakas_g = apply_radial_light(lakas_g, 320, 156, 110, 92, (46, 26, -6), power=1.65)
    def draw_lakas_props(img_rgb: Image.Image) -> Image.Image:
        d = ImageDraw.Draw(img_rgb)
        # Left chair: cream sketchbook with tiny dark cat doodle (x: 218..233, y: 186..196)
        d.rectangle([241, 187, 255, 195], fill=(224, 214, 188), outline=(74, 62, 50))
        d.rectangle([243, 189, 253, 193], fill=(238, 230, 206))
        d.rectangle([246, 190, 250, 193], fill=(58, 52, 58))  # tiny cat body
        d.point((246, 189), fill=(58, 52, 58))
        d.point((250, 189), fill=(58, 52, 58))
        # Right chair: folded slate-blue jeans ("nyarra", x: 348..366, y: 187..196)
        d.rectangle([349, 187, 367, 195], fill=(72, 94, 122), outline=(34, 44, 60))
        d.line([(350, 191), (366, 191)], fill=(50, 66, 88))
        d.line([(351, 188), (365, 188)], fill=(104, 130, 160))
        return img_rgb

    lakas_rgb = draw_lakas_props(quantize_clean(lakas_g, 38, 4.5).convert("RGB"))
    lakas_rgb.quantize(colors=44, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).save(
        os.path.join(OUT, "lakas.png"), optimize=True
    )

    lakas_este_rgb = quantize_clean(warm_lamp_variant(lakas_raw), 42, 6.0).convert("RGB")
    dl = ImageDraw.Draw(lakas_este_rgb)
    # Crisp lampshade & stem matching lakas.png table lamp position (x ~ 321, y ~ 146..170)
    dl.polygon([(315, 147), (327, 147), (331, 159), (311, 159)], fill=(250, 228, 174), outline=(112, 74, 42))
    dl.line([(312, 158), (330, 158)], fill=(255, 244, 212))
    dl.rectangle([320, 160, 322, 168], fill=(122, 86, 52))
    dl.rectangle([318, 168, 324, 170], fill=(92, 64, 38))
    lakas_este_rgb = draw_lakas_props(lakas_este_rgb)
    lakas_este_rgb.quantize(colors=48, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).save(
        os.path.join(OUT, "lakas_este.png"), optimize=True
    )

    # 2. Utca / BOMIDO storefront + title screen + FG glass mask
    utca_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_utca")))
    utca_g = apply_utca_mood(utca_raw, dusk_title=False)
    utca_q = quantize_clean(utca_g, 40, 4.5)
    utca_q.save(os.path.join(OUT, "utca_plaza.png"), optimize=True)
    make_utca_fg(utca_q.convert("RGB")).save(os.path.join(OUT, "utca_plaza_fg.png"), optimize=True)

    title_g = apply_utca_mood(utca_raw, dusk_title=True)
    quantize_clean(title_g, 40, 4.8).save(os.path.join(OUT, "title_street.png"), optimize=True)

    # 3. Office corridor (cool stormy slate glass inside diagonal window quad + one living emerald plant)
    iroda_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_iroda")))
    iroda_g = grade_scene(
        iroda_raw, contrast=1.15, sat=1.06,
        shadow_tint=(-12, -4, 10), mid_mul=(0.90, 0.94, 1.00), hi_tint=(0, 4, 6), vignette=0.14,
    )
    ipx = iroda_g.load()
    for y in range(42, 214):
        for x in range(372, W):
            # Perspective glass window bounds (sloped top & bottom sills)
            y_top = 74 - (x - 372) * 0.25
            y_bot = 194 + (x - 372) * 0.14
            if y < y_top or y > y_bot:
                continue
            r, g, b = ipx[x, y]
            # Only tint cooler sky/glass pixels, leave dark frame mullions crisp
            if r + g + b > 180 and b >= r - 8:
                ipx[x, y] = (clamp8(r * 0.84 - 2), clamp8(g * 0.94 + 2), clamp8(b * 1.08 + 10))
    for y in range(130, 199):
        for x in range(242, 275):
            r, g, b = ipx[x, y]
            if g > r + 4 and g >= b:
                ipx[x, y] = (clamp8(r * 0.70), clamp8(g * 1.24 + 18), clamp8(b * 0.76))
    quantize_clean(iroda_g, 40, 4.5).save(os.path.join(OUT, "iroda.png"), optimize=True)

    # 4. Canteen (moody stormy teal-slate) + vivid foreground table overlay
    kantin_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_kantin")))
    kantin_g = grade_scene(
        kantin_raw, contrast=1.16, sat=1.05,
        shadow_tint=(-14, -4, 10), mid_mul=(0.86, 0.93, 0.98), hi_tint=(-2, 6, 8), vignette=0.16,
    )
    quantize_clean(kantin_g, 36, 4.5).save(os.path.join(OUT, "kantin.png"), optimize=True)
    make_kantin_asztal().save(os.path.join(OUT, "kantin_asztal.png"), optimize=True)

    # 5. Highway sedan (moody teal-indigo mist + vivid golden-ochre car + crisp coral taillight & wet road reflection)
    auto_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_auto")))
    auto_g = grade_scene(
        auto_raw, contrast=1.16, sat=1.10,
        shadow_tint=(-14, -4, 12), mid_mul=(0.86, 0.93, 1.00), hi_tint=(4, 4, 4), vignette=0.14,
    )
    apx = auto_g.load()
    for y in range(H):
        for x in range(W):
            r, g, b = apx[x, y]
            if 152 <= y <= 184 and 195 <= x <= 270 and r > 140 and g > 75 and b < 90:
                apx[x, y] = (int(r * 0.36), int(g * 0.42), int(b * 0.60 + 18))
                continue
            if 150 <= y <= 232 and 100 <= x <= 375 and r > g + 16 and g > b + 16:
                apx[x, y] = (clamp8(r * 1.18 + 14), clamp8(g * 1.08 + 6), clamp8(b * 0.72))
    auto_g = apply_radial_light(auto_g, 366, 212, 96, 36, (44, 30, 4), power=1.55, box=(348, 190, 472, 250))
    auto_rgb = quantize_clean(auto_g, 40, 4.5).convert("RGB")
    # Stamp subtle coral-crimson taillight + softly blended wet asphalt reflection
    draw_a = ImageDraw.Draw(auto_rgb)
    draw_a.rectangle([109, 194, 114, 202], fill=(232, 68, 74))
    draw_a.rectangle([110, 196, 113, 200], fill=(255, 174, 150))
    rpx = auto_rgb.load()
    for ry, w_len, a in ((228, 22, 0.36), (232, 18, 0.28), (236, 12, 0.20)):
        for rx in range(108 - w_len // 2, 108 + w_len // 2 + 1):
            if (rx + ry) % 2 == 0:
                cr, cg, cb = rpx[rx, ry]
                rpx[rx, ry] = (clamp8(cr * (1 - a) + 220 * a), clamp8(cg * (1 - a) + 64 * a), clamp8(cb * (1 - a) + 70 * a))
    auto_rgb.quantize(colors=46, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).save(
        os.path.join(OUT, "auto_taj.png"), optimize=True
    )

    # 6. FLIDA 1988 drugstore (cool glass-only left window, warm amber counter lamp, vivid jewel cosmetic bottles!)
    flida_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_flida")))
    flida_g = grade_scene(
        flida_raw, contrast=1.14, sat=1.10,
        shadow_tint=(-10, -4, 10), mid_mul=(0.94, 0.94, 0.96), hi_tint=(8, 4, -2), vignette=0.14,
    )
    fpx = flida_g.load()
    for y in range(20, 228):
        for x in range(0, 122):
            # Stay below upper diagonal window lintel so ceiling & interior wall never tint blue
            if y < 12 + x * 0.62 or y > 224 - x * 0.14:
                continue
            r, g, b = fpx[x, y]
            if b >= r - 2 and r + g + b > 170:
                fpx[x, y] = (clamp8(r * 0.82 - 2), clamp8(g * 0.91 + 2), clamp8(b * 1.09 + 12))
    flida_g = apply_radial_light(flida_g, 414, 118, 140, 126, (54, 30, -4), power=1.55)
    flida_rgb = quantize_clean(flida_g, 40, 4.5).convert("RGB")
    draw_f = ImageDraw.Draw(flida_rgb)
    draw_f.rectangle([196, 62, 260, 76], fill=(42, 50, 56), outline=(198, 184, 158))
    draw_sign_text(draw_f, "FLIDA", 228, 69, (242, 224, 190), shadow=(24, 28, 32), spacing=2, scale=1)
    # Subtle jewel-toned Western cosmetic bottles on shelf ledges & counter
    jewel_bottles = [
        (164, 151, 3, 5, (206, 68, 82), (236, 222, 194)),
        (171, 151, 3, 4, (224, 162, 56), (244, 236, 214)),
        (206, 134, 3, 6, (54, 164, 118), (226, 216, 188)),
        (214, 134, 3, 5, (68, 116, 192), (236, 238, 244)),
        (246, 151, 3, 5, (206, 74, 88), (242, 220, 178)),
        (288, 158, 3, 4, (222, 168, 62), (72, 54, 38)),
        (296, 158, 3, 6, (58, 164, 124), (232, 218, 174)),
        (366, 176, 4, 7, (218, 72, 84), (244, 230, 194)),
        (373, 176, 3, 5, (230, 176, 64), (244, 236, 208)),
        (381, 176, 3, 6, (58, 168, 126), (230, 220, 186)),
        (408, 176, 4, 6, (72, 120, 198), (242, 238, 220)),
        (417, 176, 3, 4, (214, 70, 82), (244, 234, 204)),
    ]
    for bx, by, bw, bh, bcol, ccol in jewel_bottles:
        draw_f.rectangle([bx, by - bh, bx + bw - 1, by], fill=bcol)
        draw_f.rectangle([bx, by - bh, bx + bw - 1, by - bh + 1], fill=ccol)
        draw_f.rectangle([bx, by - bh + 2, bx, by - 2], fill=(min(255, bcol[0] + 38), min(255, bcol[1] + 38), min(255, bcol[2] + 38)))
    # Tiny cup with fanned ivory perfume blotter strips (illatcsikok) on counter corner
    draw_f.rectangle([357, 172, 363, 176], fill=(56, 62, 70), outline=(28, 32, 38))
    draw_f.line([(358, 172), (355, 167)], fill=(246, 240, 224))
    draw_f.line([(360, 172), (360, 166)], fill=(252, 246, 232))
    draw_f.line([(362, 172), (365, 168)], fill=(238, 230, 212))
    flida_q = flida_rgb.quantize(colors=48, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    flida_q.save(os.path.join(OUT, "flida.png"), optimize=True)
    make_flida_echo(flida_q.convert("RGB")).save(os.path.join(OUT, "utca_flida_echo.png"), optimize=True)

    # 7. Kindergarten 1988 (warm-shadow nostalgia, glowing golden autumn windows, elliptical rug accent)
    ovi_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_ovi")))
    ovi_g = grade_scene(
        ovi_raw, contrast=1.12, sat=1.12,
        shadow_tint=(-8, -6, 4), mid_mul=(0.98, 0.95, 0.92), hi_tint=(10, 6, -4), vignette=0.14,
    )
    opx = ovi_g.load()
    for y in range(48, 142):
        for x in list(range(108, 168)) + list(range(312, 372)):
            r, g, b = opx[x, y]
            if r > 140 and g > 110:
                opx[x, y] = (clamp8(r * 1.10 + 10), clamp8(g * 1.03 + 4), clamp8(b * 0.80))
    # Strictly elliptical mask matching the oval rug (zero rectangular orange bleed onto floorboards!)
    for y in range(214, 266):
        dy = (y - 240) / 25.5
        for x in range(132, 348):
            dx = (x - 240) / 106.0
            if dx * dx + dy * dy > 1.0:
                continue
            r, g, b = opx[x, y]
            if r > b + 28:
                opx[x, y] = (clamp8(r * 1.12 + 8), clamp8(g * 0.95), clamp8(b * 0.88))
            elif b > r + 4 and g > r + 4:
                opx[x, y] = (clamp8(r * 0.80), clamp8(g * 1.12 + 6), clamp8(b * 1.16 + 10))
    quantize_clean(ovi_g, 42, 4.5).save(os.path.join(OUT, "ovi.png"), optimize=True)

    # 8. Kitchen 1988 (moody dusk slate-cobalt glass ONLY + smooth amber ceiling lamp + vivid cucumber salad!)
    konyha_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_konyha")))
    konyha_g = grade_scene(
        konyha_raw, contrast=1.15, sat=1.08,
        shadow_tint=(-12, -8, 10), mid_mul=(0.90, 0.92, 0.98), hi_tint=(8, 4, -2), vignette=0.18,
    )
    kpx = konyha_g.load()
    for y in range(46, 138):
        for x in range(34, 122):
            r, g, b = kpx[x, y]
            # Only tint cool glass pane pixels (skip darker wooden mullions & sill)
            if b > r + 10 and r + g + b > 140:
                kpx[x, y] = (clamp8(r * 0.64), clamp8(g * 0.78 + 4), clamp8(b * 1.04 + 14))
    konyha_g = apply_radial_light(konyha_g, 385, 148, 136, 122, (46, 24, -6), power=1.7)
    konyha_rgb = quantize_clean(konyha_g, 44, 6.2).convert("RGB")
    draw_k = ImageDraw.Draw(konyha_rgb)
    kbx, kby = 388, 171
    draw_k.ellipse([kbx - 11, kby - 3, kbx + 11, kby + 5], fill=(224, 210, 162), outline=(56, 46, 36))
    draw_k.ellipse([kbx - 8, kby - 3, kbx + 8, kby + 2], fill=(78, 186, 76))
    draw_k.ellipse([kbx - 5, kby - 2, kbx + 4, kby + 1], fill=(142, 224, 98))
    draw_k.rectangle([kbx + 2, kby - 1, kbx + 5, kby + 0], fill=(240, 118, 126))
    konyha_rgb.quantize(colors=48, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).save(
        os.path.join(OUT, "konyha.png"), optimize=True
    )

    # 9. Programmatic moody slate-navy elevator
    make_lift().save(os.path.join(OUT, "lift.png"), optimize=True)

    # 10. Badacsony 1987 intermezzo (feathered dark cedarwood + smooth sunset gold + crisp post-quantize green pickle!)
    bada_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_badacsony")))
    bada_g = grade_scene(
        bada_raw, contrast=1.15, sat=1.16,
        shadow_tint=(-10, -4, 8), mid_mul=(1.02, 0.96, 0.90), hi_tint=(14, 5, -8), vignette=0.14,
    )
    bpx = bada_g.load()
    for y in range(H):
        for x in range(W):
            r, g, b = bpx[x, y]
            # Smoothly feathered shack cedar darkening (zero vertical seam!)
            shack_w = max(0.0, min(1.0, (116 - x) / 42.0))
            if shack_w > 0.0:
                m = 1.0 - 0.22 * shack_w
                r, g, b = r * m, g * (m - 0.02 * shack_w), b * m
            # Smoothly feathered molten tangerine-gold sky & lake sun-path
            sky_w = max(0.0, min(1.0, (132 - y) / 28.0)) * max(0.0, min(1.0, (x - 105) / 60.0))
            if sky_w > 0.0 and r > 150 and g > 110:
                r = r + sky_w * 16
                g = g + sky_w * 4
                b = b - sky_w * 24
            water_w = max(0.0, min(1.0, (y - 128) / 22.0)) * max(0.0, min(1.0, (x - 240) / 85.0))
            if water_w > 0.0 and r > b + 14:
                r = r + water_w * 18
                g = g + water_w * 6
                b = b - water_w * 20
            bpx[x, y] = (clamp8(r), clamp8(g), clamp8(b))
    bada_rgb = quantize_clean(bada_g, 42, 4.8).convert("RGB")
    # Crisp pickled cucumber (kovaszos uborka) tucked neatly beside the bread/fish tray post-quantize
    draw_b = ImageDraw.Draw(bada_rgb)
    draw_b.ellipse([198, 204, 211, 208], fill=(76, 174, 62), outline=(32, 68, 26))
    draw_b.line([(201, 205), (208, 205)], fill=(148, 224, 98))
    bada_rgb.quantize(colors=46, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).save(
        os.path.join(OUT, "badacsony.png"), optimize=True
    )

    total = 0
    for fn in sorted(os.listdir(OUT)):
        if fn.endswith(".png"):
            p = os.path.join(OUT, fn)
            sz = os.path.getsize(p)
            total += sz
            im = Image.open(p)
            print(f"  {fn:24s} {im.size[0]}x{im.size[1]} {im.mode:4s} {sz/1024:6.1f} KB")
    print(f"Total art/scenes: {total/1024:.1f} KB")


if __name__ == "__main__":
    main()
