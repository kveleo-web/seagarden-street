#!/usr/bin/env python3
"""Pixelize Sea Garden raw 16:9 base plates into crisp 480x270 indexed PNGs.

Also produces:
  - title_street.png (dusk-deepened street for title screen)
  - lakas_este.png (lamp-warm evening variant for Path 3 home scene)
  - utca_plaza_fg.png (RGBA storefront frame/glass mullions mask)
  - utca_flida_echo.png (RGBA 1988 FLIDA reflection strip for morning flicker)
  - kantin_asztal.png (RGBA foreground table, tray, water glass & cucumber bowl)
  - lift.png (programmatically pixel-drawn cramped Monday elevator)
  - ref_uborka.png, ref_tavacska.png, ref_szelvedo.png (48-color runtime copies of Virag's art)

Usage: python3 tools/pixelize_scenes.py <raw_dir>
"""
from __future__ import annotations

import glob
import os
import sys
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

W, H = 480, 270
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "art", "scenes")
REF = os.path.join(ROOT, "art", "referencia")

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
            # Estimate local contrast with left/up neighbor to avoid dithering crisp edges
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


def quantize_clean(im: Image.Image, colors: int = 34, dither_strength: float = 5.5) -> Image.Image:
    pre = ordered_dither_pre(im, dither_strength) if dither_strength > 0 else im
    pal = im.quantize(colors=colors, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    return pre.quantize(palette=pal, dither=Image.Dither.NONE)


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


def tint_rgb(im: Image.Image, mul: tuple[float, float, float], add: tuple[float, float, float] = (0, 0, 0)) -> Image.Image:
    px = im.convert("RGB")
    data = px.getdata()
    out = [
        (
            max(0, min(255, int(r * mul[0] + add[0]))),
            max(0, min(255, int(g * mul[1] + add[1]))),
            max(0, min(255, int(b * mul[2] + add[2]))),
        )
        for (r, g, b) in data
    ]
    res = Image.new("RGB", px.size)
    res.putdata(out)
    return res


def warm_lamp_variant(im: Image.Image) -> Image.Image:
    """Create evening lamp-lit Pest apartment from base plate with smooth warm falloff."""
    rgb = im.convert("RGB")
    px = rgb.load()
    lx, ly = 320, 156
    for y in range(H):
        for x in range(W):
            r, g, b = px[x, y]
            dx = (x - lx) / 148.0
            dy = (y - ly) / 116.0
            dist = (dx * dx + dy * dy) ** 0.5
            glow = max(0.0, 1.0 - dist) ** 1.65
            in_win = 147 <= x <= 223 and 56 <= y <= 176
            if in_win:
                nr = r * 0.34 + 8
                ng = g * 0.42 + 14
                nb = b * 0.66 + 26
            else:
                # Smooth warm falloff; preserve brightest lamp shade pixels naturally
                lum = (r + g + b) / 3.0
                if dist < 0.20 and lum > 165:
                    nr, ng, nb = min(255, r * 1.02 + 8), min(255, g * 0.98 + 4), max(0, b * 0.80)
                else:
                    lum_m = 0.54 + glow * 0.50
                    nr = r * lum_m + glow * 28
                    ng = g * (0.50 + glow * 0.42) + glow * 14
                    nb = b * (0.62 + glow * 0.14) + 6
            px[x, y] = (
                max(0, min(255, int(nr))),
                max(0, min(255, int(ng))),
                max(0, min(255, int(nb))),
            )
    return rgb


def make_utca_fg(utca_rgb: Image.Image) -> Image.Image:
    """Storefront mullions/outer walls mask so Bluem walks INSIDE behind the glass."""
    fg = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = utca_rgb.load()
    fpx = fg.load()
    # BOMIDO storefront interior glass opening sits roughly x: 168..311, y: 141..224
    # Copy top fascia + side pillars + door frame mullions slightly translucent on glass edges
    for y in range(118, 228):
        for x in range(158, 322):
            inside_opening = 171 <= x <= 308 and 144 <= y <= 221
            if not inside_opening:
                r, g, b = px[x, y]
                fpx[x, y] = (r, g, b, 255)
    # Keep dark vertical mullion bars separating door & display windows crisp
    draw = ImageDraw.Draw(fg)
    for mx in (221, 258):
        for y in range(143, 223):
            r, g, b = px[mx, y]
            draw.line([(mx, y), (mx + 1, y)], fill=(36, 40, 48, 240))
    # Subtle glass specular reflection tint across window panes (skip doorway x 223..256)
    for y in range(145, 220):
        for x in range(172, 308):
            if 223 <= x <= 256:
                continue
            if (x + y) % 19 in (0, 1) and ((x & 1) == (y & 1)):
                fpx[x, y] = (176, 194, 200, 38)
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
            # Cool misty teal-sepia wash, slightly faded at bottom
            tr = int(r * 0.72 + 34)
            tg = int(g * 0.80 + 44)
            tb = int(b * 0.82 + 48)
            a = 170 if y < 62 else int(170 * (78 - y) / 16)
            epx[x, y] = (min(255, tr), min(255, tg), min(255, tb), a)
    return echo


def make_kantin_asztal() -> Image.Image:
    """Crisp 480x270 RGBA foreground canteen table + tray + water glass + green cucumber salad."""
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Table spans x: 132..348, top edge y: 204, front apron y: 230..240, legs down to 270
    # Soft floor shadow under table
    d.rectangle([144, 260, 336, 269], fill=(20, 26, 30, 120))
    # Legs (muted dark steel)
    for lx in (150, 322):
        d.rectangle([lx, 232, lx + 7, 269], fill=(32, 38, 42, 255))
        d.rectangle([lx + 1, 232, lx + 2, 268], fill=(48, 56, 60, 255))
    # Table surface (trapezoid front perspective, flat and minimal)
    poly = [(146, 204), (334, 204), (348, 231), (132, 231)]
    d.polygon(poly, fill=(68, 76, 76, 255))
    # Subtle bright backlit window strip across table (matches vizfeny shader area)
    light_poly = [(186, 204), (254, 204), (266, 231), (174, 231)]
    d.polygon(light_poly, fill=(104, 118, 116, 255))
    # Table top rim highlight & front apron
    d.line([(146, 204), (334, 204)], fill=(122, 134, 130, 255))
    d.rectangle([132, 231, 348, 239], fill=(42, 48, 50, 255))
    d.line([(132, 231), (348, 231)], fill=(86, 96, 94, 255))
    d.line([(132, 239), (348, 239)], fill=(26, 30, 34, 255))

    # Muted terracotta-slate canteen tray on left-center (echo of Virag's reference!)
    tpoly = [(194, 211), (262, 211), (268, 226), (188, 226)]
    d.polygon(tpoly, fill=(116, 72, 58, 255))
    d.line([(194, 211), (262, 211)], fill=(144, 92, 74, 255))
    d.rectangle([188, 226, 268, 228], fill=(78, 46, 38, 255))

    # Cream-yellow bowl holding THE single vivid green accent: cucumber salad!
    bx, by = 224, 214
    d.ellipse([bx - 13, by - 4, bx + 13, by + 9], fill=(208, 198, 148, 255), outline=(66, 60, 48, 255))
    # Salad mound inside bowl (crisp cucumber greens + hint of pink radish)
    d.ellipse([bx - 10, by - 4, bx + 10, by + 4], fill=(112, 178, 86, 255))
    d.ellipse([bx - 8, by - 3, bx - 1, by + 2], fill=(156, 206, 108, 255))
    d.ellipse([bx + 0, by - 3, bx + 7, by + 2], fill=(142, 196, 98, 255))
    d.rectangle([bx - 4, by - 1, bx - 1, by + 1], fill=(224, 152, 152, 255))  # tiny radish hint
    d.rectangle([bx + 4, by - 2, bx + 5, by - 1], fill=(80, 128, 56, 255))    # dill speck
    d.rectangle([bx - 6, by + 0, bx - 5, by + 1], fill=(238, 232, 208, 255))  # highlight

    # Glass of water (right of tray — anchor for vizfeny water caustics!)
    gx, gy = 276, 206
    d.rectangle([gx, gy, gx + 8, gy + 14], fill=(154, 194, 192, 205), outline=(64, 86, 90, 255))
    d.rectangle([gx + 1, gy + 5, gx + 7, gy + 13], fill=(112, 174, 174, 225))
    d.line([(gx + 1, gy + 5), (gx + 7, gy + 5)], fill=(214, 238, 234, 255))
    d.line([(gx + 2, gy + 2), (gx + 2, gy + 11)], fill=(228, 244, 242, 220))

    # Small metal fork beside bowl
    d.line([(245, 222), (259, 217)], fill=(176, 186, 186, 255))
    d.rectangle([244, 221, 246, 223], fill=(140, 150, 150, 255))

    return im


def make_lift() -> Image.Image:
    """Programmatically pixel-drawn cramped overcast corporate elevator (480x270)."""
    im = Image.new("RGB", (W, H), (18, 22, 26))
    d = ImageDraw.Draw(im)

    # Outer dark shaft framing (tight enough to feel intimate, not empty)
    box_l, box_r, box_t, box_b = 88, 392, 12, 258
    d.rectangle([box_l, box_t, box_r, box_b], fill=(56, 64, 68))

    # Ceiling panel with dim pale-greenish fluorescent strip
    d.polygon([(box_l, box_t), (box_r, box_t), (box_r - 24, 38), (box_l + 24, 38)], fill=(68, 76, 78))
    d.rectangle([176, 20, 304, 28], fill=(176, 198, 186))
    d.rectangle([184, 22, 296, 26], fill=(214, 228, 216))

    # Back wall vertical brushed steel panels
    back_l, back_r, back_t, back_b = box_l + 24, box_r - 24, 38, 218
    pw = (back_r - back_l) // 4
    for i in range(4):
        px0 = back_l + i * pw
        px1 = px0 + pw - 2
        d.rectangle([px0, back_t, px1, back_b], fill=(84, 94, 96) if i in (1, 2) else (68, 78, 82))
        d.line([(px0, back_t), (px0, back_b)], fill=(102, 112, 112))
    # Subtle closed steel door seam right behind commuters
    d.rectangle([190, 44, 290, 218], fill=(96, 106, 108), outline=(44, 52, 56))
    d.line([(240, 44), (240, 218)], fill=(38, 44, 48), width=2)
    # Warm-amber floor indicator box above doors
    d.rectangle([226, 33, 254, 41], fill=(26, 32, 34))
    d.rectangle([235, 35, 239, 39], fill=(212, 170, 98))
    d.rectangle([243, 35, 245, 39], fill=(212, 170, 98))

    # Handrail along back wall (muted contrast so it recedes cleanly)
    d.rectangle([back_l + 4, 152, back_r - 4, 156], fill=(88, 98, 100))
    d.line([(back_l + 4, 152), (back_r - 4, 152)], fill=(108, 118, 120))

    # Side walls perspective shading
    d.polygon([(box_l, box_t), (back_l, back_t), (back_l, back_b), (box_l, box_b)], fill=(44, 52, 56))
    d.polygon([(box_r, box_t), (back_r, back_t), (back_r, back_b), (box_r, box_b)], fill=(44, 52, 56))

    # Right panel floor buttons (muted dots)
    d.rectangle([372, 116, 386, 182], fill=(32, 38, 42))
    for i in range(6):
        by = 123 + i * 9
        c = (216, 176, 102) if i == 2 else (94, 104, 106)
        d.rectangle([377, by, 381, by + 4], fill=c)

    # Dark scuffed elevator floor
    d.polygon([(back_l, back_b), (back_r, back_b), (box_r, box_b), (box_l, box_b)], fill=(36, 42, 46))
    for y in range(back_b + 5, box_b, 9):
        for x in range(box_l + 24, box_r - 24, 14):
            if (x + y) % 28 == 0:
                d.line([(x, y), (x + 6, y)], fill=(50, 56, 60))

    # Stepped vertical lighting gradient on steel back wall (Bayer-dithered)
    px = im.load()
    for y in range(38, 218):
        t = (y - 38) / 180.0
        for x in range(back_l, back_r):
            r, g, b = px[x, y]
            bias = (BAYER4[y & 3][x & 3] / 16.0 - 0.5) * 7.0
            sh = 1.12 - t * 0.34
            px[x, y] = (
                max(0, min(255, int(r * sh + bias))),
                max(0, min(255, int(g * sh + bias))),
                max(0, min(255, int(b * sh + bias))),
            )

    def draw_sil(cx: int, feet_y: int, bw: int, h: int, color, rim, lunchbox: bool = False):
        hw = max(9, bw // 3 + 1)
        hh = hw + 2
        # Soft shoulder coat silhouette + merged neck & head
        head_top = feet_y - h
        d.ellipse([cx - hw // 2, head_top, cx + hw // 2, head_top + hh], fill=color)
        d.rectangle([cx - 3, head_top + hh - 2, cx + 3, head_top + hh + 3], fill=color)
        bt = head_top + hh + 2
        d.rounded_rectangle([cx - bw // 2, bt, cx + bw // 2, feet_y - 28], radius=5, fill=color)
        d.line([(cx - bw // 2 + 4, bt), (cx + bw // 2 - 4, bt)], fill=rim)
        d.rectangle([cx - bw // 2 + 2, bt + 10, cx - bw // 2 + 6, feet_y - 24], fill=color)
        d.rectangle([cx - bw // 3, feet_y - 30, cx - 2, feet_y], fill=color)
        d.rectangle([cx + 2, feet_y - 30, cx + bw // 3, feet_y], fill=color)
        # Shoes
        d.rectangle([cx - bw // 3 - 1, feet_y - 3, cx - 2, feet_y], fill=(20, 22, 26))
        d.rectangle([cx + 2, feet_y - 3, cx + bw // 3 + 1, feet_y], fill=(20, 22, 26))
        if lunchbox:
            # Small warm breaded-pork lunchbox accent carried subtly!
            lx, ly = cx - bw // 2 - 2, feet_y - 44
            d.rectangle([lx - 8, ly - 5, lx + 8, ly + 5], fill=(196, 162, 92), outline=(42, 34, 24))
            d.rectangle([lx - 7, ly - 2, lx + 7, ly + 1], fill=(224, 198, 128))
            d.rectangle([lx - 7, ly + 3, lx + 7, ly + 5], fill=(142, 110, 58))
            # Faint lid rim highlight
            d.line([(lx - 7, ly - 4), (lx + 7, ly - 4)], fill=(238, 222, 174))

    draw_sil(162, 234, 20, 66, (30, 36, 44), (66, 74, 78))
    draw_sil(202, 230, 18, 61, (36, 42, 50), (72, 80, 84))
    draw_sil(282, 231, 19, 63, (34, 40, 48), (70, 78, 82))
    draw_sil(322, 235, 21, 68, (26, 32, 40), (62, 70, 74), lunchbox=True)

    # Outer steel door frame
    d.rectangle([box_l - 4, box_t - 4, box_r + 4, box_b + 4], outline=(24, 28, 32), width=4)
    return im.quantize(colors=32, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)


def main():
    if len(sys.argv) < 2:
        raise SystemExit("Usage: python3 tools/pixelize_scenes.py <raw_dir>")
    raw_dir = sys.argv[1]
    os.makedirs(OUT, exist_ok=True)

    # 1. Apartment (morning + lamp-warm evening variant)
    lakas_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_lakas")))
    lakas_q = quantize_clean(lakas_raw, 34, 4.5)
    lakas_q.save(os.path.join(OUT, "lakas.png"), optimize=True)
    lakas_este = quantize_clean(warm_lamp_variant(lakas_raw), 40, 6.5)
    lakas_este.save(os.path.join(OUT, "lakas_este.png"), optimize=True)

    # 2. Utca / BOMIDO storefront + title screen + FG glass mask
    utca_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_utca")))
    utca_rgb = utca_raw.copy()
    draw_u = ImageDraw.Draw(utca_rgb)
    # Draw crisp muted gold-ivory "BOMIDO" sign centered on dark fascia bar (y ~ 129)
    draw_sign_text(draw_u, "BOMIDO", 240, 130, (226, 212, 174), shadow=(22, 24, 30), spacing=2, scale=1)
    utca_q = quantize_clean(utca_rgb, 36, 4.5)
    utca_q.save(os.path.join(OUT, "utca_plaza.png"), optimize=True)
    make_utca_fg(utca_q.convert("RGB")).save(os.path.join(OUT, "utca_plaza_fg.png"), optimize=True)

    # Title screen: deeper moody blue dusk outside, while keeping the BOMIDO window warmly lit
    title_rgb = tint_rgb(utca_rgb, (0.64, 0.72, 0.86), (-4, 2, 12))
    tpx = title_rgb.load()
    upx = utca_rgb.load()
    for y in range(124, 226):
        for x in range(170, 310):
            r, g, b = upx[x, y]
            tpx[x, y] = (
                min(255, int(r * 0.90)),
                min(255, int(g * 0.86)),
                min(255, int(b * 0.80)),
            )
    quantize_clean(title_rgb, 36, 5.0).save(os.path.join(OUT, "title_street.png"), optimize=True)

    # 3. Office corridor
    iroda_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_iroda")))
    quantize_clean(iroda_raw, 34, 4.5).save(os.path.join(OUT, "iroda.png"), optimize=True)

    # 4. Canteen + foreground table overlay
    kantin_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_kantin")))
    quantize_clean(kantin_raw, 30, 4.5).save(os.path.join(OUT, "kantin.png"), optimize=True)
    make_kantin_asztal().save(os.path.join(OUT, "kantin_asztal.png"), optimize=True)

    # 5. Highway sedan (dampen tiny bright eye pixels inside car window)
    auto_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_auto")))
    apx = auto_raw.load()
    for y in range(152, 184):
        for x in range(195, 270):
            r, g, b = apx[x, y]
            # Suppress unnaturally bright orange dots inside dark glass
            if r > 155 and g > 85 and b < 85:
                apx[x, y] = (int(r * 0.42), int(g * 0.45), int(b * 0.6 + 18))
    quantize_clean(auto_raw, 36, 4.5).save(os.path.join(OUT, "auto_taj.png"), optimize=True)

    # 6. FLIDA 1988 drugstore + echo reflection strip
    flida_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_flida")))
    draw_f = ImageDraw.Draw(flida_raw)
    # Subtle retro cream/dusty-mauve header plaque above shelves
    draw_f.rectangle([196, 62, 260, 76], fill=(64, 72, 74), outline=(176, 166, 148))
    draw_sign_text(draw_f, "FLIDA", 228, 69, (228, 214, 188), shadow=(36, 40, 42), spacing=2, scale=1)
    flida_q = quantize_clean(flida_raw, 36, 4.5)
    flida_q.save(os.path.join(OUT, "flida.png"), optimize=True)
    make_flida_echo(flida_q.convert("RGB")).save(os.path.join(OUT, "utca_flida_echo.png"), optimize=True)

    # 7. Kindergarten 1988
    ovi_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_ovi")))
    quantize_clean(ovi_raw, 34, 4.5).save(os.path.join(OUT, "ovi.png"), optimize=True)

    # 8. Kitchen 1988 + crisp green cucumber salad bowl stamped cleanly onto quantized RGB
    konyha_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_konyha")))
    konyha_rgb = quantize_clean(konyha_raw, 32, 4.5).convert("RGB")
    draw_k = ImageDraw.Draw(konyha_rgb)
    kbx, kby = 388, 171
    draw_k.ellipse([kbx - 11, kby - 3, kbx + 11, kby + 5], fill=(208, 196, 148), outline=(74, 62, 46))
    draw_k.ellipse([kbx - 8, kby - 3, kbx + 8, kby + 2], fill=(96, 168, 72))
    draw_k.ellipse([kbx - 5, kby - 2, kbx + 4, kby + 1], fill=(148, 206, 98))
    draw_k.rectangle([kbx + 2, kby - 1, kbx + 5, kby + 0], fill=(224, 138, 138))
    konyha_rgb.quantize(colors=36, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).save(
        os.path.join(OUT, "konyha.png"), optimize=True
    )

    # 9. Programmatic moody elevator
    make_lift().save(os.path.join(OUT, "lift.png"), optimize=True)

    # 10. Badacsony 1987 intermezzo
    bada_raw = fit_480x270(Image.open(find_raw(raw_dir, "scene_badacsony")))
    quantize_clean(bada_raw, 36, 4.5).save(os.path.join(OUT, "badacsony.png"), optimize=True)

    # 11. Runtime quantized copies of Virag's 3 reference transition close-ups (48 colors, preserving art!)
    ref_map = [
        ("2026-12-23-uborka.png", "ref_uborka.png"),
        ("2026-12-24-tavacska-2.png", "ref_tavacska.png"),
        ("2026-12-24-szelvedo-2.png", "ref_szelvedo.png"),
    ]
    for src_name, dst_name in ref_map:
        im = Image.open(os.path.join(REF, src_name)).convert("RGB")
        if im.size != (W, H):
            im = im.resize((W, H), Image.Resampling.NEAREST)
        q = im.quantize(colors=48, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
        q.save(os.path.join(OUT, dst_name), optimize=True)

    # Print summary sizes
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
