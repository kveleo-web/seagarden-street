#!/usr/bin/env python3
"""Extract sweet-spot chunky indie pixel-art sprite sheets with organic 6-frame walks,
secondary motion (coat/hair trail, pigtail bounce), quiet eye blinks, and vivid accents.

Target detail level: squarely between primitive blocks and hi-res raw plates:
  - Adults:      36x64 frame (55-59 px visual height), ~13 crisp muted colors, NO dither
  - Children:    28x44 frame (35-37 px visual height), ~13 crisp muted colors, NO dither
  - Seated meal: 36x38 frame (flush bottom edge behind canteen table)

Usage: python3 tools/extract_sprites.py <raw_dir>
"""
from __future__ import annotations

import glob
import os
import sys
from collections import deque
from PIL import Image, ImageDraw, ImageEnhance

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "art", "sprites")


def find_raw(raw_dir: str, prefix: str) -> str:
    hits = sorted(glob.glob(os.path.join(raw_dir, f"{prefix}_*.jpg")))
    if not hits:
        hits = sorted(glob.glob(os.path.join(raw_dir, f"{prefix}.png")))
    if not hits:
        raise FileNotFoundError(f"Missing {prefix} in {raw_dir}")
    return hits[-1]


def is_magenta(r: int, g: int, b: int, strict: bool = False) -> bool:
    if strict:
        return r > 175 and b > 175 and g < 95
    return r > 135 and b > 135 and g < min(r, b) - 34


def chroma_key_and_despill(im: Image.Image) -> Image.Image:
    """Border flood-fill magenta removal + interior loop cleanup + 2-pass edge despill."""
    rgba = im.convert("RGBA")
    w, h = rgba.size
    px = rgba.load()

    visited = [[False] * w for _ in range(h)]
    q = deque()
    for x in range(w):
        for y in (0, h - 1):
            r, g, b, _ = px[x, y]
            if is_magenta(r, g, b):
                visited[y][x] = True
                q.append((x, y))
    for y in range(h):
        for x in (0, w - 1):
            if not visited[y][x]:
                r, g, b, _ = px[x, y]
                if is_magenta(r, g, b):
                    visited[y][x] = True
                    q.append((x, y))

    while q:
        cx, cy = q.popleft()
        px[cx, cy] = (0, 0, 0, 0)
        for nx, ny in ((cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)):
            if 0 <= nx < w and 0 <= ny < h and not visited[ny][nx]:
                r, g, b, _ = px[nx, ny]
                if is_magenta(r, g, b):
                    visited[ny][nx] = True
                    q.append((nx, ny))

    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a > 0 and is_magenta(r, g, b, strict=True):
                px[x, y] = (0, 0, 0, 0)

    for _ in range(2):
        updates = []
        for y in range(h):
            for x in range(w):
                r, g, b, a = px[x, y]
                if a == 0:
                    continue
                adj_trans = False
                for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                    if nx < 0 or nx >= w or ny < 0 or ny >= h or px[nx, ny][3] == 0:
                        adj_trans = True
                        break
                if adj_trans and r > g + 22 and b > g + 22:
                    if r > 150 and b > 140 and g < 110:
                        updates.append((x, y, (0, 0, 0, 0)))
                    else:
                        ng = g
                        nr = min(r, ng + 14)
                        nb = min(b, ng + 18)
                        updates.append((x, y, (int(nr * 0.65), int(ng * 0.65), int(nb * 0.72), 255)))
        for x, y, col in updates:
            px[x, y] = col

    return rgba


def split_horizontal_sprites(rgba: Image.Image, expected: int) -> list[Image.Image]:
    w, h = rgba.size
    px = rgba.load()
    col_has = [any(px[x, y][3] > 0 for y in range(h)) for x in range(w)]
    spans = []
    in_s = False
    start = 0
    for x, val in enumerate(col_has):
        if val and not in_s:
            in_s = True
            start = x
        elif not val and in_s:
            in_s = False
            if x - start > 18:
                spans.append((start, x))
    if in_s and w - start > 18:
        spans.append((start, w))

    while len(spans) > expected:
        gaps = [(spans[i + 1][0] - spans[i][1], i) for i in range(len(spans) - 1)]
        _, idx = min(gaps)
        spans[idx : idx + 2] = [(spans[idx][0], spans[idx + 1][1])]

    if len(spans) != expected:
        raise AssertionError(f"Expected {expected} sprites, found {len(spans)}: {spans}")

    crops = []
    for x0, x1 in spans:
        sub = rgba.crop((x0, 0, x1, h))
        bbox = sub.getbbox()
        if bbox:
            sub = sub.crop(bbox)
        crops.append(sub)
    return crops


def clean_specks_and_outline(im: Image.Image, min_size: int = 14) -> Image.Image:
    w, h = im.size
    px = im.load()
    vis = [[False] * w for _ in range(h)]
    keep = []
    for y in range(h):
        for x in range(w):
            if px[x, y][3] > 0 and not vis[y][x]:
                q = deque([(x, y)])
                vis[y][x] = True
                pts = []
                while q:
                    cx, cy = q.popleft()
                    pts.append((cx, cy))
                    for dy in (-1, 0, 1):
                        for dx in (-1, 0, 1):
                            if dx == 0 and dy == 0:
                                continue
                            nx, ny = cx + dx, cy + dy
                            if 0 <= nx < w and 0 <= ny < h and not vis[ny][nx] and px[nx, ny][3] > 0:
                                vis[ny][nx] = True
                                q.append((nx, ny))
                if len(pts) >= min_size:
                    keep.append(pts)
    out = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    opx = out.load()
    for pts in keep:
        for x, y in pts:
            opx[x, y] = px[x, y]
    return out


