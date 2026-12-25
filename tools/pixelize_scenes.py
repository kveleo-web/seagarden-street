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
    """Crisp 480x270 RGBA honed dark veined-marble table w/ brass trim, matte-black tray, emerald cucumber & smoked glass."""
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Deep floor shadow under designer pedestal table
    d.rectangle([136, 260, 344, 269], fill=(8, 12, 18, 175))
    # Brushed-black architectural steel legs
    for lx in (148, 324):
        d.rectangle([lx, 234, lx + 8, 269], fill=(16, 20, 26, 255))
        d.rectangle([lx + 1, 234, lx + 2, 269], fill=(38, 46, 54, 255))
    # Honed dark charcoal-slate marble tabletop
    poly = [(144, 204), (336, 204), (350, 231), (130, 231)]
    d.polygon(poly, fill=(34, 42, 46, 255))
    # Subtle pale-cool overhead window sheen + delicate mineral veins
    light_poly = [(186, 204), (258, 204), (270, 231), (174, 231)]
    d.polygon(light_poly, fill=(52, 64, 70, 255))
    d.line([(154, 224), (186, 212), (206, 218)], fill=(66, 78, 84, 255))
    d.line([(266, 208), (298, 222), (324, 214)], fill=(62, 74, 80, 255))
    d.line([(144, 204), (336, 204)], fill=(124, 140, 144, 255))
    # Brushed-brass luxury edge trim
    d.rectangle([130, 231, 350, 234], fill=(148, 118, 62, 255))
    d.line([(130, 231), (350, 231)], fill=(204, 170, 98, 255))
    d.rectangle([130, 234, 350, 239], fill=(22, 26, 32, 255))
    d.line([(130, 239), (350, 239)], fill=(12, 16, 20, 255))

    # Minimalist matte-black serving tray with thin brass rim highlight
    tpoly = [(194, 211), (262, 211), (268, 226), (188, 226)]
    d.polygon(tpoly, fill=(24, 28, 34, 255))
    d.line([(194, 211), (262, 211)], fill=(138, 110, 62, 255))
    d.rectangle([188, 226, 268, 228], fill=(14, 16, 22, 255))

    # Artisanal off-white bowl holding THE vivid green centerpiece accent: cucumber salad!
    bx, by = 224, 214
    d.ellipse([bx - 13, by - 4, bx + 13, by + 9], fill=(226, 218, 198, 255), outline=(42, 42, 46, 255))
    d.ellipse([bx - 10, by - 4, bx + 10, by + 4], fill=(74, 186, 76, 255))
    d.ellipse([bx - 8, by - 3, bx - 1, by + 2], fill=(138, 226, 98, 255))
    d.ellipse([bx + 0, by - 3, bx + 7, by + 2], fill=(112, 204, 86, 255))
    d.rectangle([bx - 4, by - 1, bx - 1, by + 1], fill=(242, 112, 122, 255))  # crisp coral radish
    d.rectangle([bx + 4, by - 2, bx + 5, by - 1], fill=(38, 108, 44, 255))     # dill speck
    d.rectangle([bx - 6, by + 0, bx - 5, by + 1], fill=(240, 250, 226, 255))  # wet sheen

    # Tall smoked-glass designer tumbler with vivid aquamarine water
    gx, gy = 278, 202
    d.rectangle([gx, gy, gx + 8, gy + 18], fill=(92, 134, 140, 218), outline=(28, 44, 52, 255))
    d.rectangle([gx + 1, gy + 7, gx + 7, gy + 17], fill=(94, 202, 202, 240))
    d.line([(gx + 1, gy + 7), (gx + 7, gy + 7)], fill=(220, 250, 246, 255))
    d.line([(gx + 2, gy + 2), (gx + 2, gy + 15)], fill=(236, 252, 250, 220))

    # Minimalist brushed-steel fork
    d.line([(245, 222), (259, 217)], fill=(198, 208, 212, 255))
    d.rectangle([244, 221, 246, 223], fill=(154, 166, 170, 255))
    return im


def draw_office_chairs_bg(iroda_rgb: Image.Image) -> Image.Image:
    """Stamp 4 ergonomic dark-mesh swivel chair backs + muted ficus plant behind desk lane."""
    d = ImageDraw.Draw(iroda_rgb)
    for cx in (116, 206, 296, 386):
        # Soft floor shadow under chair base
        d.ellipse([cx - 18, 236, cx + 18, 244], fill=(24, 30, 38))
        # 5-point splayed caster base
        d.line([(cx - 14, 241), (cx, 237), (cx + 14, 241)], fill=(28, 34, 42), width=2)
        d.line([(cx - 8, 242), (cx, 237), (cx + 8, 242)], fill=(36, 42, 50), width=1)
        d.rectangle([cx - 15, 240, cx - 13, 242], fill=(16, 20, 26))
        d.rectangle([cx + 13, 240, cx + 15, 242], fill=(16, 20, 26))
        # Gas cylinder connecting cleanly to seat pan
        d.rectangle([cx - 2, 221, cx + 2, 238], fill=(34, 40, 48))
        # Charcoal seat pan eliminating backrest-stem gap
        d.rounded_rectangle([cx - 11, 215, cx + 11, 221], radius=2, fill=(28, 34, 42), outline=(18, 22, 28))
        d.line([(cx - 9, 216), (cx + 9, 216)], fill=(46, 54, 64))
        # Tall ergonomic mesh backrest
        d.rounded_rectangle([cx - 11, 186, cx + 11, 215], radius=3, fill=(32, 38, 46), outline=(20, 24, 32))
        d.rectangle([cx - 8, 189, cx + 8, 212], fill=(44, 52, 62))
        d.line([(cx - 6, 193), (cx + 6, 193)], fill=(54, 62, 74))
        d.line([(cx - 6, 200), (cx + 6, 200)], fill=(54, 62, 74))
    # Subtle potted office ficus between Desk 2 & Desk 3 (x=252)
    d.rectangle([245, 224, 259, 238], fill=(108, 72, 58), outline=(38, 28, 24))
    d.rectangle([244, 221, 260, 224], fill=(134, 88, 70))
    d.rectangle([251, 192, 253, 221], fill=(74, 52, 38))
    for lx, ly, rx, ry, col in (
        (244, 184, 256, 196, (38, 98, 62)),
        (250, 178, 262, 192, (48, 118, 74)),
        (240, 194, 252, 204, (34, 84, 54)),
        (252, 192, 264, 203, (56, 132, 82)),
    ):
        d.ellipse([lx, ly, rx, ry], fill=col)
    return iroda_rgb


def make_iroda_fg() -> Image.Image:
    """Crisp 480x270 RGBA foreground layer: 4 spaced corporate desks w/ monitors & personal props."""
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    desks = [
        (116, "marci"),
        (206, "nora"),
        (296, "klara"),
        (386, "zsofi"),
    ]
    for cx, who in desks:
        x0, x1 = cx - 32, cx + 32
        # Soft cast shadow beneath desk
        d.rectangle([x0 - 2, 238, x1 + 2, 244], fill=(12, 16, 22, 115))
        # Steel legs
        d.rectangle([x0 + 2, 215, x0 + 5, 241], fill=(34, 40, 48, 255))
        d.rectangle([x1 - 5, 215, x1 - 2, 241], fill=(34, 40, 48, 255))
        # Front modesty panel
        d.rectangle([x0 + 4, 216, x1 - 4, 236], fill=(46, 54, 62, 255))
        d.line([(x0 + 4, 217), (x1 - 4, 217)], fill=(30, 36, 44, 255))
        # Sleek warm-grey laminated desktop surface
        d.rectangle([x0, 211, x1, 216], fill=(116, 118, 114, 255))
        d.line([(x0, 211), (x1, 211)], fill=(154, 158, 152, 255))
        d.line([(x0, 216), (x1, 216)], fill=(64, 68, 70, 255))

        if who == "marci":
            # Wide monitor angled slightly + red P1 corner dot + messy dark mug
            d.rectangle([cx + 12, 206, cx + 16, 211], fill=(30, 34, 40, 255))
            d.rectangle([cx + 2, 190, cx + 28, 206], fill=(28, 32, 38, 255), outline=(14, 18, 24, 255))
            d.rectangle([cx + 23, 192, cx + 25, 194], fill=(224, 72, 76, 255))  # tiny P1 alert dot
            d.rectangle([cx - 22, 204, cx - 15, 211], fill=(92, 96, 102, 255))  # mug
            d.rectangle([cx - 10, 209, cx + 4, 211], fill=(38, 42, 48, 255))    # keyboard
        elif who == "nora":
            # Phone stand + white paper cup + corner of untouched foil triangle sandwich!
            d.rectangle([cx + 10, 192, cx + 26, 206], fill=(30, 36, 42, 255), outline=(14, 18, 24, 255))
            d.rectangle([cx + 14, 206, cx + 22, 211], fill=(36, 42, 48, 255))
            d.rectangle([cx - 22, 202, cx - 15, 211], fill=(224, 222, 214, 255))  # paper cup
            d.rectangle([cx - 22, 201, cx - 15, 202], fill=(64, 52, 44, 255))     # lid
            # Tiny silver foil-wrapped sandwich sitting untouched beside her keyboard
            d.polygon([(cx - 10, 211), (cx - 2, 204), (cx + 4, 211)], fill=(182, 194, 202, 255))
            d.line([(cx - 6, 208), (cx + 1, 208)], fill=(232, 240, 244, 255))
        elif who == "klara":
            # Monitor pushed aside + mini glowing desk ring-light clip & tilted smartphone
            d.rectangle([cx - 26, 194, cx - 8, 207], fill=(28, 34, 40, 255), outline=(14, 18, 24, 255))
            d.rectangle([cx - 20, 207, cx - 14, 211], fill=(32, 38, 44, 255))
            # Mini ring light halo
            d.rectangle([cx + 16, 196, cx + 18, 211], fill=(42, 46, 52, 255))
            d.ellipse([cx + 11, 184, cx + 23, 196], outline=(248, 238, 202, 255), width=2)
            # Phone tilted
            d.rectangle([cx + 5, 202, cx + 10, 210], fill=(24, 28, 34, 255))
            d.rectangle([cx + 6, 203, cx + 9, 208], fill=(238, 182, 126, 255))
        else:
            # Zsofi: monitor + teal mug + glowing cyan smartphone
            d.rectangle([cx - 24, 192, cx - 4, 206], fill=(28, 34, 40, 255), outline=(14, 18, 24, 255))
            d.rectangle([cx - 17, 206, cx - 11, 211], fill=(34, 40, 46, 255))
            d.rectangle([cx + 18, 204, cx + 25, 211], fill=(48, 134, 146, 255))  # teal mug
            d.rectangle([cx + 6, 208, cx + 14, 211], fill=(24, 30, 38, 255))     # phone flat
            d.rectangle([cx + 7, 208, cx + 13, 209], fill=(104, 236, 228, 255))  # cyan glow
    return im