def sweetspot_pixelize(
    crop: Image.Image,
    fw: int,
    fh: int,
    target_h: int,
    foot_y: int,
    colors: int = 13,
    sat: float = 0.88,
    val: float = 0.92,
    align_bottom: bool = True,
    center_x_offset: int = 0,
    no_magenta_leak: bool = True,
) -> Image.Image:
    cw, ch = crop.size
    scale = target_h / ch
    nw = max(4, min(fw - 2, int(round(cw * scale))))
    nh = max(4, min(fh - 2, int(round(ch * scale))))

    src = crop.convert("RGBA")
    alpha = src.getchannel("A")
    rgb = Image.new("RGB", src.size, (36, 40, 48))
    rgb.paste(src, mask=alpha)

    rgb_small = rgb.resize((nw, nh), Image.Resampling.BOX)
    a_small = alpha.resize((nw, nh), Image.Resampling.BOX)
    rgb_small = ImageEnhance.Color(rgb_small).enhance(sat)
    rgb_small = ImageEnhance.Brightness(rgb_small).enhance(val)

    a_px = a_small.load()
    rgb_px = rgb_small.load()
    pal_img = Image.new("RGB", (nw, nh), (28, 26, 36))
    p_px = pal_img.load()
    for y in range(nh):
        for x in range(nw):
            if a_px[x, y] >= 120:
                r, g, b = rgb_px[x, y]
                if no_magenta_leak and r > g + 26 and b > g + 26:
                    r, g, b = int(g * 0.9 + 18), int(g * 0.9 + 18), int(g * 0.95 + 22)
                p_px[x, y] = (r, g, b)

    q = pal_img.quantize(colors=colors, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB")
    q_px = q.load()

    frame = Image.new("RGBA", (fw, fh), (0, 0, 0, 0))
    fpx = frame.load()
    ox = (fw - nw) // 2 + center_x_offset
    oy = (foot_y - nh + 1) if align_bottom else (fh - nh)
    for y in range(nh):
        for x in range(nw):
            if a_px[x, y] >= 120:
                tx, ty = ox + x, oy + y
                if 0 <= tx < fw and 0 <= ty < fh:
                    r, g, b = q_px[x, y]
                    fpx[tx, ty] = (r, g, b, 255)

    return clean_specks_and_outline(frame, min_size=14)


def shift_region(im: Image.Image, box: tuple[int, int, int, int], dx: int, dy: int) -> Image.Image:
    """Shift opaque pixels inside box by (dx, dy) cleanly without leaving holes disconnected."""
    fw, fh = im.size
    x0, y0, x1, y1 = box
    out = im.copy()
    spx = im.load()
    opx = out.load()
    # Copy region points & clear source
    pts = []
    for y in range(max(0, y0), min(fh, y1)):
        for x in range(max(0, x0), min(fw, x1)):
            if spx[x, y][3] > 0:
                pts.append((x, y, spx[x, y]))
                opx[x, y] = (0, 0, 0, 0)
    # Paint shifted points
    for x, y, col in pts:
        tx, ty = x + dx, y + dy
        if 0 <= tx < fw and 0 <= ty < fh:
            opx[tx, ty] = col
    return clean_specks_and_outline(out, min_size=12)


def breath_frame(base: Image.Image, split_y: int, hair_lag_box: tuple[int, int, int, int] | None = None) -> Image.Image:
    """Shift upper torso/head down 1px gently while locking feet & legs solidly."""
    fw, fh = base.size
    out = Image.new("RGBA", (fw, fh), (0, 0, 0, 0))
    bpx = base.load()
    opx = out.load()
    for y in range(split_y, fh):
        for x in range(fw):
            opx[x, y] = bpx[x, y]
    for y in range(split_y - 1, -1, -1):
        for x in range(fw):
            if bpx[x, y][3] > 0 and y + 1 < fh:
                opx[x, y + 1] = bpx[x, y]
    for x in range(fw):
        if opx[x, split_y][3] == 0 and split_y > 0 and split_y + 1 < fh:
            if opx[x, split_y - 1][3] > 0 and opx[x, split_y + 1][3] > 0:
                opx[x, split_y] = opx[x, split_y - 1]
    if hair_lag_box:
        out = shift_region(out, hair_lag_box, -1, 0)
        # Re-fill 1px vertical seam if hair tip pulled away from head
        x0, y0, x1, y1 = hair_lag_box
        opx = out.load()
        for y in range(max(0, y0), min(fh, y1)):
            rx = min(fw - 1, x1)
            if rx > 0 and opx[rx - 1, y][3] == 0 and opx[rx, y][3] > 0 and rx - 2 >= 0 and opx[rx - 2, y][3] > 0:
                opx[rx - 1, y] = opx[rx - 2, y]
    return clean_specks_and_outline(out, min_size=14)


def down_frame(
    base: Image.Image,
    split_y: int,
    trail_x: int = -1,
    lag_box: tuple[int, int, int, int] | None = None,
) -> Image.Image:
    """Walk weight-absorption down frame: upper body sinks 1px; optional coat/hair trail."""
    out = breath_frame(base, split_y)
    if lag_box:
        fw, fh = out.size
        x0, y0, x1, y1 = lag_box
        bpx = out.load()
        pts = []
        for y in range(max(0, y0), min(fh, y1)):
            for x in range(max(0, x0), min(fw, x1)):
                if bpx[x, y][3] > 0:
                    # Preserve silhouette thickness by painting trail pixel behind edge
                    tx = x + trail_x
                    if 0 <= tx < fw and bpx[tx, y][3] == 0:
                        pts.append((tx, y, bpx[x, y]))
        for tx, y, col in pts:
            bpx[tx, y] = col
    return clean_specks_and_outline(out, min_size=14)


def bob_up_frame(base: Image.Image) -> Image.Image:
    """Gentle 1px upward passing-frame bounce for walk cycles."""
    fw, fh = base.size
    out = Image.new("RGBA", (fw, fh), (0, 0, 0, 0))
    out.paste(base.crop((0, 1, fw, fh)), (0, 0))
    return out


def hair_lift_frame(base: Image.Image, hair_box: tuple[int, int, int, int]) -> Image.Image:
    """Subtle 1px hair-tip bounce on passing-up stride frame."""
    out = base.copy()
    fw, fh = out.size
    x0, y0, x1, y1 = hair_box
    px = out.load()
    pts = []
    for y in range(max(1, y0), min(fh, y1)):
        for x in range(max(0, x0), min(fw, x1)):
            r, g, b, a = px[x, y]
            # Warm copper-auburn hair tip pixels
            if a > 0 and r > b + 22 and r > 70 and px[x, y - 1][3] == 0:
                pts.append((x, y - 1, (r, g, b, 255)))
    for x, y, col in pts:
        px[x, y] = col
    return clean_specks_and_outline(out, min_size=14)


def pigtail_shift(frame: Image.Image, dy: int) -> Image.Image:
    """Shift child Bluem's left-side blonde pigtail + red ribbon out-of-phase vertically."""
    out = frame.copy()
    fw, fh = out.size
    px = out.load()
    # Collect pigtail/ribbon pixels on left side of head (x: 0..10, y: 8..22)
    pts = []
    for y in range(8, min(fh, 22)):
        for x in range(0, min(fw, 11)):
            r, g, b, a = px[x, y]
            if a > 0:
                pts.append((x, y, (r, g, b, a)))
                px[x, y] = (0, 0, 0, 0)
    # Paint shifted pigtail (keep connected to temple edge x==10)
    for x, y, col in pts:
        ty = y + dy
        if 0 <= ty < fh:
            px[x, ty] = col
        # If pulling away from head on x==10, add tiny connector pixel
        if x == 10 and 0 <= y < fh and px[x, y][3] == 0:
            px[x, y] = col
    return clean_specks_and_outline(out, min_size=12)


def blink_frame(base: Image.Image, eye_box: tuple[int, int, int, int]) -> Image.Image:
    """Replace dark eye pixel(s) in eye_box with nearby skin-shadow tone for a quiet blink."""
    out = base.copy()
    fw, fh = out.size
    px = out.load()
    x0, y0, x1, y1 = eye_box
    # Compute median-ish skin sample from eye_box
    skins = []
    for y in range(max(0, y0), min(fh, y1)):
        for x in range(max(0, x0), min(fw, x1)):
            r, g, b, a = px[x, y]
            if a > 0 and r > 125 and g > 85 and b > 60 and (r - b) > 15:
                skins.append((r, g, b))
    if not skins:
        return out
    skins.sort(key=lambda c: c[0] + c[1] + c[2])
    sr, sg, sb = skins[len(skins) // 2]
    lid_col = (max(0, int(sr * 0.72)), max(0, int(sg * 0.68)), max(0, int(sb * 0.68)), 255)
    # Find darkest eye pixel(s) surrounded closely by skin (not dark hair border)
    hits = []
    for y in range(max(1, y0), min(fh - 1, y1)):
        for x in range(max(1, x0), min(fw - 1, x1)):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            lum = r + g + b
            if lum < 245:
                adj_skin = 0
                for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                    nr, ng, nb, na = px[nx, ny]
                    if na > 0 and nr > 125 and ng > 85 and (nr - nb) > 14:
                        adj_skin += 1
                if adj_skin >= 2:
                    hits.append((x, y))
    for x, y in hits:
        px[x, y] = lid_col
    # If eye wasn't darker than threshold (e.g. heavily quantized), place subtle 1px lash lid on brightest inner eye face row
    if not hits:
        mid_y = (y0 + y1) // 2
        for x in range(x0 + 2, x1 - 1):
            if x < fw and mid_y < fh:
                r, g, b, a = px[x, mid_y]
                if a > 0 and r > 135 and g > 95 and (r - b) > 18:
                    px[x, mid_y] = lid_col
                    break
    return out


def hunch_frame(base: Image.Image, split_y: int, shift_x: int = 1, shift_y: int = 1) -> Image.Image:
    fw, fh = base.size
    out = Image.new("RGBA", (fw, fh), (0, 0, 0, 0))
    bpx = base.load()
    opx = out.load()
    for y in range(split_y, fh):
        for x in range(fw):
            opx[x, y] = bpx[x, y]
    for y in range(split_y):
        for x in range(fw):
            if bpx[x, y][3] > 0:
                tx, ty = x + shift_x, y + shift_y
                if 0 <= tx < fw and 0 <= ty < fh:
                    opx[tx, ty] = bpx[x, y]
    return clean_specks_and_outline(out, min_size=14)


def leg_step_frame(base: Image.Image, split_y: int, lead_dx: int = 2, trail_dx: int = -2) -> Image.Image:
    """Create alternating stride frame for derived walking adults (anyu, or) without tearing torso."""
    fw, fh = base.size
    out = Image.new("RGBA", (fw, fh), (0, 0, 0, 0))
    bpx = base.load()
    opx = out.load()
    # Slight 1px torso drop on contact stride
    for y in range(split_y):
        for x in range(fw):
            if bpx[x, y][3] > 0 and y + 1 < fh:
                opx[x, y + 1] = bpx[x, y]
    # Shift lower legs asymmetrically around torso midline (x = fw // 2)
    mid_x = fw // 2
    for y in range(split_y, fh):
        t = (y - split_y) / max(1, fh - split_y - 1)
        for x in range(fw):
            if bpx[x, y][3] > 0:
                dx = int(round((lead_dx if x >= mid_x else trail_dx) * t))
                tx = max(0, min(fw - 1, x + dx))
                opx[tx, y] = bpx[x, y]
    # Fill tiny 1px seam gap right at split_y if left empty
    for x in range(fw):
        if opx[x, split_y][3] == 0 and split_y > 0 and split_y + 1 < fh:
            if opx[x, split_y - 1][3] > 0 and opx[x, split_y + 1][3] > 0:
                opx[x, split_y] = opx[x, split_y - 1]
    return clean_specks_and_outline(out, min_size=14)


def recolor_by_hsv_buckets(im: Image.Image, mapper) -> Image.Image:
    out = im.copy()
    w, h = out.size
    px = out.load()
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            nr, ng, nb = mapper(x, y, r, g, b)
            px[x, y] = (max(0, min(255, int(nr))), max(0, min(255, int(ng))), max(0, min(255, int(nb))), 255)
    return out


def harmonize_bluem_hair(im: Image.Image) -> Image.Image:
    """Subtle warm copper-auburn lift on adult Bluem's hair; keep coat strictly olive-charcoal (NO purple!)."""
    def mapper(x, y, r, g, b):
        # Hair sits mostly y < 30 with warm copper dominance (r > g > b, r - b > 26)
        if y < 31 and r > g + 8 and g > b + 6 and (r - b) > 26 and not (r > 180 and g > 132 and b > 96):
            return min(255, int(r * 1.14 + 10)), min(255, int(g * 1.02 + 2)), max(0, int(b * 0.88))
        return r, g, b
    return recolor_by_hsv_buckets(im, mapper)


def harmonize_ovis_crimson(im: Image.Image) -> Image.Image:
    """Lift child Bluem's pinafore dress & hair ribbons to a crisp rich crimson-scarlet accent."""
    def mapper(x, y, r, g, b):
        if r > g + 26 and r > b + 20 and not (r > 190 and g > 140 and b > 105):
            return min(255, int(r * 1.24 + 18)), max(0, int(g * 0.72)), max(0, int(b * 0.78))
        return r, g, b
    return recolor_by_hsv_buckets(im, mapper)


def harmonize_ul_cucumber(im: Image.Image) -> Image.Image:
    """Punch up cucumber slice green accent on seated canteen fork tip."""
    def mapper(x, y, r, g, b):
        if g > r + 8 and g > b + 8:
            return max(0, int(r * 0.82)), min(255, int(g * 1.26 + 18)), max(0, int(b * 0.80))
        return r, g, b
    return recolor_by_hsv_buckets(im, mapper)


def terrence_sip_frame(base: Image.Image, level: int = 1) -> Image.Image:
    out = base.copy()
    px = out.load()
    # Select only neutral off-white ceramic mug pixels (exclude warm skin hands!)
    mug_pts = []
    for y in range(21, 35):
        for x in range(19, 32):
            r, g, b, a = px[x, y]
            if a > 0 and r > 135 and g > 130 and b > 118 and (r - b) < 28:
                mug_pts.append((x, y, (r, g, b, 255)))
    if not mug_pts:
        return out
    dy = -2 if level == 1 else -4
    dx = -1 if level == 1 else -2
    # Fill vacated mug region from nearby sweater pixel on the left
    for x, y, _ in mug_pts:
        sample = px[max(0, x - 3), y]
        px[x, y] = sample if sample[3] > 0 and sample[0] < 110 else (58, 62, 54, 255)
    for x, y, col in mug_pts:
        tx, ty = x + dx, y + dy
        if 0 <= tx < 36 and 0 <= ty < 64:
            px[tx, ty] = col
    return clean_specks_and_outline(out, min_size=14)


def add_terrence_beard(base: Image.Image) -> Image.Image:
    """Add clear natural dark-brown beard & moustache on Terrence's lower jaw/chin."""
    out = base.copy()
    px = out.load()
    for y in range(11, 19):
        for x in range(15, 24):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            is_skin = r > 120 and g > 80 and b > 55 and (r - b) > 20
            if not is_skin:
                continue
            if y >= 15:
                px[x, y] = (46, 30, 24, 255) if y >= 17 else (64, 44, 34, 255)
            elif y == 14 and x >= 17:
                px[x, y] = (68, 48, 36, 255)
            elif y in (12, 13) and x in (16, 17):
                px[x, y] = (60, 42, 32, 255)
    return out


def make_colleague_marci(guard_base: Image.Image) -> list[Image.Image]:
    def map_col(x, y, r, g, b):
        if r > g + 16 and g > b + 6 and y < 22:
            return r, g, b
        if y <= 10 and (r + g + b) < 260:
            return (82, 60, 44) if (x + y) % 3 else (64, 46, 34)
        if 19 <= y <= 40:
            lum = (r + g + b) / 3.0
            if lum > 115:
                return (164, 180, 192)
            return (int(r * 0.85 + 32), int(g * 0.92 + 42), int(b * 1.05 + 56))
        return r, g, b

    base = recolor_by_hsv_buckets(guard_base, map_col)
    px = base.load()
    for y in range(6, 12):
        for x in range(23, 36):
            px[x, y] = (0, 0, 0, 0)
    d = ImageDraw.Draw(base)
    d.rectangle([19, 28, 28, 36], fill=(166, 178, 188, 255), outline=(58, 66, 74, 255))
    d.line([(20, 29), (27, 29)], fill=(208, 220, 228, 255))
    d.rectangle([20, 31, 27, 34], fill=(128, 140, 152, 255))
    f0 = clean_specks_and_outline(base, min_size=14)
    f1 = f0.copy()
    d1 = ImageDraw.Draw(f1)
    d1.rectangle([19, 27, 21, 28], fill=(198, 152, 122, 255))
    d1.rectangle([24, 28, 25, 29], fill=(198, 152, 122, 255))
    f2 = hunch_frame(f0, 34, shift_x=0, shift_y=2)
    return [f0, f1, f2]


def make_colleague_nora(mom_base: Image.Image) -> list[Image.Image]:
    def map_col(x, y, r, g, b):
        if y < 22 and r > 55 and g > 30 and b < 85 and not (r > 180 and g > 130):
            return (int(min(220, r * 1.38 + 38)), int(min(198, g * 1.48 + 44)), int(min(150, b * 1.25 + 36)))
        if 19 <= y <= 44 and abs(r - g) < 28:
            return (min(210, int(r * 1.08 + 18)), min(198, int(g * 1.05 + 14)), min(172, int(b * 0.96 + 8)))
        if 18 <= y <= 32 and r > g + 22 and r > b + 16:
            return (54, 60, 68)
        return r, g, b

    f0 = recolor_by_hsv_buckets(mom_base, map_col)
    d = ImageDraw.Draw(f0)
    d.rectangle([22, 27, 26, 33], fill=(40, 44, 52, 255))
    d.rectangle([23, 28, 25, 31], fill=(158, 198, 206, 255))
    f0 = clean_specks_and_outline(f0, min_size=14)
    f1 = hunch_frame(f0, 22, shift_x=1, shift_y=1)
    f2 = breath_frame(f0, 32)
    # Bright warm amber calendar ping on screen (frame 5 in sheet)
    ImageDraw.Draw(f2).rectangle([23, 28, 25, 31], fill=(246, 196, 86, 255))
    return [f0, f1, f2]


def make_colleague_klara(bluem_base: Image.Image) -> list[Image.Image]:
    def map_col(x, y, r, g, b):
        if r > 148 and g > 104 and b > 74:
            return r, g, b
        if y < 29 and (r - b) > 36 and g < 120:
            return (int(r * 0.42 + 8), int(g * 0.44 + 8), int(b * 0.52 + 12))
        if 19 <= y <= 46 and (r + g + b) < 330 and abs(r - g) < 24:
            return (min(200, int(r * 1.18 + 38)), min(170, int(g * 0.88 + 18)), min(182, int(b * 1.02 + 28)))
        return r, g, b

    base_clean = recolor_by_hsv_buckets(bluem_base, map_col)
    f0 = base_clean.copy()
    d = ImageDraw.Draw(f0)
    d.rectangle([22, 28, 26, 33], fill=(42, 42, 50, 255))
    d.rectangle([23, 29, 25, 32], fill=(166, 186, 198, 255))
    f0 = clean_specks_and_outline(f0, min_size=14)

    f1 = base_clean.copy()
    d1 = ImageDraw.Draw(f1)
    d1.line([(19, 25), (27, 17)], fill=(128, 86, 102, 255), width=3)
    d1.rectangle([25, 16, 28, 19], fill=(208, 160, 128, 255))
    d1.rectangle([26, 12, 30, 18], fill=(38, 38, 46, 255))
    # Vivid golden-hour phone glint on frame 7
    d1.rectangle([27, 13, 29, 16], fill=(252, 224, 132, 255))
    d1.rectangle([27, 10, 29, 11], fill=(255, 244, 188, 255))
    f1 = clean_specks_and_outline(f1, min_size=14)

    f2 = hunch_frame(f0, 21, shift_x=0, shift_y=1)
    return [f0, f1, f2]


def make_colleague_clerk(teacher_base: Image.Image) -> list[Image.Image]:
    def map_col(x, y, r, g, b):
        if y < 20 and r > 70 and g > 48 and b < 95 and not (r > 180 and g > 130):
            return (int(r * 0.36), int(g * 0.34), int(b * 0.38))
        if 19 <= y <= 52:
            lum = (r + g + b) / 3.0
            if lum > 158 and 18 <= y <= 34:
                return (220, 214, 200)
            return (int(lum * 0.40), int(lum * 0.42), int(lum * 0.48))
        return r, g, b

    f0 = recolor_by_hsv_buckets(teacher_base, map_col)
    f1 = breath_frame(f0, 32)
    f2 = f0.copy()
    d2 = ImageDraw.Draw(f2)
    d2.line([(18, 23), (27, 22)], fill=(24, 26, 34, 255), width=1)
    d2.line([(18, 27), (27, 26)], fill=(24, 26, 34, 255), width=1)
    d2.line([(18, 25), (27, 24)], fill=(78, 84, 94, 255), width=3)
    d2.rectangle([26, 23, 29, 25], fill=(208, 162, 130, 255))
    f2 = clean_specks_and_outline(f2, min_size=14)
    return [f0, f1, f2]


def make_derived_kid(base_kid: Image.Image, hair_col, outfit_col, leg_col, trim_pigtails: bool = True) -> list[Image.Image]:
    def map_col(x, y, r, g, b):
        is_face_skin = x >= 13 and y >= 9 and y <= 17 and r > 175 and g > 130 and b > 100
        if y < 16 and not is_face_skin and (r > 120 and g > 90):
            lum_k = 0.85 if r < 165 else 1.05
            return (
                min(255, int(hair_col[0] * lum_k)),
                min(255, int(hair_col[1] * lum_k)),
                min(255, int(hair_col[2] * lum_k)),
            )
        if r > g + 34 and r > b + 28:
            sh = 0.78 if r < 155 else 1.0
            return (int(outfit_col[0] * sh), int(outfit_col[1] * sh), int(outfit_col[2] * sh))
        if y >= 29 and r > 140 and g > 125 and b > 100 and (r - b) < 42:
            return leg_col
        return r, g, b

    f0 = recolor_by_hsv_buckets(base_kid, map_col)
    if trim_pigtails:
        px = f0.load()
        for y in range(10, 20):
            for x in range(0, 9):
                px[x, y] = (0, 0, 0, 0)
    f0 = clean_specks_and_outline(f0, min_size=14)
    f1 = breath_frame(f0, 24)
    return [f0, f1]


def make_colleague_zsofi(teacher_base: Image.Image) -> list[Image.Image]:
    """Derive 4th colleague Zsófi: warm chestnut bob, vivid teal-petrol cardigan, cream top, smartphone."""
    def map_col(x, y, r, g, b):
        # Preserve skin tones
        if r > 148 and g > 102 and b > 70 and (r - b) > 16:
            return r, g, b
        # Hair -> warm chestnut bob
        if y < 21 and (r + g + b) < 320 and r > b:
            return (min(176, int(r * 1.10 + 18)), min(118, int(g * 0.92 + 10)), min(88, int(b * 0.85 + 6)))
        # Cardigan/skirt -> vivid teal-petrol cardigan over cream top & dark trousers
        if 19 <= y <= 40:
            lum = (r + g + b) / 3.0
            if lum > 162 and 19 <= y <= 35:
                return (234, 226, 208)
            return (int(lum * 0.36), min(168, int(lum * 0.92 + 24)), min(176, int(lum * 0.96 + 28)))
        if 41 <= y <= 55:
            lum = (r + g + b) / 3.0
            return (int(lum * 0.42), int(lum * 0.44), int(lum * 0.50))
        return r, g, b

    f0 = recolor_by_hsv_buckets(teacher_base, map_col)
    d0 = ImageDraw.Draw(f0)
    d0.rectangle([22, 27, 26, 33], fill=(38, 42, 50, 255))
    d0.rectangle([23, 28, 25, 31], fill=(142, 202, 208, 255))
    f0 = clean_specks_and_outline(f0, min_size=14)
    # Frame 13: hunched tapping question into phone
    f1 = hunch_frame(f0, 22, shift_x=1, shift_y=1)
    # Frame 14: cheerful look-up + bright teal-cyan AI screen glow
    f2 = breath_frame(f0, 32)
    ImageDraw.Draw(f2).rectangle([23, 28, 25, 31], fill=(116, 238, 228, 255))
    return [f0, f1, f2]


def save_sheet(name: str, frames: list[Image.Image], fw: int, fh: int) -> None:
    sheet = Image.new("RGBA", (fw * len(frames), fh), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        sheet.paste(f, (i * fw, 0))
    path = os.path.join(OUT, f"{name}.png")
    sheet.save(path, optimize=True)
    print(f"  {name + '.png':20s} {sheet.size[0]:3d}x{sheet.size[1]:2d} ({len(frames):2d} frames)  {os.path.getsize(path)/1024:5.1f} KB")


def save_diagnostic_strip(raw_dir: str) -> None:
    """Save 2x zoomed diagnostic strip of upgraded sprites & walk cycles."""
    os.makedirs(os.path.join(raw_dir, "scratch"), exist_ok=True)
    sheets = [
        ("bluem_felnott", 36, 64),
        ("bluem_ovis", 28, 44),
        ("terrence", 36, 64),
        ("anyu", 36, 64),
        ("or", 36, 64),
        ("ovono", 36, 64),
    ]
    pad = 8
    scale = 2
    max_w = max(Image.open(os.path.join(OUT, f"{n}.png")).size[0] for n, _, _ in sheets)
    total_h = sum(fh + 16 for _, _, fh in sheets) + pad
    canvas = Image.new("RGB", ((max_w + 24) * scale, total_h * scale), (28, 34, 42))
    draw = ImageDraw.Draw(canvas)
    y = pad
    for name, fw, fh in sheets:
        im = Image.open(os.path.join(OUT, f"{name}.png")).convert("RGBA")
        # Draw subtle checkerboard backing per frame
        nf = im.size[0] // fw
        for i in range(nf):
            bx = (12 + i * fw) * scale
            by = (y + 12) * scale
            draw.rectangle([bx, by, bx + fw * scale - 1, by + fh * scale - 1], fill=(44, 52, 62), outline=(66, 78, 90))
        big = im.resize((im.size[0] * scale, im.size[1] * scale), Image.Resampling.NEAREST)
        canvas.paste(big, (12 * scale, (y + 12) * scale), big)
        draw.text((12 * scale, y * scale), f"{name} ({nf}f)", fill=(230, 214, 174))
        y += fh + 16
    out_p = os.path.join(raw_dir, "scratch", "walk_cycles_v3.png")
    canvas.save(out_p)
    print(f"  diagnostic strip -> {out_p}")


def main() -> None:
    if len(sys.argv) < 2:
        raise SystemExit("Usage: python3 tools/extract_sprites.py <raw_dir>")
    raw_dir = sys.argv[1]
    os.makedirs(OUT, exist_ok=True)

    # 1. Adult Bluem (11 frames: idle, exhale+hairlag, 6-frame walk, reach windup, reach ext, blink)
    bluem_raw = chroma_key_and_despill(Image.open(find_raw(raw_dir, "sprite_bluem_felnott")))
    b_crops = split_horizontal_sprites(bluem_raw, 4)
    b_idle_raw = sweetspot_pixelize(b_crops[0], 36, 64, 56, 62, colors=13)
    b_idle = harmonize_bluem_hair(b_idle_raw)
    b_walkL = harmonize_bluem_hair(sweetspot_pixelize(b_crops[1], 36, 64, 56, 62, colors=13))
    b_walkR = harmonize_bluem_hair(sweetspot_pixelize(b_crops[2], 36, 64, 56, 62, colors=13))
    b_reach = harmonize_bluem_hair(sweetspot_pixelize(b_crops[3], 36, 64, 56, 62, colors=13))
    b_exhale = breath_frame(b_idle, 32, hair_lag_box=(7, 20, 14, 28))
    b_downA = down_frame(b_walkL, 32, trail_x=-1, lag_box=(6, 32, 14, 46))
    b_passA = bob_up_frame(b_idle)
    b_downB = down_frame(b_walkR, 32, trail_x=-1, lag_box=(6, 32, 14, 46))
    b_passB = hair_lift_frame(bob_up_frame(b_idle), (6, 12, 20, 28))
    b_reach_wind = breath_frame(b_reach, 30)
    b_blink = blink_frame(b_idle, (15, 9, 25, 17))
    save_sheet(
        "bluem_felnott",
        [b_idle, b_exhale, b_walkL, b_downA, b_passA, b_walkR, b_downB, b_passB, b_reach_wind, b_reach, b_blink],
        36, 64,
    )

    # 2. Child Bluem 1988 (9 frames: idle, exhale, 6-frame walk w/ clean pigtail bounce!, blink)
    ovis_raw = chroma_key_and_despill(Image.open(find_raw(raw_dir, "sprite_bluem_ovis")))
    o_crops = split_horizontal_sprites(ovis_raw, 3)
    o_idle_raw = sweetspot_pixelize(o_crops[0], 28, 44, 36, 42, colors=13)
    o_idle = harmonize_ovis_crimson(o_idle_raw)
    o_walkL = harmonize_ovis_crimson(sweetspot_pixelize(o_crops[1], 28, 44, 36, 42, colors=13))
    o_walkR = harmonize_ovis_crimson(sweetspot_pixelize(o_crops[2], 28, 44, 36, 42, colors=13))
    o_exhale = breath_frame(o_idle, 22)
    o_downA = pigtail_shift(down_frame(o_walkL, 22), -1)
    o_passA = pigtail_shift(bob_up_frame(o_idle), +1)
    o_downB = pigtail_shift(down_frame(o_walkR, 22), -1)
    o_passB = pigtail_shift(bob_up_frame(o_idle), +1)
    o_blink = blink_frame(o_idle, (11, 9, 21, 16))
    save_sheet(
        "bluem_ovis",
        [o_idle, o_exhale, o_walkL, o_downA, o_passA, o_walkR, o_downB, o_passB, o_blink],
        28, 44,
    )

    # 3. Seated Bluem canteen eating strip (3 poses, vivid cucumber slice accent)
    ul_raw = chroma_key_and_despill(Image.open(find_raw(raw_dir, "sprite_bluem_ul")))
    ul_crops = split_horizontal_sprites(ul_raw, 3)
    ul_frames = [
        harmonize_ul_cucumber(sweetspot_pixelize(c, 36, 38, 36, 37, colors=14, align_bottom=False))
        for c in ul_crops
    ]
    save_sheet("bluem_ul", ul_frames, 36, 38)

    # 4. Terrence (5 frames: idle w/ dreads+beard, exhale, mug lift, mug sip, quiet eye-blink)
    tf_raw = chroma_key_and_despill(Image.open(find_raw(raw_dir, "sprite_terrence_family")))
    tf_crops = split_horizontal_sprites(tf_raw, 4)
    t_idle = add_terrence_beard(sweetspot_pixelize(tf_crops[0], 36, 64, 58, 62, colors=14))
    t_blink = blink_frame(t_idle, (15, 9, 25, 16))
    save_sheet(
        "terrence",
        [t_idle, breath_frame(t_idle, 32), terrence_sip_frame(t_idle, 1), terrence_sip_frame(t_idle, 2), t_blink],
        36, 64,
    )

    # 5. Mom 1988 (6 frames: idle, exhale, stride A, pass up, stride B, connected reach arm)
    mom_idle = sweetspot_pixelize(tf_crops[1], 36, 64, 55, 62, colors=13)
    mom_reach = mom_idle.copy()
    dm = ImageDraw.Draw(mom_reach)
    dm.line([(19, 24), (26, 22)], fill=(68, 56, 48, 255), width=1)
    dm.line([(19, 27), (26, 25)], fill=(68, 56, 48, 255), width=1)
    dm.line([(19, 25), (26, 24)], fill=(154, 136, 112, 255), width=2)
    dm.rectangle([26, 22, 28, 24], fill=(208, 162, 130, 255))
    save_sheet(
        "anyu",
        [
            mom_idle,
            breath_frame(mom_idle, 32),
            leg_step_frame(mom_idle, 43, lead_dx=2, trail_dx=-2),
            bob_up_frame(mom_idle),
            leg_step_frame(mom_idle, 43, lead_dx=-2, trail_dx=2),
            clean_specks_and_outline(mom_reach, 14),
        ],
        36, 64,
    )

    # 6. Austrian Guard 1988 (6 frames: idle, exhale, brisk stride A, pass up, brisk stride B, stern halt raised hand)
    or_idle = sweetspot_pixelize(tf_crops[2], 36, 64, 59, 62, colors=13)
    or_halt = or_idle.copy()
    do = ImageDraw.Draw(or_halt)
    do.line([(19, 24), (26, 18)], fill=(28, 34, 42, 255), width=1)
    do.line([(19, 27), (26, 21)], fill=(28, 34, 42, 255), width=1)
    do.line([(19, 25), (26, 19)], fill=(70, 78, 90, 255), width=2)
    do.rectangle([26, 16, 28, 19], fill=(210, 164, 132, 255))
    save_sheet(
        "or",
        [
            or_idle,
            breath_frame(or_idle, 34),
            leg_step_frame(or_idle, 42, lead_dx=3, trail_dx=-2),
            bob_up_frame(or_idle),
            leg_step_frame(or_idle, 42, lead_dx=-2, trail_dx=3),
            clean_specks_and_outline(or_halt, 14),
        ],
        36, 64,
    )

    # 7. Kindergarten Teacher 1988 (3 frames: idle, exhale, quiet eye-blink)
    ov_idle = sweetspot_pixelize(tf_crops[3], 36, 64, 56, 62, colors=13)
    ov_blink = blink_frame(ov_idle, (15, 9, 25, 16))
    save_sheet("ovono", [ov_idle, breath_frame(ov_idle, 32), ov_blink], 36, 64)

    # 8. Derived colleagues (5x3 = 15 frames: Marci, Nóra, Klára, Clerk, Zsófi)
    marci = make_colleague_marci(or_idle)
    nora = make_colleague_nora(mom_idle)
    klara = make_colleague_klara(b_idle_raw)
    clerk = make_colleague_clerk(ov_idle)
    zsofi = make_colleague_zsofi(ov_idle)
    save_sheet("kollegak", marci + nora + klara + clerk + zsofi, 36, 64)

    # 9. Derived 1988 kindergarten kids (from raw o_idle_raw so outfit recolor stays clean)
    kid1 = make_derived_kid(o_idle_raw, (92, 66, 48), (74, 128, 138), (96, 100, 108), trim_pigtails=True)
    kid2 = make_derived_kid(o_idle_raw, (178, 138, 86), (186, 144, 82), (186, 168, 142), trim_pigtails=False)
    kid3 = make_derived_kid(o_idle_raw, (58, 44, 40), (124, 88, 118), (78, 76, 82), trim_pigtails=True)
    save_sheet("ovisok", kid1 + kid2 + kid3, 28, 44)

    save_diagnostic_strip(raw_dir)
    print("All organic sweet-spot pixel sprites extracted OK!")


if __name__ == "__main__":
    main()