def make_kantin_fancy(raw: Image.Image) -> Image.Image:
    """Fancier AND more oppressive executive canteen: grounded walnut fluted columns, black-brass pendants, stone bar, grounded phone-lit diners."""
    g = grade_scene(
        raw, contrast=1.22, sat=0.92,
        shadow_tint=(-16, -8, 10), mid_mul=(0.68, 0.75, 0.82), hi_tint=(-4, 4, 8), vignette=0.28,
    )
    # Oppressive cavernous dark ceiling band with subtle slat grooves & brass cornice
    d = ImageDraw.Draw(g)
    d.rectangle([0, 0, W, 46], fill=(14, 20, 26))
    for sy in range(6, 45, 7):
        d.line([(34, sy), (446, sy)], fill=(20, 27, 34))
    d.line([(34, 45), (446, 45)], fill=(104, 86, 52))
    d.line([(34, 46), (446, 46)], fill=(42, 52, 60))

    # Full-height grounded dark fluted-walnut luxury columns (y: 0..270)
    for x0, x1 in ((0, 34), (446, 480)):
        d.rectangle([x0, 0, x1, 270], fill=(32, 24, 20))
        for rx in range(x0 + 3, x1, 5):
            d.line([(rx, 0), (rx, 270)], fill=(48, 36, 28))
            d.line([(rx + 1, 0), (rx + 1, 270)], fill=(18, 14, 12))
        edge_x = x1 if x0 == 0 else x0
        d.line([(edge_x, 0), (edge_x, 270)], fill=(128, 102, 58))

    # Grounded minimalist dark-stone espresso/serving counter (x: 340..446, grounded cleanly to y=220)
    d.rectangle([346, 126, 445, 220], fill=(20, 26, 32))
    # 3 crisp minimalist monochrome menu panels
    for mx in (354, 384, 414):
        d.rectangle([mx, 98, mx + 24, 120], fill=(214, 222, 222), outline=(36, 42, 48))
        d.rectangle([mx + 3, 103, mx + 18, 105], fill=(44, 52, 58))
        d.rectangle([mx + 3, 109, mx + 20, 110], fill=(82, 92, 98))
        d.rectangle([mx + 3, 114, mx + 14, 115], fill=(82, 92, 98))
    # Counter front slats & brushed-brass top edge grounded to y=220
    d.rectangle([342, 166, 445, 217], fill=(26, 32, 38), outline=(14, 18, 22))
    for sx in range(350, 442, 8):
        d.line([(sx, 167), (sx, 216)], fill=(20, 25, 31))
        d.line([(sx + 1, 167), (sx + 1, 216)], fill=(34, 41, 48))
    # Dark recessed plinth shadow grounding counter to floor
    d.rectangle([340, 216, 445, 222], fill=(10, 14, 18))
    # Subtle reflected floor sheen below counter plinth
    for ry in range(222, 242):
        alpha = max(0, 1.0 - (ry - 222) / 20.0)
        col = (clamp8(20 + 22 * alpha), clamp8(28 + 26 * alpha), clamp8(38 + 30 * alpha))
        d.line([(342, ry), (445, ry)], fill=col)
    # Brushed-brass counter top edge
    d.rectangle([340, 163, 445, 166], fill=(156, 126, 68))
    d.line([(340, 163), (445, 163)], fill=(214, 184, 108))
    # Chrome espresso machine & minimalist glass vitrine
    d.rectangle([362, 146, 392, 163], fill=(46, 54, 62), outline=(22, 26, 32))
    d.rectangle([366, 149, 386, 154], fill=(128, 142, 148))
    d.rectangle([404, 152, 434, 163], fill=(64, 82, 88), outline=(112, 134, 140))

    # 2 quiet distant corporate diners seated grounded at the raw plate's left café tables (no floating tables!)
    # Left table diner at x=56 facing right
    d.ellipse([52, 174, 59, 181], fill=(18, 24, 30))
    d.rectangle([51, 181, 60, 196], fill=(22, 28, 36))
    d.rectangle([52, 196, 58, 207], fill=(16, 20, 26))
    d.rectangle([60, 186, 62, 189], fill=(116, 232, 240))
    # Second table diner at x=132 facing left
    d.ellipse([129, 174, 136, 181], fill=(18, 24, 30))
    d.rectangle([128, 181, 137, 196], fill=(22, 28, 36))
    d.rectangle([130, 196, 136, 207], fill=(16, 20, 26))
    d.rectangle([126, 186, 128, 189], fill=(116, 232, 240))

    # 4 matte-black & brushed-brass designer pendant lamps hanging cleanly down to y=70
    for lx in (84, 178, 284, 386):
        d.line([(lx, 46), (lx, 60)], fill=(18, 22, 28))
        d.polygon([(lx - 13, 70), (lx + 13, 70), (lx + 6, 60), (lx - 6, 60)], fill=(18, 22, 28))
        d.line([(lx - 12, 70), (lx + 12, 70)], fill=(188, 154, 86))
        d.rectangle([lx - 5, 70, lx + 5, 72], fill=(244, 224, 172))
        g = apply_radial_light(g, lx, 86, 54, 72, (28, 22, 8), power=2.0, box=(max(0, lx - 56), 70, min(W, lx + 56), 164))
        d = ImageDraw.Draw(g)

    return quantize_clean(g, 42, 4.8)


def make_hatar_1988() -> Image.Image:
    """Rain-soaked 1988 Iron Curtain border checkpoint canopy with harsh dithered fluorescent cones & guard booth."""
    im = Image.new("RGB", (W, H), (14, 20, 30))
    d = ImageDraw.Draw(im)

    # Stormy slate-indigo twilight sky band + subtle Bayer gradient
    px = im.load()
    for y in range(186):
        t = y / 186.0
        for x in range(W):
            bias = ((BAYER4[y & 3][x & 3] + 0.5) / 16.0 - 0.5) * 6.0
            r = 14 + t * 24 + bias * 0.4
            g = 20 + t * 32 + bias * 0.5
            b = 32 + t * 44 + bias * 0.6
            px[x, y] = (clamp8(r), clamp8(g), clamp8(b))

    # Distant misty pine treeline & looming low hills
    for y in range(148, 188):
        for x in range(W):
            ridge = 152 + int(math.sin(x * 0.018) * 6 + math.cos(x * 0.043) * 3)
            if y >= ridge:
                px[x, y] = (20, 28, 40)
    for tx in range(4, W, 16):
        th = 24 + (tx * 17) % 18
        d.polygon([(tx, 188 - th), (tx - 7, 190), (tx + 7, 190)], fill=(12, 18, 28))

    # Distant border watchtower silhouette on far left mist
    d.rectangle([52, 118, 66, 128], fill=(18, 24, 34))
    d.rectangle([50, 116, 68, 119], fill=(12, 16, 26))
    d.line([(54, 128), (50, 188)], fill=(18, 24, 34), width=2)
    d.line([(64, 128), (68, 188)], fill=(18, 24, 34), width=2)
    d.rectangle([56, 121, 62, 124], fill=(188, 136, 76))  # tiny distant amber lookout slit

    # Faint distant Austrian town glow far right edge (beyond the barrier!)
    im = apply_radial_light(im, 476, 192, 68, 42, (36, 26, 10), power=1.9)
    d = ImageDraw.Draw(im)

    # Concrete border checkpoint canopy (looming flat brutalist roof x: 146..474)
    d.rectangle([156, 106, 164, 214], fill=(46, 54, 66))  # left support pillar
    d.rectangle([296, 106, 304, 214], fill=(46, 54, 66))  # mid support pillar
    d.rectangle([454, 106, 462, 214], fill=(46, 54, 66))  # right support pillar
    d.rectangle([146, 86, 474, 108], fill=(64, 74, 88), outline=(24, 30, 42))
    d.rectangle([146, 86, 474, 91], fill=(92, 102, 116))
    d.rectangle([146, 106, 474, 109], fill=(32, 38, 48))

    # Harsh overhead fluorescent strips casting dithered cold light cones
    px = im.load()
    for lx in (192, 248, 326, 384, 434):
        d.rectangle([lx - 14, 108, lx + 14, 110], fill=(228, 244, 246))
        for y in range(111, 212):
            spread = 14 + (y - 111) * 0.24
            fade = (1.0 - (y - 111) / 110.0) * 0.56
            for x in range(max(0, int(lx - spread)), min(W, int(lx + spread))):
                dx = abs(x - lx) / spread
                w = max(0.0, 1.0 - dx) * fade
                if w > (BAYER4[y & 3][x & 3] + 0.5) / 16.0:
                    r, g, b = px[x, y]
                    px[x, y] = (clamp8(r + 42), clamp8(g + 56), clamp8(b + 66))

    # Concrete guard booth (x: 328..388, y: 146..214) with red-white border stripe
    d.rectangle([326, 144, 390, 148], fill=(88, 96, 108))
    d.rectangle([328, 148, 388, 214], fill=(56, 66, 78), outline=(26, 32, 42))
    d.rectangle([328, 184, 388, 189], fill=(222, 224, 220))
    d.rectangle([328, 189, 388, 194], fill=(182, 44, 52))
    # Warm amber booth window
    d.rectangle([336, 156, 376, 178], fill=(228, 190, 126), outline=(28, 34, 44))
    d.line([(356, 156), (356, 178)], fill=(42, 48, 56), width=2)

    # Left red no-entry sign + traffic sign post
    d.rectangle([226, 154, 229, 214], fill=(54, 62, 72))
    d.ellipse([218, 138, 237, 157], fill=(198, 42, 50), outline=(232, 236, 232))
    d.rectangle([222, 146, 233, 149], fill=(238, 240, 236))

    # Traffic signal post (animated red/green lamp drawn in JS at x:404, y:146..170)
    d.rectangle([402, 174, 405, 214], fill=(38, 44, 54))
    d.rectangle([397, 144, 410, 175], fill=(18, 22, 30), outline=(58, 66, 78))

    # Distant highway sign far left
    d.rectangle([94, 156, 124, 176], fill=(32, 52, 68), outline=(196, 206, 208))
    d.line([(108, 176), (108, 212)], fill=(46, 54, 64), width=2)
    d.line([(98, 162), (116, 162)], fill=(214, 220, 216), width=2)
    d.line([(98, 169), (112, 169)], fill=(188, 196, 192))

    # Curb & rain-slicked dark asphalt road (y: 212..270)
    d.rectangle([0, 211, W, 214], fill=(72, 82, 94))
    d.rectangle([0, 214, W, H], fill=(22, 28, 36))
    for i in range(0, W, 56):
        d.rectangle([i + 8, 244, i + 34, 246], fill=(74, 86, 98))
    # Wet pavement sheen stripes
    px = im.load()
    for y in range(216, H):
        for x in range(W):
            if (x * 7 + y * 13) % 29 == 0:
                r, g, b = px[x, y]
                px[x, y] = (clamp8(r + 12), clamp8(g + 16), clamp8(b + 22))
    return im.quantize(colors=46, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)


def make_dacia_1300() -> Image.Image:
    """Authentic angular 1988 Dacia 1300 / Renault 12 sedan (152x58 RGBA) w/ 5 family silhouettes inside."""
    im = Image.new("RGBA", (152, 58), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    # Color ramp: faded mustard-ochre 1988 Dacia 1300
    body_mid = (168, 134, 72, 255)
    body_hi = (202, 170, 102, 255)
    body_sh = (122, 94, 48, 255)
    body_dp = (76, 58, 32, 255)
    chrome = (196, 206, 212, 255)
    chrome_dk = (118, 128, 136, 255)
    glass = (30, 42, 58, 255)

    # Subtle undercarriage shadow
    d.rectangle([12, 51, 138, 56], fill=(8, 12, 18, 165))

    # Main Dacia 1300 side body: signature long hood + slightly sloping rear deck!
    body_poly = [
        (8, 33),    # rear tail corner
        (16, 27),   # sloping trunk deck start
        (36, 25),   # rear window base
        (106, 25),  # windshield base
        (140, 29),  # flat-sloping hood
        (145, 34),  # nose grille lip
        (144, 45),  # front lower valance
        (10, 45),   # rear lower rocker
    ]
    d.polygon(body_poly, fill=body_mid)
    # Cabin greenhouse (crisp Renault 12 / Dacia 1300 angular trapezoid)
    roof_poly = [(34, 26), (48, 11), (96, 11), (112, 26)]
    d.polygon(roof_poly, fill=body_mid)
    # Roof highlight & gutter drip rail
    d.line([(48, 11), (96, 11)], fill=body_hi, width=2)
    d.line([(46, 13), (98, 13)], fill=body_sh)

    # Side windows (dark tinted rainy glass with 5 family silhouettes!)
    d.polygon([(40, 25), (50, 14), (72, 14), (72, 25)], fill=glass)
    d.polygon([(75, 25), (75, 14), (94, 14), (106, 25)], fill=glass)
    # B-pillar & chrome window frames
    d.rectangle([72, 14, 75, 25], fill=body_mid)
    d.line([(39, 25), (50, 14), (95, 14), (107, 25)], fill=chrome_dk)

    # 5 cohesive backlit twilight family silhouettes inside (Grandma, 4yo Bluem, Grandpa hat, Mom bob, Dad)
    # Grandma (far rear: silver bun, rounded dark shoulder)
    d.ellipse([44, 16, 51, 22], fill=(104, 108, 118, 255))
    d.ellipse([42, 16, 46, 20], fill=(128, 132, 142, 255))
    d.rounded_rectangle([43, 22, 52, 26], radius=2, fill=(44, 48, 58, 255))
    # 4yo Bluem in muted crimson sweater
    d.ellipse([53, 18, 58, 23], fill=(176, 152, 104, 255))
    d.rounded_rectangle([52, 23, 59, 26], radius=1, fill=(146, 48, 56, 255))
    # Grandpa with flat cap / hat
    d.ellipse([61, 15, 68, 22], fill=(116, 90, 74, 255))
    d.rectangle([60, 14, 69, 16], fill=(42, 38, 38, 255))
    d.rounded_rectangle([60, 22, 69, 26], radius=2, fill=(48, 54, 54, 255))
    # Mom (front passenger, muted warm-ochre bob + subtle profile)
    d.ellipse([78, 15, 85, 22], fill=(164, 136, 92, 255))
    d.ellipse([82, 17, 86, 21], fill=(154, 118, 96, 255))
    d.rounded_rectangle([77, 22, 86, 26], radius=2, fill=(48, 66, 86, 255))
    # Dad (driver, dark hair + subtle profile)
    d.ellipse([90, 15, 97, 22], fill=(54, 46, 44, 255))
    d.ellipse([94, 17, 98, 21], fill=(142, 110, 90, 255))
    d.rounded_rectangle([89, 22, 98, 26], radius=2, fill=(36, 48, 70, 255))
    # Subtle translucent night-glass sheen wash & diagonal rain glint (alpha-composited!)
    wash = Image.new("RGBA", im.size, (0, 0, 0, 0))
    wd = ImageDraw.Draw(wash)
    wd.polygon([(40, 25), (50, 14), (72, 14), (72, 25)], fill=(28, 44, 66, 62))
    wd.polygon([(75, 25), (75, 14), (94, 14), (106, 25)], fill=(28, 44, 66, 62))
    wd.line([(46, 24), (56, 15)], fill=(154, 184, 208, 92))
    wd.line([(81, 24), (91, 15)], fill=(154, 184, 208, 92))
    im = Image.alpha_composite(im, wash)
    d = ImageDraw.Draw(im)

    # Signature 3-slit Dacia 1300 / Renault 12 C-pillar louver vent!
    for vx in (39, 41, 43):
        d.line([(vx, 20), (vx - 2, 24)], fill=(38, 32, 24, 255))

    # Iconic Dacia/Renault 12 body crease & chrome trim strip
    d.line([(16, 27), (140, 29)], fill=body_hi)
    d.line([(8, 34), (145, 34)], fill=chrome)
    d.line([(10, 41), (144, 41)], fill=body_sh)
    d.line([(10, 44), (144, 44)], fill=body_dp)
    # Door seams & chrome handles
    d.line([(46, 26), (46, 44)], fill=body_sh)
    d.line([(74, 26), (74, 44)], fill=body_sh)
    d.line([(106, 26), (106, 44)], fill=body_sh)
    d.rectangle([50, 31, 56, 33], fill=chrome)
    d.rectangle([79, 31, 85, 33], fill=chrome)

    # Rear rectangular crimson taillight & front cream headlight
    d.rectangle([7, 32, 11, 39], fill=(224, 48, 56, 255))
    d.rectangle([8, 33, 10, 36], fill=(255, 162, 148, 255))
    d.rectangle([142, 31, 146, 38], fill=(248, 232, 178, 255))
    # Slim chrome bumpers w/ black rubber end guards
    d.rectangle([4, 40, 15, 44], fill=chrome)
    d.rectangle([4, 40, 7, 44], fill=(26, 30, 36, 255))
    d.rectangle([138, 40, 149, 44], fill=chrome)
    d.rectangle([146, 40, 149, 44], fill=(26, 30, 36, 255))

    # Wheel arches & steel hubcap wheels
    for wx in (34, 116):
        d.ellipse([wx - 11, 35, wx + 11, 55], fill=(22, 24, 28, 255))
        d.ellipse([wx - 10, 36, wx + 10, 56], fill=(16, 18, 24, 255))
        d.ellipse([wx - 6, 40, wx + 6, 52], fill=(138, 146, 154, 255))
        d.ellipse([wx - 3, 43, wx + 3, 49], fill=(82, 88, 96, 255))
        d.point((wx - 2, 42), fill=(220, 228, 232, 255))
    return im


def make_kisvaros_1994() -> Image.Image:
    """1994 autumn small-town street (480x270): ochre/terracotta plaster facades, 3 curtained windows, linden trees, cobbles."""
    im = Image.new("RGB", (W, H), (64, 52, 68))
    d = ImageDraw.Draw(im)
    px = im.load()

    # Amber-to-slate autumn twilight sky (Bayer dither gradient)
    for y in range(132):
        t = y / 132.0
        for x in range(W):
            bias = ((BAYER4[y & 3][x & 3] + 0.5) / 16.0 - 0.5) * 5.0
            r = 56 + t * 118 + bias * 0.6
            g = 62 + t * 84 + bias * 0.5
            b = 88 + t * 32 + bias * 0.4
            px[x, y] = (clamp8(r), clamp8(g), clamp8(b))

    # Distant muted rooflines silhouette layer (aerial perspective!)
    d.polygon([(0, 128), (44, 106), (92, 128), (168, 122), (218, 98), (274, 122), (344, 114), (404, 96), (480, 118), (480, 160), (0, 160)], fill=(78, 66, 74))

    # Left ochre house (x: 0..176)
    d.rectangle([0, 82, 176, 214], fill=(154, 128, 94))
    d.polygon([(0, 82), (88, 52), (180, 82)], fill=(110, 56, 48))
    d.line([(0, 82), (176, 82)], fill=(122, 98, 70), width=2)
    # Center muted-terracotta house (x: 176..312)
    d.rectangle([176, 90, 312, 214], fill=(142, 104, 86))
    d.polygon([(172, 90), (244, 60), (316, 90)], fill=(92, 48, 44))
    d.line([(176, 90), (312, 90)], fill=(114, 78, 64), width=2)
    # Right faded-cream corner house (x: 312..480)
    d.rectangle([312, 78, 480, 214], fill=(166, 152, 128))
    d.polygon([(308, 78), (398, 46), (480, 78)], fill=(100, 54, 46))
    d.line([(312, 78), (480, 78)], fill=(128, 114, 92), width=2)

    # Subtle lower plaster dado / moisture plinth along base of houses (y: 192..214)
    d.rectangle([0, 192, 176, 214], fill=(118, 98, 76))
    d.rectangle([176, 194, 312, 214], fill=(108, 82, 70))
    d.rectangle([312, 190, 480, 214], fill=(126, 116, 100))

    # Rain gutters & downpipes separating facades
    for gx in (175, 311):
        d.rectangle([gx, 84, gx + 2, 214], fill=(56, 54, 58))

    # 3 distinct street windows with dark wooden shutters (live twitching curtains drawn in JS!)
    for wx in (112, 236, 356):
        # Sill & dark interior recess
        d.rectangle([wx - 21, 112, wx + 21, 162], fill=(52, 44, 42))
        d.rectangle([wx - 17, 116, wx + 17, 158], fill=(34, 38, 46))
        # Warm faint interior lamp glow
        d.rectangle([wx - 14, 122, wx + 14, 156], fill=(64, 56, 52))
        # Wooden cross mullions
        d.rectangle([wx - 1, 116, wx + 1, 158], fill=(78, 60, 48))
        d.rectangle([wx - 17, 134, wx + 17, 136], fill=(78, 60, 48))
        # Side wooden shutters (muted forest green)
        d.rectangle([wx - 32, 114, wx - 21, 160], fill=(48, 72, 58), outline=(28, 40, 34))
        d.rectangle([wx + 21, 114, wx + 32, 160], fill=(48, 72, 58), outline=(28, 40, 34))
        for sy in range(120, 156, 6):
            d.line([(wx - 30, sy), (wx - 23, sy)], fill=(36, 54, 44))
            d.line([(wx + 23, sy), (wx + 30, sy)], fill=(36, 54, 44))
        # Stone window sill
        d.rectangle([wx - 23, 160, wx + 23, 164], fill=(178, 168, 150))

    # Front door of Bluem's house far right (x: 418..456)
    d.rectangle([416, 134, 458, 214], fill=(68, 44, 34), outline=(38, 26, 22))
    d.rectangle([422, 142, 452, 174], fill=(82, 54, 40))
    d.rectangle([422, 180, 452, 208], fill=(78, 50, 38))
    d.rectangle([446, 174, 450, 178], fill=(214, 178, 92))  # brass handle

    # Wrought-iron low garden fence segments left/mid
    for fx0, fx1 in ((12, 74), (186, 210), (266, 304)):
        d.line([(fx0, 184), (fx1, 184)], fill=(36, 38, 44), width=2)
        d.line([(fx0, 206), (fx1, 206)], fill=(36, 38, 44), width=2)
        for p in range(fx0, fx1 + 1, 6):
            d.line([(p, 178), (p, 214)], fill=(32, 34, 40))

    # Autumn linden trees with organic multi-cluster foliage tufts framing left edge & alley mid-ground
    for tx, rad in ((32, 30), (192, 20)):
        d.rectangle([tx - 4, 134, tx + 4, 216], fill=(64, 48, 38))
        for ox, oy, rr, col in (
            (-rad * 0.45, -2, rad * 0.65, (124, 78, 34)),
            (rad * 0.42, 0, rad * 0.62, (142, 92, 38)),
            (0, -rad * 0.48, rad * 0.72, (158, 102, 42)),
            (-rad * 0.25, -rad * 0.35, rad * 0.52, (186, 130, 50)),
            (rad * 0.2, -rad * 0.55, rad * 0.42, (212, 162, 68)),
        ):
            d.ellipse([tx + ox - rr, 118 + oy - rr, tx + ox + rr, 118 + oy + rr], fill=col)

    # Tiny brick chimneys & roof ridge accents
    for cx, cy in ((54, 48), (272, 58), (434, 42)):
        d.rectangle([cx, cy, cx + 10, cy + 20], fill=(92, 50, 44), outline=(58, 34, 30))
        d.rectangle([cx - 2, cy - 2, cx + 12, cy + 2], fill=(74, 40, 36))

    # Sidewalk curb & uneven cobblestone street (y: 214..270)
    d.rectangle([0, 212, W, 216], fill=(116, 108, 98))
    d.rectangle([0, 216, W, H], fill=(74, 70, 72))
    for row_y in range(218, H, 8):
        off = 6 if ((row_y // 8) % 2) else 0
        for cx in range(-8 + off, W, 16):
            tone = 66 + ((cx * 13 + row_y * 7) % 19)
            d.rectangle([cx, row_y, cx + 13, row_y + 6], fill=(tone + 8, tone + 4, tone))
            d.line([(cx, row_y), (cx + 12, row_y)], fill=(tone + 20, tone + 16, tone + 10))
    # Subtle vintage warm streetlamp on far left corner casting amber glow
    d.rectangle([62, 76, 65, 216], fill=(42, 46, 52))
    d.rectangle([58, 68, 69, 76], fill=(246, 210, 126))
    im = apply_radial_light(im, 64, 96, 86, 116, (42, 24, 4), power=1.7)
    return im.quantize(colors=46, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)


def make_tancstudio() -> Image.Image:
    """Sun-streaked Pest wooden dance studio (480x270): honey parquet, wall mirror, oak barre, granola bench."""
    im = Image.new("RGB", (W, H), (214, 198, 174))
    d = ImageDraw.Draw(im)

    # Cream plaster upper wall & soft ceiling
    d.rectangle([0, 0, W, 42], fill=(224, 214, 196))
    d.line([(0, 42), (W, 42)], fill=(176, 160, 138), width=2)
    d.rectangle([0, 42, W, 210], fill=(198, 184, 164))

    # Tall arched left windows casting morning light
    for wx in (10, 32):
        d.rectangle([wx, 54, wx + 18, 190], fill=(224, 236, 244), outline=(114, 98, 82))
        d.line([(wx, 112), (wx + 18, 112)], fill=(114, 98, 82), width=2)

    # Giant wall-to-wall cool-silver dance mirror (x: 56..424, y: 52..206)
    d.rectangle([54, 50, 426, 208], fill=(102, 110, 116))  # thin anodized frame
    d.rectangle([56, 52, 424, 206], fill=(168, 184, 192))
    # Subtle mirror panel vertical seams
    for mx in range(118, 424, 62):
        d.line([(mx, 52), (mx, 206)], fill=(122, 138, 148), width=1)
    # Soft diagonal sunlit reflection panes inside mirror
    d.polygon([(78, 52), (168, 52), (114, 206), (56, 206)], fill=(208, 222, 226))
    d.polygon([(228, 52), (288, 52), (232, 206), (172, 206)], fill=(192, 206, 212))
    # Subtle baseboard mirror reflection of floor strip
    d.rectangle([56, 196, 424, 206], fill=(142, 132, 118))

    # Horizontal oak ballet barre across mirror (y: 162)
    d.rectangle([56, 162, 424, 166], fill=(138, 92, 54))
    d.line([(56, 162), (424, 162)], fill=(178, 130, 82))
    for bx in (96, 186, 286, 386):
        d.rectangle([bx - 2, 166, bx + 2, 174], fill=(82, 86, 92))

    # Warm honey parquet wooden dance floor (y: 210..270)
    d.rectangle([0, 208, W, 211], fill=(108, 78, 48))
    for ry in range(211, H, 6):
        row_i = (ry - 211) // 6
        base_r = 166 - row_i * 3
        base_g = 122 - row_i * 3
        base_b = 76 - row_i * 2
        d.rectangle([0, ry, W, ry + 5], fill=(clamp8(base_r), clamp8(base_g), clamp8(base_b)))
        d.line([(0, ry), (W, ry)], fill=(clamp8(base_r + 12), clamp8(base_g + 10), clamp8(base_b + 6)))
        off = 14 if (row_i % 2) else 0
        for px0 in range(off, W, 38):
            d.line([(px0, ry), (px0, ry + 5)], fill=(clamp8(base_r - 18), clamp8(base_g - 16), clamp8(base_b - 12)))

    # Small wooden bench on far right (x: 426..474) holding granola bar (műzliszelet) + water bottle!
    d.rectangle([428, 198, 472, 204], fill=(122, 82, 48), outline=(72, 48, 30))
    d.rectangle([432, 204, 436, 224], fill=(86, 56, 34))
    d.rectangle([464, 204, 468, 224], fill=(86, 56, 34))
    # Wrapped granola bar & clear water bottle
    d.rectangle([436, 193, 450, 198], fill=(214, 152, 68), outline=(112, 74, 34))
    d.rectangle([439, 194, 444, 197], fill=(244, 224, 184))
    d.rectangle([456, 184, 464, 198], fill=(118, 192, 212), outline=(66, 114, 134))
    d.rectangle([458, 181, 462, 184], fill=(228, 236, 240))

    # Slanting warm sunlight wash from left windows onto floor
    im = apply_radial_light(im, 148, 214, 180, 74, (36, 26, 8), power=1.5)
    return im.quantize(colors=46, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)


def make_masik_varos() -> Image.Image:
    """Ending A (Kilépés): crisp bright autumn morning in a new city with golden chestnuts & open sky."""
    im = Image.new("RGB", (W, H), (168, 204, 228))
    d = ImageDraw.Draw(im)
    px = im.load()

    # Crisp pale morning sky gradient (Bayer dither)
    for y in range(162):
        t = y / 162.0
        for x in range(W):
            bias = ((BAYER4[y & 3][x & 3] + 0.5) / 16.0 - 0.5) * 4.5
            r = 128 + t * 88 + bias * 0.4
            g = 176 + t * 52 + bias * 0.4
            b = 216 + t * 22 + bias * 0.3
            px[x, y] = (clamp8(r), clamp8(g), clamp8(b))

    # Distant continuous pastel skyline silhouettes (prevents sky peeking at street level!)
    d.rectangle([0, 138, W, 206], fill=(176, 188, 198))
    for x0, x1, y0 in ((0, 60, 126), (140, 180, 120), (242, 326, 114), (380, 420, 124)):
        d.rectangle([x0, y0, x1, 206], fill=(166, 178, 190))

    # Soft sunlit distant pastel facades with pitched roofs
    for x0, x1, y0, col in (
        (14, 86, 110, (218, 208, 194)),
        (86, 158, 94, (206, 214, 216)),
        (158, 256, 112, (226, 210, 192)),
        (308, 400, 100, (210, 216, 208)),
        (400, 480, 106, (222, 206, 186)),
    ):
        d.rectangle([x0, y0, x1, 206], fill=col)
        d.polygon([(x0 - 3, y0), (x0 + (x1 - x0) // 2, y0 - 16), (x1 + 3, y0)], fill=(168, 120, 104))
        d.rectangle([x0, 188, x1, 206], fill=(col[0] - 18, col[1] - 18, col[2] - 18))
        for wx in range(x0 + 10, x1 - 12, 18):
            for wy in range(y0 + 16, 180, 26):
                d.rectangle([wx, wy, wx + 9, wy + 15], fill=(138, 166, 186), outline=(178, 180, 178))

    # Golden autumn chestnut trees with organic multi-cluster foliage tufts
    for tx, rad in ((144, 25), (288, 30), (424, 22)):
        d.rectangle([tx - 3, 146, tx + 3, 210], fill=(96, 74, 58))
        for ox, oy, rr, col in (
            (-rad * 0.45, -2, rad * 0.65, (164, 110, 42)),
            (rad * 0.45, 0, rad * 0.62, (184, 126, 48)),
            (0, -rad * 0.46, rad * 0.72, (206, 148, 56)),
            (-rad * 0.22, -rad * 0.35, rad * 0.52, (228, 172, 68)),
            (rad * 0.18, -rad * 0.52, rad * 0.42, (248, 206, 112)),
        ):
            d.ellipse([tx + ox - rr, 134 + oy - rr, tx + ox + rr, 134 + oy + rr], fill=col)

    # Clean bright morning sidewalk & sunlit asphalt street (open horizon!)
    d.rectangle([0, 206, W, 224], fill=(198, 194, 184))
    d.line([(0, 224), (W, 224)], fill=(154, 150, 142), width=2)
    d.rectangle([0, 226, W, H], fill=(108, 116, 126))
    # Crisp white empty parking bay lines ("Szabad hely.")
    d.line([(168, 232), (294, 232)], fill=(238, 240, 236), width=2)
    d.line([(168, 232), (168, 266)], fill=(238, 240, 236), width=2)
    d.line([(294, 232), (294, 266)], fill=(238, 240, 236), width=2)

    # Parked muted-blue compact hatchback tucked neatly along left edge
    d.rectangle([0, 212, 92, 238], fill=(74, 102, 128))
    d.polygon([(8, 212), (22, 194), (66, 194), (82, 212)], fill=(86, 116, 142))
    d.polygon([(26, 210), (30, 198), (62, 198), (72, 210)], fill=(166, 200, 218))
    d.rectangle([0, 222, 6, 231], fill=(214, 72, 74))  # taillight
    d.ellipse([16, 228, 38, 250], fill=(32, 36, 42))
    d.ellipse([22, 234, 32, 244], fill=(164, 172, 180))
    d.ellipse([66, 228, 88, 250], fill=(32, 36, 42))
    d.ellipse([72, 234, 82, 244], fill=(164, 172, 180))

    im = apply_radial_light(im, 276, 44, 180, 120, (24, 18, 6), power=1.7)
    return im.quantize(colors=46, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)


def make_feher_szoba() -> Image.Image:
    """Ending C (Csend): serene pale room, frosted window, empty nightstand with ONLY a warm ceramic tea mug."""
    im = Image.new("RGB", (W, H), (208, 214, 216))
    d = ImageDraw.Draw(im)

    # Quiet pale cool-ivory walls & soft ceiling
    d.rectangle([0, 0, W, 28], fill=(192, 198, 202))
    d.rectangle([0, 28, W, 206], fill=(212, 216, 214))
    d.line([(0, 206), (W, 206)], fill=(168, 172, 170), width=2)
    # Soft matte-grey quiet floor
    d.rectangle([0, 208, W, H], fill=(168, 172, 176))
    d.line([(0, 208), (W, 208)], fill=(142, 148, 152))

    # High frosted glass window (x: 170..310, y: 36..124) with soft rain sky outside
    d.rectangle([166, 32, 314, 128], fill=(154, 162, 166))
    d.rectangle([170, 36, 310, 124], fill=(184, 204, 216))
    d.line([(240, 36), (240, 124)], fill=(154, 162, 166), width=3)
    d.line([(170, 80), (310, 80)], fill=(154, 162, 166), width=3)
    # Subtle bright daylight shaft below window
    d.polygon([(170, 128), (310, 128), (328, 206), (154, 206)], fill=(222, 226, 224))

    # Simple pale-steel bed edge on far left (x: 16..158, y: 176..252)
    d.rectangle([14, 142, 22, 250], fill=(128, 138, 144))  # headboard post
    d.rectangle([14, 176, 158, 216], fill=(236, 238, 236), outline=(176, 182, 186))
    d.rectangle([22, 166, 68, 182], fill=(244, 244, 242), outline=(188, 192, 194))  # pillow
    d.rectangle([16, 216, 158, 244], fill=(188, 198, 204))  # folded blanket edge
    d.rectangle([14, 244, 158, 252], fill=(116, 124, 130))

    # EMPTY warm-oak nightstand (x: 168..224, y: 184..248) — ONLY ONE warm ceramic tea mug!
    d.rectangle([168, 184, 224, 246], fill=(168, 146, 122), outline=(112, 96, 78))
    d.rectangle([166, 182, 226, 187], fill=(192, 170, 144))
    d.line([(174, 214), (218, 214)], fill=(122, 104, 86))
    d.rectangle([192, 198, 200, 201], fill=(112, 96, 78))
    # Single warm cream-amber tea mug
    d.rectangle([190, 168, 204, 182], fill=(238, 228, 206), outline=(136, 120, 98))
    d.rectangle([204, 171, 208, 179], fill=(220, 208, 184))
    d.rectangle([192, 170, 202, 172], fill=(182, 126, 72))

    # Calm half-open door on right (x: 366..444) revealing quiet muted hallway light
    d.rectangle([364, 72, 446, 208], fill=(142, 148, 150))
    d.rectangle([368, 76, 442, 208], fill=(228, 222, 204))  # soft hallway glow
    d.polygon([(368, 76), (414, 82), (414, 208), (368, 208)], fill=(196, 198, 194))  # door leaf ajar
    d.rectangle([404, 142, 409, 146], fill=(138, 132, 118))

    im = apply_radial_light(im, 197, 172, 76, 62, (20, 14, 4), power=1.8)
    return im.quantize(colors=42, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)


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

    # 3. Office corridor (cool stormy slate glass + 4 ergonomic swivel chairs + foreground desks!)
    iroda_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_iroda")))
    iroda_g = grade_scene(
        iroda_raw, contrast=1.15, sat=1.06,
        shadow_tint=(-12, -4, 10), mid_mul=(0.90, 0.94, 1.00), hi_tint=(0, 4, 6), vignette=0.14,
    )
    ipx = iroda_g.load()
    for y in range(42, 214):
        for x in range(372, W):
            y_top = 74 - (x - 372) * 0.25
            y_bot = 194 + (x - 372) * 0.14
            if y < y_top or y > y_bot:
                continue
            r, g, b = ipx[x, y]
            if r + g + b > 180 and b >= r - 8:
                ipx[x, y] = (clamp8(r * 0.84 - 2), clamp8(g * 0.94 + 2), clamp8(b * 1.08 + 10))
    iroda_rgb = draw_office_chairs_bg(quantize_clean(iroda_g, 38, 4.5).convert("RGB"))
    iroda_rgb.quantize(colors=46, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).save(
        os.path.join(OUT, "iroda.png"), optimize=True
    )
    make_iroda_fg().save(os.path.join(OUT, "iroda_fg.png"), optimize=True)

    # 4. Canteen (fancier AND more oppressive executive lounge + dark veined-marble foreground table!)
    kantin_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_kantin")))
    make_kantin_fancy(kantin_raw).save(os.path.join(OUT, "kantin.png"), optimize=True)
    make_kantin_asztal().save(os.path.join(OUT, "kantin_asztal.png"), optimize=True)

    # 5. 1988 Rainy Iron Curtain border checkpoint + movable Dacia 1300 sedan!
    make_hatar_1988().save(os.path.join(OUT, "auto_taj.png"), optimize=True)
    make_dacia_1300().save(os.path.join(OUT, "dacia_1300.png"), optimize=True)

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

    # 11. Panelovi courtyard 1988 (gloomy slate-violet dusk, smoking chimneys, rocket climber)
    ovi_kint_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_ovi_kint")))
    ovi_kint_g = grade_scene(
        ovi_kint_raw, contrast=1.18, sat=1.06,
        shadow_tint=(-14, -8, 14), mid_mul=(0.86, 0.88, 0.96), hi_tint=(4, 2, 10), vignette=0.22,
    )
    ovi_kint_g = apply_radial_light(ovi_kint_g, 376, 174, 82, 72, (42, 26, -6), power=1.7)
    quantize_clean(ovi_kint_g, 42, 4.8).save(os.path.join(OUT, "ovi_kint.png"), optimize=True)

    # 12. Kisváros 1994 (warm amber corner lamp over wet cobblestones, slate-indigo twilight dusk)
    kv_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_kisvaros")))
    kv_g = grade_scene(
        kv_raw, contrast=1.18, sat=1.10,
        shadow_tint=(-14, -8, 14), mid_mul=(0.88, 0.88, 0.96), hi_tint=(10, 4, -4), vignette=0.20,
    )
    kv_g = apply_radial_light(kv_g, 68, 126, 118, 120, (46, 26, -4), power=1.6)
    quantize_clean(kv_g, 44, 4.8).save(os.path.join(OUT, "kisvaros_1994.png"), optimize=True)

    # 13. Pest dance studio (warm golden window beams vs cool silver-blue wall mirror)
    tc_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_tancstudio")))
    tc_g = grade_scene(
        tc_raw, contrast=1.14, sat=1.08,
        shadow_tint=(-8, -4, 8), mid_mul=(0.95, 0.94, 0.96), hi_tint=(8, 4, -4), vignette=0.14,
    )
    tc_g = apply_radial_light(tc_g, 116, 168, 124, 108, (28, 18, -4), power=1.6)
    quantize_clean(tc_g, 44, 4.8).save(os.path.join(OUT, "tancstudio.png"), optimize=True)

    # 14. Ending A: Másik város (crisp calm autumn morning, golden chestnuts, empty parking bay)
    mv_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_masik_varos")))
    mv_g = grade_scene(
        mv_raw, contrast=1.12, sat=1.10,
        shadow_tint=(-6, -2, 6), mid_mul=(0.98, 0.99, 1.00), hi_tint=(8, 5, -2), vignette=0.08,
    )
    quantize_clean(mv_g, 44, 4.5).save(os.path.join(OUT, "masik_varos.png"), optimize=True)

    # 15. Ending C: Fehér szoba (serene cool-ivory daylight, single steaming tea mug)
    fs_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_feher_szoba")))
    fs_g = grade_scene(
        fs_raw, contrast=1.10, sat=0.98,
        shadow_tint=(-6, -4, 4), mid_mul=(0.96, 0.97, 0.98), hi_tint=(4, 2, -2), vignette=0.10,
    )
    fs_g = apply_radial_light(fs_g, 174, 170, 82, 68, (24, 16, -2), power=1.7)
    quantize_clean(fs_g, 40, 4.4).save(os.path.join(OUT, "feher_szoba.png"), optimize=True)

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
