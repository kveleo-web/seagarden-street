#!/usr/bin/env python3
"""High-detail painterly 480x270 pixel-art generator for Sea Garden v11.

Built around docs/kepi-irany.md & docs/PROJEKT.md:
  - Native 480x270 (16:9, exact 1.5x over 320x180 logical world) scenes & overlays
  - ZERO black sticker outlines on backgrounds, furniture, OR sprites
  - ZERO global noisy stipple across flat walls (dither ONLY on soft sky seams & light pools)
  - Rich material textures: wood planks, beveled tiles, staggered brick, draped pleated curtains,
    potted botanical plants, bottle/jar shelves, perspective floorboards, wrought-iron details
  - Part-ID shaded articulated SpriteBuf sprites (4-tone ramps, colored internal occlusion,
    bent knees/elbows, collars/lapels/belts, expressive faces, shaped shoes, layered hair)

Usage:
  python3 tools/render_art.py [contact_sheet_prefix]
"""
from __future__ import annotations

import math
import os
import random
import sys
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SCENES_DIR = os.path.join(ROOT, "art", "scenes")
SPRITES_DIR = os.path.join(ROOT, "art", "sprites")

VW, VH = 480, 270

BAYER4 = (
    (0, 8, 2, 10),
    (12, 4, 14, 6),
    (3, 11, 1, 9),
    (15, 7, 13, 5),
)


def hx(s: str, a: int = 255) -> tuple[int, int, int, int]:
    s = s.lstrip("#")
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16), a)


def mix(c1: tuple[int, ...], c2: tuple[int, ...], t: float) -> tuple[int, int, int, int]:
    t = max(0.0, min(1.0, t))
    return (
        int(round(c1[0] + (c2[0] - c1[0]) * t)),
        int(round(c1[1] + (c2[1] - c1[1]) * t)),
        int(round(c1[2] + (c2[2] - c1[2]) * t)),
        255,
    )


def shade(c: tuple[int, ...], f: float) -> tuple[int, int, int, int]:
    """Shift darks gently toward cool indigo, lights slightly warm."""
    if f < 1.0:
        return mix(hx("#171429"), c, max(0.0, f))
    return mix(c, hx("#fff2d4"), min(1.0, (f - 1.0) * 0.55))


def ramp4(base_hex: str) -> tuple[tuple[int, int, int, int], ...]:
    b = hx(base_hex)
    return (shade(b, 0.58), shade(b, 0.79), b, shade(b, 1.24))


# Crisp 3x5 uppercase pixel font for tiny environmental signs
FONT3X5 = {
    "A": ["010", "101", "111", "101", "101"],
    "B": ["110", "101", "110", "101", "110"],
    "C": ["011", "100", "100", "100", "011"],
    "D": ["110", "101", "101", "101", "110"],
    "E": ["111", "100", "110", "100", "111"],
    "F": ["111", "100", "110", "100", "100"],
    "G": ["011", "100", "101", "101", "011"],
    "H": ["101", "101", "111", "101", "101"],
    "I": ["111", "010", "010", "010", "111"],
    "K": ["101", "101", "110", "101", "101"],
    "L": ["100", "100", "100", "100", "111"],
    "M": ["101", "111", "111", "101", "101"],
    "N": ["111", "101", "101", "101", "101"],
    "O": ["010", "101", "101", "101", "010"],
    "Ó": ["010", "101", "101", "101", "010"],
    "P": ["110", "101", "110", "100", "100"],
    "R": ["110", "101", "110", "101", "101"],
    "S": ["011", "100", "010", "001", "110"],
    "T": ["111", "010", "010", "010", "010"],
    "U": ["101", "101", "101", "101", "111"],
    "V": ["101", "101", "101", "101", "010"],
    "W": ["101", "101", "111", "111", "101"],
    "Z": ["111", "001", "010", "100", "111"],
    "b": ["100", "100", "110", "101", "110"],
    " ": ["000", "000", "000", "000", "000"],
    ".": ["000", "000", "000", "000", "010"],
    "-": ["000", "000", "111", "000", "000"],
}


class Painter:
    """Painterly RGBA canvas with material helpers and ZERO forced black outlines."""

    def __init__(self, w: int = VW, h: int = VH, fill: str = "#161527"):
        self.w = w
        self.h = h
        self.img = Image.new("RGBA", (w, h), hx(fill))
        self.px = self.img.load()
        self.draw = ImageDraw.Draw(self.img)

    def _ok(self, x: int, y: int) -> bool:
        return 0 <= x < self.w and 0 <= y < self.h

    def pt(self, x: int, y: int, col) -> None:
        if self._ok(x, y):
            if col[3] == 255:
                self.px[x, y] = col
            elif col[3] > 0:
                bg = self.px[x, y]
                a = col[3] / 255.0
                self.px[x, y] = (
                    int(bg[0] * (1 - a) + col[0] * a),
                    int(bg[1] * (1 - a) + col[1] * a),
                    int(bg[2] * (1 - a) + col[2] * a),
                    255,
                )

    def rect(self, x0: float, y0: float, x1: float, y1: float, col) -> None:
        ix0, iy0 = max(0, int(round(x0))), max(0, int(round(y0)))
        ix1, iy1 = min(self.w - 1, int(round(x1))), min(self.h - 1, int(round(y1)))
        if ix1 < ix0 or iy1 < iy0:
            return
        if col[3] == 255:
            self.draw.rectangle([ix0, iy0, ix1, iy1], fill=col)
        else:
            for y in range(iy0, iy1 + 1):
                for x in range(ix0, ix1 + 1):
                    self.pt(x, y, col)

    def bevel_rect(self, x0: float, y0: float, x1: float, y1: float, col, hi=None, sh=None, drop: int = 0) -> None:
        """Clean panel/furniture with colored 1-px bevel (never black sticker outline)."""
        ix0, iy0, ix1, iy1 = int(round(x0)), int(round(y0)), int(round(x1)), int(round(y1))
        if drop > 0:
            self.rect(ix0 + drop, iy0 + drop, ix1 + drop, iy1 + drop, hx("#141122", 68))
        self.rect(ix0, iy0, ix1, iy1, col)
        hcol = hi if hi else shade(col, 1.18)
        scol = sh if sh else shade(col, 0.74)
        self.rect(ix0, iy0, ix1, iy0, hcol)
        self.rect(ix0, iy0, ix0, iy1, mix(col, hcol, 0.65))
        self.rect(ix0, iy1, ix1, iy1, scol)
        self.rect(ix1, iy0, ix1, iy1, mix(col, scol, 0.65))

    def poly(self, pts, col) -> None:
        self.draw.polygon([(int(round(x)), int(round(y))) for x, y in pts], fill=col)

    def ellipse(self, cx: float, cy: float, rx: float, ry: float, col) -> None:
        self.draw.ellipse([int(cx - rx), int(cy - ry), int(cx + rx), int(cy + ry)], fill=col)

    def line(self, x0: float, y0: float, x1: float, y1: float, col, width: int = 1) -> None:
        self.draw.line([(int(x0), int(y0)), (int(x1), int(y1))], fill=col, width=width)

    def wood_planks(self, x0: int, y0: int, x1: int, y1: int, cols: list, vertical: bool = True, pitch: int = 12, seed: int = 1) -> None:
        rng = random.Random(seed)
        if vertical:
            x = x0
            while x <= x1:
                w = pitch + rng.randint(-1, 2)
                ex = min(x1, x + w - 1)
                c = rng.choice(cols)
                self.rect(x, y0, ex, y1, c)
                # Subtle longitudinal grain streaks
                for _ in range(max(2, (y1 - y0) // 48)):
                    gx = rng.randint(x + 1, max(x + 1, ex - 1))
                    gy = rng.randint(y0, max(y0, y1 - 24))
                    gl = rng.randint(14, 42)
                    self.rect(gx, gy, gx, min(y1, gy + gl), shade(c, rng.choice([0.9, 1.1])))
                # Colored plank seam
                if ex < x1:
                    self.rect(ex, y0, ex, y1, shade(c, 0.68))
                    if ex + 1 <= x1:
                        self.rect(ex + 1, y0, ex + 1, y1, shade(c, 1.10))
                x = ex + 1
        else:
            y = y0
            while y <= y1:
                h = pitch + rng.randint(-1, 1)
                ey = min(y1, y + h - 1)
                c = rng.choice(cols)
                self.rect(x0, y, x1, ey, c)
                for _ in range(max(2, (x1 - x0) // 64)):
                    gy = rng.randint(y + 1, max(y + 1, ey - 1))
                    gx = rng.randint(x0, max(x0, x1 - 28))
                    gl = rng.randint(16, 48)
                    self.rect(gx, gy, min(x1, gx + gl), gy, shade(c, rng.choice([0.9, 1.1])))
                if ey < y1:
                    self.rect(x0, ey, x1, ey, shade(c, 0.68))
                    if ey + 1 <= y1:
                        self.rect(x0, ey + 1, x1, ey + 1, shade(c, 1.10))
                y = ey + 1

    def tile_grid(self, x0: int, y0: int, x1: int, y1: int, tile_col, grout_col, tw: int = 14, th: int = 11, seed: int = 1, cracks: int = 4) -> None:
        rng = random.Random(seed)
        self.rect(x0, y0, x1, y1, tile_col)
        hi = shade(tile_col, 1.14)
        alt = shade(tile_col, 0.92)
        for ty in range(y0, y1 + 1, th):
            for tx in range(x0, x1 + 1, tw):
                ex, ey = min(x1, tx + tw - 2), min(y1, ty + th - 2)
                if rng.random() < 0.22:
                    self.rect(tx + 1, ty + 1, ex, ey, alt)
                if tx + 1 <= ex and ty + 1 <= ey:
                    self.rect(tx + 1, ty + 1, ex, ty + 1, hi)
                    self.rect(tx + 1, ty + 1, tx + 1, ey, mix(tile_col, hi, 0.6))
        for ty in range(y0, y1 + 1, th):
            self.rect(x0, ty, x1, ty, grout_col)
        for tx in range(x0, x1 + 1, tw):
            self.rect(tx, y0, tx, y1, grout_col)
        for _ in range(cracks):
            cx = rng.randint(x0 + 8, max(x0 + 8, x1 - 8))
            cy = rng.randint(y0 + 6, max(y0 + 6, y1 - 6))
            self.line(cx, cy, cx + rng.randint(-5, 5), cy + rng.randint(3, 6), shade(grout_col, 0.85))

    def brick_wall(self, x0: int, y0: int, x1: int, y1: int, cols: list, mortar, bw: int = 16, bh: int = 8, seed: int = 1) -> None:
        rng = random.Random(seed)
        self.rect(x0, y0, x1, y1, mortar)
        row = 0
        for y in range(y0, y1 + 1, bh):
            off = (bw // 2) if (row % 2 == 1) else 0
            for x in range(x0 - off, x1 + 1, bw):
                bx0, bx1 = max(x0, x + 1), min(x1, x + bw - 1)
                by0, by1 = max(y0, y + 1), min(y1, y + bh - 1)
                if bx1 >= bx0 and by1 >= by0:
                    c = rng.choice(cols)
                    self.rect(bx0, by0, bx1, by1, c)
                    self.rect(bx0, by0, bx1, by0, shade(c, 1.12))
            row += 1

    def draped_curtain(self, x0: int, y0: int, x1: int, y1: int, hi, mid, sh, folds: int = 4, tie_y: int | None = None, tie_col=None, sway_dir: int = 0) -> None:
        h = max(1, y1 - y0)
        w = max(4, x1 - x0)
        for y in range(y0, y1 + 1):
            t = (y - y0) / h
            pinch = 0.0
            if tie_y is not None:
                d = abs(y - tie_y) / (h * 0.35)
                if d < 1.0:
                    pinch = (1.0 - d * d) * 0.32
            wave = sway_dir * math.sin(t * math.pi) * (w * 0.16)
            lx = int(round(x0 + w * pinch * 0.5 + wave))
            rx = int(round(x1 - w * pinch * 0.5 + wave))
            if rx <= lx:
                continue
            cw = max(1, rx - lx)
            for x in range(lx, rx + 1):
                u = (x - lx) / cw
                fv = math.sin(u * folds * math.tau)
                col = hi if fv > 0.35 else (sh if fv < -0.35 else mid)
                if y == y1:
                    col = shade(col, 0.78)
                self.pt(x, y, col)
        if tie_y is not None and tie_col:
            self.rect(x0 + w * 0.14, tie_y - 2, x1 - w * 0.14, tie_y + 2, tie_col)
            self.rect(x0 + w * 0.14, tie_y - 2, x1 - w * 0.14, tie_y - 1, shade(tie_col, 1.25))

    def potted_plant(self, cx: int, foot_y: int, pot_col, leaf_cols: list, size: float = 1.0, seed: int = 1) -> None:
        rng = random.Random(seed)
        pw = int(round(14 * size))
        ph = int(round(15 * size))
        self.poly([
            (cx - pw * 0.55, foot_y - ph),
            (cx + pw * 0.55, foot_y - ph),
            (cx + pw * 0.36, foot_y),
            (cx - pw * 0.36, foot_y),
        ], pot_col)
        self.bevel_rect(cx - pw * 0.62, foot_y - ph - 3, cx + pw * 0.62, foot_y - ph + 1, shade(pot_col, 1.08))
        # Soil line
        self.rect(cx - pw * 0.45, foot_y - ph - 2, cx + pw * 0.45, foot_y - ph - 1, hx("#2c201b"))
        # Stems + layered drooping leaves
        n = rng.randint(5, 8)
        for i in range(n):
            ang = -math.pi * 0.5 + ((i / max(1, n - 1)) - 0.5) * 1.9 + rng.uniform(-0.15, 0.15)
            slen = rng.uniform(14, 28) * size
            tx = cx + math.cos(ang) * slen
            ty = foot_y - ph - 2 + math.sin(ang) * slen
            self.line(cx, foot_y - ph - 2, tx, ty, shade(leaf_cols[0], 0.72), 1)
            lc = rng.choice(leaf_cols)
            rx = rng.uniform(3.2, 6.2) * size
            ry = rng.uniform(1.8, 3.4) * size
            self.ellipse(tx, ty, rx, ry, lc)
            self.ellipse(tx - 0.6, ty - 0.6, max(1.0, rx * 0.55), max(1.0, ry * 0.45), shade(lc, 1.22))

    def bottle_shelf(self, x0: int, y0: int, x1: int, y1: int, shelf_col, bg_col, rows: int = 3, cols: list | None = None, seed: int = 1, price_tags: bool = False) -> None:
        rng = random.Random(seed)
        pal = cols or [hx("#e88c94"), hx("#84cbd0"), hx("#f0c878"), hx("#e49f70"), hx("#c8cce0"), hx("#eae4d4"), hx("#96c08a")]
        self.bevel_rect(x0, y0, x1, y1, bg_col, hi=shade(bg_col, 1.15), sh=shade(bg_col, 0.68))
        sh_h = (y1 - y0 - 8) // rows
        for r in range(rows):
            ry = y0 + 10 + (r + 1) * sh_h
            # Warm subtle LED strip under shelf above
            if r > 0:
                self.rect(x0 + 4, y0 + 10 + r * sh_h + 4, x1 - 4, y0 + 10 + r * sh_h + 4, hx("#ffe8bc", 95))
            # Bottles, creams, spray cans
            bx = x0 + 6
            while bx < x1 - 10:
                kind = rng.randint(0, 3)
                bw = rng.randint(5, 9) if kind != 2 else rng.randint(8, 12)
                bh = rng.randint(14, min(24, sh_h - 8)) if kind != 2 else rng.randint(8, 13)
                if bx + bw > x1 - 5:
                    break
                c = rng.choice(pal)
                self.rect(bx, ry - bh, bx + bw, ry - 2, c)
                self.rect(bx + 1, ry - bh + 2, bx + 1, ry - 4, shade(c, 1.28))  # specular glass gleam
                self.rect(bx + bw, ry - bh, bx + bw, ry - 2, shade(c, 0.72))    # cool shadow edge
                if kind == 0:  # necked perfume flacon
                    nx = bx + bw // 2
                    self.rect(nx - 1, ry - bh - 4, nx + 1, ry - bh, hx("#e2dce4"))
                    self.rect(nx - 2, ry - bh - 6, nx + 2, ry - bh - 4, shade(c, 0.72))
                elif kind == 1:  # tall spray can + cap
                    self.rect(bx, ry - bh - 3, bx + bw, ry - bh, hx("#ece6d8"))
                    self.rect(bx + 1, ry - bh + 5, bx + bw - 1, ry - 6, hx("#f4eee2", 180))
                elif kind == 2:  # cream jar w/ lid
                    self.rect(bx - 1, ry - bh - 3, bx + bw + 1, ry - bh, hx("#f0e8da"))
                    self.rect(bx + 1, ry - bh + 3, bx + bw - 1, ry - 5, hx("#f6f0e2", 160))
                else:  # tube/box
                    self.rect(bx + 1, ry - bh + 3, bx + bw - 1, ry - bh + 6, hx("#fff6e4", 170))
                bx += bw + rng.randint(2, 5)
            # Shelf board
            self.bevel_rect(x0 + 2, ry - 2, x1 - 2, ry + 2, shelf_col)
            if price_tags:
                for tx in range(x0 + 10, x1 - 12, 22):
                    self.rect(tx, ry - 1, tx + 6, ry + 2, hx("#f2ebd8"))

    def bayer_band(self, x0: int, y0: int, x1: int, y1: int, c_top, c_bot, seam_h: int = 8) -> None:
        total = max(1, y1 - y0)
        for y in range(max(0, y0), min(self.h, y1 + 1)):
            t = (y - y0) / total
            row = BAYER4[y & 3]
            for x in range(max(0, x0), min(self.w, x1 + 1)):
                if seam_h > 0:
                    self.px[x, y] = c_bot if t > (row[x & 3] + 0.5) / 16.0 else c_top
                else:
                    self.px[x, y] = mix(c_top, c_bot, t)

    def sky_bands(self, x0: int, y0: int, x1: int, y1: int, cols: list, dither_h: int = 9) -> None:
        n = len(cols)
        if n == 1:
            self.rect(x0, y0, x1, y1, cols[0])
            return
        h = (y1 - y0) / n
        for i in range(n):
            by0 = int(round(y0 + i * h))
            by1 = int(round(y0 + (i + 1) * h))
            self.rect(x0, by0, x1, by1, cols[i])
            if i < n - 1 and dither_h > 0:
                sy0 = max(by0, by1 - dither_h // 2)
                sy1 = min(y1, by1 + dither_h // 2)
                self.bayer_band(x0, sy0, x1, sy1, cols[i], cols[i + 1], dither_h)

    def clouds(self, x0: int, x1: int, y0: int, y1: int, hi, mid, sh, seed: int = 1, count: int = 7, clip=None) -> None:
        cx0, cy0, cx1, cy1 = clip if clip else (x0, y0, x1, y1)
        rng = random.Random(seed)
        def crect(rx0, ry0, rx1, ry1, col):
            a0, b0 = max(cx0, int(rx0)), max(cy0, int(ry0))
            a1, b1 = min(cx1, int(rx1)), min(cy1, int(ry1))
            if a1 >= a0 and b1 >= b0:
                self.rect(a0, b0, a1, b1, col)
        for _ in range(count):
            cx = rng.randint(x0 - 16, x1 + 12)
            cy = rng.randint(y0, y1)
            w = rng.randint(36, 96)
            crect(cx - w // 2, cy + 3, cx + w // 2, cy + 4, sh)
            crect(cx - w // 2 + 8, cy, cx + w // 2 - 6, cy + 3, mid)
            for _j in range(rng.randint(2, 5)):
                pw = rng.randint(14, 34)
                px = cx + rng.randint(-w // 3, w // 3)
                ph = rng.randint(3, 6)
                crect(px - pw // 2, cy - ph, px + pw // 2, cy, mid)
                crect(px - pw // 2 + 3, cy - ph, px + pw // 2 - 3, cy - ph + 1, hi)

    def warm_pool(self, cx: float, cy: float, rx: float, ry: float, col, strength: float = 0.28, bayer_edge: bool = True, clip=None) -> None:
        x0 = max(0, int(cx - rx))
        x1 = min(self.w - 1, int(cx + rx))
        y0 = max(0, int(cy - ry))
        y1 = min(self.h - 1, int(cy + ry))
        if clip:
            x0, y0 = max(x0, clip[0]), max(y0, clip[1])
            x1, y1 = min(x1, clip[2]), min(y1, clip[3])
        for y in range(y0, y1 + 1):
            row = BAYER4[y & 3]
            for x in range(x0, x1 + 1):
                d = math.hypot((x - cx) / rx, (y - cy) / ry)
                if d >= 1.0:
                    continue
                k = ((1.0 - d) ** 2.2) * strength
                if bayer_edge:
                    dith = ((row[x & 3] / 16.0) - 0.5) * 0.014
                    a = max(0.0, min(1.0, k + dith))
                else:
                    a = k
                if a <= 0.002:
                    continue
                bg = self.px[x, y]
                self.px[x, y] = (
                    min(255, int(bg[0] + (col[0] - bg[0]) * a + col[0] * a * 0.24)),
                    min(255, int(bg[1] + (col[1] - bg[1]) * a + col[1] * a * 0.24)),
                    min(255, int(bg[2] + (col[2] - bg[2]) * a + col[2] * a * 0.24)),
                    255,
                )

    def light_cone(self, top_x: float, top_y: float, top_w: float, bot_w: float, height: float, col, strength: float = 0.26, clip=None) -> None:
        y0 = max(0, int(top_y))
        y1 = min(self.h - 1, int(top_y + height))
        if clip:
            y0, y1 = max(y0, clip[1]), min(y1, clip[3])
        for y in range(y0, y1 + 1):
            t = (y - top_y) / max(1.0, height)
            hw = (top_w + (bot_w - top_w) * t) * 0.5
            x0 = max(0, int(top_x - hw))
            x1 = min(self.w - 1, int(top_x + hw))
            if clip:
                x0, x1 = max(x0, clip[0]), min(x1, clip[2])
            row = BAYER4[y & 3]
            for x in range(x0, x1 + 1):
                dx = abs(x - top_x) / max(1.0, hw)
                if dx >= 1.0:
                    continue
                edge = (1.0 - dx * dx) ** 1.4
                fade_y = (1.0 - t * 0.85) ** 1.15
                k = edge * fade_y * strength
                dith = ((row[x & 3] / 16.0) - 0.5) * 0.012
                q = max(0.0, min(1.0, k + dith))
                if q <= 0.002:
                    continue
                bg = self.px[x, y]
                self.px[x, y] = (
                    min(255, int(bg[0] + col[0] * q * 0.82)),
                    min(255, int(bg[1] + col[1] * q * 0.82)),
                    min(255, int(bg[2] + col[2] * q * 0.82)),
                    255,
                )

    def wall_patches(self, x0: int, y0: int, x1: int, y1: int, col_alt, seed: int = 1, count: int = 24) -> None:
        rng = random.Random(seed)
        for _ in range(count):
            px = rng.randint(x0, x1)
            py = rng.randint(y0, y1)
            pw = rng.randint(14, 48)
            ph = rng.randint(6, 20)
            self.rect(px, py, min(x1, px + pw), min(y1, py + ph), col_alt)

    def branch_tree(self, x: int, foot_y: int, h: int, trunk_col, leaves: list | None, seed: int = 1) -> None:
        rng = random.Random(seed)
        top_y = foot_y - h
        cx = float(x)
        drift = rng.choice([-0.04, 0.03, 0.0, -0.02])
        for y in range(foot_y, top_y, -1):
            t = (foot_y - y) / max(1, h)
            w = max(2, int(round((1.0 - t * 0.72) * max(4, h / 19))))
            self.rect(cx - w / 2, y, cx + w / 2 - 0.5, y, trunk_col)
            self.pt(int(cx - w / 2), y, shade(trunk_col, 1.16))
            if y % 4 == 0:
                cx += drift * 4
        tips = [(int(cx), top_y)]
        for i in range(rng.randint(5, 8)):
            side = -1 if i % 2 == 0 else 1
            by = foot_y - int(h * rng.uniform(0.38, 0.86))
            bx = int(x + (foot_y - by) * drift)
            blen = rng.randint(int(h * 0.22), int(h * 0.45))
            ex = bx + side * blen
            ey = by - rng.randint(int(blen * 0.25), int(blen * 0.65))
            self.line(bx, by, ex, ey, trunk_col, 3 if blen > 28 else 2)
            tips.append((ex, ey))
            if blen > 18:
                sx = (bx + ex) // 2
                sy = (by + ey) // 2
                ex2 = sx + side * rng.randint(8, 16)
                ey2 = sy - rng.randint(6, 13)
                self.line(sx, sy, ex2, ey2, trunk_col, 1)
                tips.append((ex2, ey2))
        if leaves:
            for tx, ty in tips:
                for _k in range(rng.randint(3, 5)):
                    ox = tx + rng.randint(-15, 15)
                    oy = ty + rng.randint(-6, 6)
                    lw = rng.randint(8, 19)
                    lh = rng.randint(3, 6)
                    c = rng.choice(leaves)
                    self.rect(ox - lw // 2, oy, ox + lw // 2, oy + lh - 1, c)
                    self.rect(ox - lw // 2 + 1, oy, ox + lw // 2 - 1, oy, shade(c, 1.22))
                    self.rect(ox - lw // 2, oy + lh - 1, ox + lw // 2, oy + lh - 1, shade(c, 0.78))

    def ragged_pine(self, cx: int, foot_y: int, h: int, col_dark, col_hi, seed: int = 1) -> None:
        rng = random.Random(seed)
        self.rect(cx - 2, foot_y - 12, cx + 2, foot_y, col_dark)
        tiers = max(6, h // 8)
        for i in range(tiers):
            t = i / tiers
            y = foot_y - 9 - int(t * (h - 9))
            hw = max(2, int((1.0 - t * 0.85) * (h * 0.28) + rng.randint(-3, 4)))
            self.rect(cx - hw, y - 4, cx + hw, y, col_dark)
            self.rect(cx - hw + 2, y - 4, cx - 1, y - 2, col_hi)
            self.rect(cx - hw - rng.randint(0, 3), y - 1, cx + hw + rng.randint(0, 3), y, col_dark)

    def persp_floor(self, y0: int, y1: int, vx: int, vy: int, c_a, c_b, seam=None, scale_u: float = 34.0, row_k: float = 920.0, checker: bool = True) -> None:
        for y in range(y0, y1 + 1):
            d = max(1.0, y - vy)
            row = int(row_k / d)
            ao = 0.78 + 0.22 * min(1.0, (y - y0) / 14.0)
            for x in range(self.w):
                u = (x - vx) * scale_u / d
                col_i = int((u + 1200) // 18)
                c = c_a if (not checker or (col_i + row) % 2 == 0) else c_b
                if seam is not None:
                    frac_u = (u + 1200) % 18
                    frac_r = (row_k / d) % 1.0
                    if frac_u < 0.75 or frac_r < 0.08:
                        c = seam
                if ao < 0.99:
                    c = shade(c, ao)
                self.px[x, y] = c

    def persp_wood_floor(self, y0: int, y1: int, vx: int, vy: int, cols: list, seam_col, scale_u: float = 28.0) -> None:
        for y in range(y0, y1 + 1):
            d = max(1.0, y - vy)
            ao = 0.76 + 0.24 * min(1.0, (y - y0) / 16.0)
            for x in range(self.w):
                u = (x - vx) * scale_u / d
                plank = int((u + 1200) // 10)
                frac = (u + 1200) % 10
                c = cols[plank % len(cols)]
                if frac < 0.65:
                    c = seam_col
                elif ((y + plank * 17) % 29 == 0) and (1.5 < frac < 8.5):
                    c = shade(c, 0.90)
                if ao < 0.99:
                    c = shade(c, ao)
                self.px[x, y] = c

    def sign(self, x: int, y: int, text: str, col, scale: int = 1) -> None:
        cx = x
        for ch in text:
            glyph = FONT3X5.get(ch) or FONT3X5.get(ch.upper()) or FONT3X5[" "]
            for ry, rstr in enumerate(glyph):
                for rx, bit in enumerate(rstr):
                    if bit == "1":
                        self.rect(cx + rx * scale, y + ry * scale, cx + rx * scale + scale - 1, y + ry * scale + scale - 1, col)
            cx += 4 * scale

    def save(self, name: str, out_dir: str = SCENES_DIR) -> None:
        os.makedirs(out_dir, exist_ok=True)
        path = os.path.join(out_dir, f"{name}.png")
        self.img.save(path, optimize=True)


# =========================================================================
# 26 Richly Detailed 480x270 Scenes & Overlays
# =========================================================================
def make_title() -> None:
    p = Painter()
    # Rainy twilight sky (clean open area y:0..135 for title menu!)
    p.sky_bands(0, 0, 479, 180, [hx("#111022"), hx("#18162e"), hx("#221e3c"), hx("#2e2648")], dither_h=12)
    p.clouds(0, 479, 14, 78, hx("#433a60"), hx("#2f294a"), hx("#1d1a32"), seed=14, count=9)
    # Distant rooftop blocks & chimneys
    for bx0, by0, bx1, col in [(0, 108, 126, "#1b1830"), (116, 124, 178, "#221e36"), (308, 114, 410, "#1c1932"), (396, 102, 479, "#18152b")]:
        p.rect(bx0, by0, bx1, 212, hx(col))
        p.rect(bx0, by0, bx1, by0 + 3, shade(hx(col), 1.24))
    # Chimney
    p.rect(52, 92, 62, 109, hx("#18152b"))
    p.rect(418, 86, 430, 103, hx("#161326"))
    # Warm curtained apartment windows
    for wx, wy, lit in [(26, 134, True), (52, 134, True), (82, 134, False), (36, 166, False), (76, 164, True), (360, 132, True), (388, 132, False), (418, 132, True), (446, 132, True), (424, 166, True)]:
        p.bevel_rect(wx - 2, wy - 2, wx + 18, wy + 26, hx("#28233c"))
        if lit:
            p.rect(wx, wy, wx + 16, wy + 24, hx("#f2bd6a"))
            p.rect(wx, wy, wx + 4, wy + 24, hx("#c88844"))
            p.rect(wx + 12, wy, wx + 16, wy + 24, hx("#c88844"))
            p.rect(wx, wy + 12, wx + 16, wy + 13, hx("#483842"))
            p.warm_pool(wx + 8, wy + 12, 26, 26, hx("#ffca76"), 0.22)
        else:
            p.rect(wx, wy, wx + 16, wy + 24, hx("#22263c"))
    # Center glowing BOMIDO shopfront (y:138..210)
    p.bevel_rect(162, 138, 318, 212, hx("#362634"))
    # Striped orange-cream awning
    for sx in range(162, 318, 12):
        p.rect(sx, 148, min(317, sx + 5), 160, hx("#d8702e"))
        p.rect(sx + 6, 148, min(317, sx + 11), 160, hx("#f2dfbf"))
    # Illuminated sign fascia
    p.rect(168, 138, 312, 152, hx("#df7630"))
    p.sign(194, 141, "BOMIDO", hx("#fff6e4"), 2)
    # Glowing shop windows with tiny shelf silhouettes inside
    for wx0, wx1 in ((174, 224), (256, 306)):
        p.rect(wx0, 162, wx1, 210, hx("#f6d28e"))
        for r in (176, 192):
            p.rect(wx0 + 2, r, wx1 - 2, r + 2, hx("#b87c44"))
            for bx in range(wx0 + 5, wx1 - 6, 7):
                p.rect(bx, r - 8, bx + 4, r - 1, hx("#d89056"))
        p.rect(wx0, 162, wx1, 166, hx("#d8a45c"))
    # Glass door
    p.rect(229, 162, 251, 210, hx("#e8b66c"))
    p.rect(247, 184, 249, 194, hx("#543a34"))
    p.warm_pool(240, 186, 102, 58, hx("#ffbc6e"), 0.28)
    # Wrought-iron streetlamps flanking shop
    for lx in (148, 334):
        p.rect(lx - 1, 126, lx + 1, 212, hx("#1e1b2c"))
        p.rect(lx - 4, 122, lx + 4, 126, hx("#2e293c"))
        p.rect(lx - 2, 126, lx + 2, 132, hx("#ffe8b0"))
        p.warm_pool(lx, 130, 34, 34, hx("#ffd88c"), 0.26)
    # Branching autumn street trees flanking shop
    p.branch_tree(112, 212, 102, hx("#181526"), [hx("#4e332e"), hx("#764834"), hx("#3a282c")], seed=11)
    p.branch_tree(366, 212, 108, hx("#181526"), [hx("#4a302d"), hx("#6c4230"), hx("#352428")], seed=12)
    # Wet cobblestone street + rippled reflections
    p.persp_floor(212, 269, 240, 148, hx("#18162a"), hx("#201c34"), seam=hx("#131122"), scale_u=28.0, row_k=700.0)
    rng = random.Random(19)
    for ry in range(215, 268, 2):
        half = int(46 + (ry - 212) * 0.45 + rng.randint(-12, 12))
        col = hx("#ffca76", 72 if ry % 4 == 0 else 44)
        p.rect(240 - half, ry, 240 + half, ry, col)
    for lx in (34, 84, 148, 334, 396, 434):
        for ry in range(216, 262, 3):
            p.rect(lx - 7 + rng.randint(-2, 2), ry, lx + 7 + rng.randint(-2, 2), ry, hx("#f4c272", 42))
    p.save("title")


def make_kantin() -> None:
    p = Painter()
    # Walls & ceiling
    p.rect(0, 0, 479, 198, hx("#272b42"))
    p.wall_patches(0, 20, 136, 118, hx("#2e334c"), seed=20, count=8)
    # Panoramic rainy window wall (x:141..464, y:21..164)
    p.sky_bands(141, 21, 464, 118, [hx("#546282"), hx("#687898"), hx("#7e8ea8")], dither_h=8)
    p.clouds(141, 464, 30, 82, hx("#9aaac4"), hx("#8292ac"), hx("#687892"), seed=8, count=6, clip=(141, 21, 464, 118))
    p.rect(141, 108, 464, 162, hx("#3f4c64"))
    p.rect(141, 116, 464, 162, hx("#4e5d6f"))
    # Distant office blocks outside
    p.rect(148, 92, 224, 136, hx("#44526c"))
    p.rect(356, 86, 444, 136, hx("#44526c"))
    for wx in range(156, 216, 14):
        p.rect(wx, 102, wx + 6, 110, hx("#667892"))
    for wx in range(364, 436, 14):
        p.rect(wx, 96, wx + 6, 104, hx("#667892"))
    # Rich branching autumn park trees
    p.branch_tree(198, 162, 98, hx("#302832"), [hx("#9c5f34"), hx("#c4843d"), hx("#7d482a")], seed=31)
    p.branch_tree(318, 162, 106, hx("#302832"), [hx("#8c5230"), hx("#b87c3a"), hx("#cc9a48")], seed=32)
    p.branch_tree(422, 162, 94, hx("#302832"), [hx("#78482e"), hx("#a66a38"), hx("#bf8840")], seed=33)
    # Window mullions & sill
    for mx in (135, 246, 357, 468):
        p.rect(mx, 18, mx + 5, 168, hx("#22263a"))
    p.bevel_rect(132, 162, 479, 169, hx("#2c3046"))
    p.rect(0, 0, 479, 20, hx("#1d2032"))
    # Left wall BLEIBE SATT tiled buffet corner
    p.bevel_rect(9, 39, 124, 75, hx("#c8662c"), drop=2)
    p.rect(17, 46, 42, 68, hx("#f4ead6"))
    p.sign(24, 49, "b", hx("#c8662c"), 2)
    p.sign(50, 48, "BLEIBE", hx("#fff4dc"), 2)
    p.sign(50, 61, "SATT", hx("#ffe0b2"), 2)
    # Tiled serving counter w/ stainless rail, chafing dishes, ladles, coffee urn, trays
    p.tile_grid(0, 111, 128, 188, hx("#344656"), hx("#24313f"), tw=14, th=10, seed=21, cracks=1)
    p.bevel_rect(0, 106, 132, 112, hx("#7c6858"))
    for dx in (20, 50, 80):
        p.bevel_rect(dx, 97, dx + 22, 106, hx("#a2aebc"))
        p.rect(dx + 3, 94, dx + 19, 97, hx("#cfd8e2"))
        p.rect(dx + 9, 91, dx + 13, 94, hx("#707a88"))
    # Coffee urn + stacked trays
    p.bevel_rect(108, 86, 122, 106, hx("#8d98a6"))
    p.rect(112, 83, 118, 86, hx("#404856"))
    p.rect(2, 99, 15, 106, hx("#c45c32"))
    p.rect(2, 95, 15, 99, hx("#d8864c"))
    # Perspective cool terrazzo floor + soft window light streaks
    p.persp_floor(169, 269, 285, 92, hx("#262a3e"), hx("#2d3248"), seam=None, scale_u=26, row_k=680)
    for sx in (156, 268, 376):
        p.poly([(sx, 169), (sx + 72, 169), (sx + 102, 269), (sx + 16, 269)], hx("#7c96b8", 28))
    # Background canteen tables & detailed seated colleague silhouettes
    for tx, hair_l, hair_r in ((180, "#242030", "#4e342a"), (372, "#3a2e28", "#202234")):
        p.bevel_rect(tx - 24, 171, tx + 24, 177, hx("#5c4e4d"))
        p.rect(tx - 18, 177, tx - 15, 192, hx("#2a2636"))
        p.rect(tx + 15, 177, tx + 18, 192, hx("#2a2636"))
        # Chair backs behind diners
        p.rect(tx - 26, 160, tx - 23, 180, hx("#232230"))
        p.rect(tx + 24, 160, tx + 27, 180, hx("#232230"))
        # Left seated colleague w/ hair cap & collar highlight
        p.rect(tx - 23, 165, tx - 9, 177, hx("#31364c"))
        p.rect(tx - 22, 165, tx - 10, 166, hx("#4e5672"))
        p.rect(tx - 19, 164, tx - 13, 166, hx("#6a7088"))
        p.ellipse(tx - 16, 158, 5, 6, hx("#8d7668"))
        p.rect(tx - 21, 152, tx - 11, 157, hx(hair_l))
        p.rect(tx - 21, 157, tx - 19, 161, hx(hair_l))
        # Right seated colleague w/ hair cap & collar highlight
        p.rect(tx + 10, 166, tx + 25, 177, hx("#3e384e"))
        p.rect(tx + 11, 166, tx + 24, 167, hx("#5c526e"))
        p.rect(tx + 15, 165, tx + 20, 167, hx("#807892"))
        p.ellipse(tx + 18, 159, 5, 6, hx("#9a8272"))
        p.rect(tx + 13, 153, tx + 23, 158, hx(hair_r))
        p.rect(tx + 21, 158, tx + 23, 163, hx(hair_r))
        p.rect(tx - 6, 167, tx + 6, 171, hx("#dcd6c8"))  # distant plate
    # Warm pendant shades & smooth light pools
    for lx in (201, 318, 429):
        p.line(lx, 0, lx, 51, hx("#1e1f30"), 2)
        p.poly([(lx - 11, 63), (lx - 4, 51), (lx + 4, 51), (lx + 11, 63)], hx("#b88856"))
        p.rect(lx - 7, 63, lx + 7, 65, hx("#f8e2b2"))
        p.warm_pool(lx, 72, 46, 36, hx("#f4c87a"), 0.16)
    p.save("kantin")

    # Separate crisp foreground canteen tabletop overlay (so Bluem sits naturally behind it!)
    fg = Painter(VW, VH, "#000000")
    fg.img = Image.new("RGBA", (VW, VH), (0, 0, 0, 0))
    fg.draw = ImageDraw.Draw(fg.img)
    fg.px = fg.img.load()
    fg.rect(0, 201, 479, 269, hx("#6f6e76"))
    fg.rect(0, 201, 479, 204, hx("#94919a"))
    fg.rect(0, 205, 479, 206, hx("#7c7a82"))
    # Subtle tabletop laminate grain
    rng = random.Random(25)
    for _ in range(36):
        gx = rng.randint(0, 440)
        gy = rng.randint(209, 248)
        fg.rect(gx, gy, gx + rng.randint(16, 48), gy, hx("#64636b"))
    fg.rect(0, 252, 479, 269, hx("#494954"))
    # Folded cream napkin + stainless fork left of plate spot
    fg.bevel_rect(186, 212, 206, 232, hx("#e6dfd0"))
    fg.rect(194, 209, 196, 228, hx("#b8c2cc"))
    fg.rect(192, 206, 198, 210, hx("#cfd6e0"))
    # Refractive water glass right of plate spot
    fg.rect(303, 192, 321, 219, hx("#6e90a8", 165))
    fg.rect(305, 200, 319, 217, hx("#8cb8d0", 155))
    fg.rect(304, 192, 320, 193, hx("#dceef8", 180))
    fg.rect(306, 194, 308, 215, hx("#e2f4fc", 170))
    fg.save("kantin_table_fg")


def make_auto_hatul() -> None:
    p = Painter(fill="#141426")
    # Night windshield opening
    p.sky_bands(42, 24, 438, 126, [hx("#161c30"), hx("#202a46"), hx("#2c3856")], dither_h=8)
    p.clouds(42, 438, 32, 76, hx("#3f4e6e"), hx("#2c3854"), hx("#1e263e"), seed=3, count=5, clip=(42, 24, 438, 126))
    # Ragged pines lining border approach
    for px, ph in [(56, 70), (76, 82), (96, 62), (384, 68), (408, 86), (428, 72)]:
        p.ragged_pine(px, 126, ph, hx("#161c2e"), hx("#28364e"), seed=px)
    # Wet asphalt border road & glowing taillights of car ahead
    p.rect(42, 114, 438, 168, hx("#1e2438"))
    p.rect(236, 118, 244, 166, hx("#3a4258"))
    # Checkpoint booth roof & red-white barrier bar
    p.bevel_rect(288, 78, 372, 120, hx("#3c435a"))
    p.rect(280, 72, 380, 80, hx("#242a3e"))
    p.rect(302, 88, 328, 108, hx("#f2bd68"))
    p.rect(340, 88, 356, 108, hx("#e8ae58"))
    # White car ahead w/ beveled bumper, license plate & glowing taillights
    p.bevel_rect(170, 96, 256, 124, hx("#b8bcc6"))
    p.rect(178, 84, 248, 97, hx("#c8ccd6"))
    p.rect(186, 87, 240, 95, hx("#2e3c54"))
    p.rect(168, 118, 258, 124, hx("#363846"))  # rear bumper
    p.rect(204, 111, 222, 116, hx("#ece8dc"))  # license plate
    p.rect(174, 108, 188, 114, hx("#e84246"))
    p.rect(238, 108, 252, 114, hx("#e84246"))
    p.warm_pool(181, 114, 28, 22, hx("#ff5850"), 0.25)
    p.warm_pool(245, 114, 28, 22, hx("#ff5850"), 0.25)
    # Car interior headliner, A-pillars & dashboard
    p.rect(0, 0, 479, 25, hx("#161528"))
    p.poly([(0, 24), (48, 24), (36, 166), (0, 166)], hx("#1d1c30"))
    p.poly([(479, 24), (432, 24), (444, 166), (479, 166)], hx("#1d1c30"))
    # Rear-view mirror + hanging pine freshener
    p.rect(236, 16, 244, 34, hx("#10101e"))
    p.bevel_rect(198, 32, 282, 54, hx("#232236"))
    p.rect(202, 36, 278, 50, hx("#2f3c54"))
    p.poly([(240, 54), (235, 68), (245, 68)], hx("#3a6e52"))
    # Textured vinyl dashboard
    p.bevel_rect(0, 158, 479, 269, hx("#1e1d30"))
    p.rect(0, 158, 479, 165, hx("#2e2d44"))
    # Recessed instrument cluster & steering wheel left
    p.bevel_rect(82, 168, 186, 206, hx("#141422"))
    for dx in (110, 156):
        p.ellipse(dx, 187, 13, 13, hx("#1e2836"))
        p.line(dx, 187, dx + 7, 180, hx("#e07c36"), 2)
    # Steering wheel rim, column, hub & spokes
    p.line(94, 214, 174, 214, hx("#1a1926"), 6)
    p.line(134, 214, 134, 248, hx("#1a1926"), 7)
    p.ellipse(134, 214, 11, 8, hx("#242234"))
    for a_i in range(0, 360, 4):
        ang = math.radians(a_i)
        sx = int(134 + math.cos(ang) * 44)
        sy = int(214 + math.sin(ang) * 34)
        p.rect(sx - 2, sy - 2, sx + 2, sy + 2, hx("#13121e"))
    # Air vents & glowing Kossuth radio faceplate
    for vx in (202, 268):
        p.bevel_rect(vx, 164, vx + 14, 174, hx("#141422"))
        for vy in (167, 170):
            p.rect(vx + 2, vy, vx + 12, vy, hx("#36384e"))
    p.bevel_rect(212, 166, 268, 192, hx("#161826"))
    p.rect(218, 170, 262, 179, hx("#2d5a3e"))
    p.rect(216, 183, 224, 188, hx("#3e3e52"))
    p.rect(256, 183, 264, 188, hx("#3e3e52"))
    p.rect(230, 184, 250, 187, hx("#0e0e18"))
    # Plaid front seat headrests flanking edges
    for hx0, hx1 in ((28, 108), (372, 452)):
        p.bevel_rect(hx0, 214, hx1, 269, hx("#342a36"))
        for gx in range(hx0 + 8, hx1, 14):
            p.rect(gx, 216, gx + 1, 269, hx("#483644"))
    p.save("auto_hatul")


def make_auto_oldal() -> None:
    p = Painter(VW, VH, "#000000")
    p.img = Image.new("RGBA", (VW, VH), (0, 0, 0, 0))
    p.draw = ImageDraw.Draw(p.img)
    p.px = p.img.load()
    # Thick curved dark door frame around transparent left window opening (36..444, 27..219)
    p.rect(0, 0, 479, 26, hx("#19182c"))
    p.rect(0, 219, 479, 269, hx("#1e1c32"))
    p.rect(0, 26, 35, 219, hx("#19182c"))
    p.rect(444, 26, 479, 219, hx("#19182c"))
    # Rubber window gasket & beveled sill
    p.rect(34, 26, 445, 28, hx("#2b2a42"))
    p.rect(34, 217, 445, 223, hx("#323048"))
    # Door card upholstery seam, lock pin & window crank handle
    p.rect(30, 232, 450, 234, hx("#2a2840"))
    p.rect(74, 206, 80, 220, hx("#3c3e54"))  # lock knob
    p.rect(126, 236, 138, 256, hx("#38364e"))
    p.ellipse(132, 258, 7, 7, hx("#54526c"))
    p.rect(240, 238, 340, 248, hx("#2c2a42"))  # armrest
    p.save("auto_oldal_fg")


def make_flida() -> None:
    p = Painter(720, 270)
    # Left cold rainy cobblestone street (0..206)
    p.sky_bands(0, 0, 206, 132, [hx("#121326"), hx("#1a1c36"), hx("#252846")], dither_h=10)
    p.clouds(0, 206, 18, 72, hx("#3c4268"), hx("#282c4e"), hx("#1b1e36"), seed=5, count=5, clip=(0, 0, 206, 128))
    p.brick_wall(0, 96, 198, 204, [hx("#202238"), hx("#252740"), hx("#1c1e32")], hx("#141526"), bw=16, bh=8, seed=40)
    # Across-street glowing window + awning
    p.bevel_rect(126, 120, 168, 164, hx("#32354e"))
    p.rect(130, 124, 164, 160, hx("#f0c276"))
    p.rect(146, 124, 148, 160, hx("#584038"))
    p.warm_pool(147, 142, 34, 34, hx("#ffca76"), 0.22)
    # Raised stone curb/baseboard separating brick wall from horizontal sidewalk
    p.rect(0, 202, 206, 204, hx("#343850"))
    p.rect(0, 205, 206, 208, hx("#1e2034"))
    # Bare branching tree outside where wet dog sits (x=54)
    p.branch_tree(54, 214, 118, hx("#171828"), None, seed=42)
    p.rect(38, 212, 72, 218, hx("#26293c"))  # iron tree grate
    def _wet_sidewalk() -> None:
        p.rect(0, 208, 206, 269, hx("#282c44"))
        p.rect(0, 208, 206, 224, hx("#2f3550"))
        p.rect(0, 225, 206, 244, hx("#2a2f48"))
        # Subtle converging perspective slab joints
        for sy in (220, 236, 254):
            p.rect(0, sy, 206, sy, hx("#1e2236"))
        for bx in (26, 68, 112, 158):
            p.line(bx, 208, int(bx + (bx - 104) * 0.45), 269, hx("#1f2338"), 1)
        # Vertical golden window-light reflections across wet asphalt
        for ry in range(210, 264, 4):
            w = 18 + (ry - 210) // 6
            p.rect(147 - w // 2, ry, 147 + w // 2, ry + 1, hx("#e8b86a", max(18, 64 - (ry - 210))))
        # Re-ground iron tree grate cleanly on sidewalk
        p.rect(38, 212, 72, 218, hx("#26293c"))
        p.rect(42, 213, 68, 215, hx("#1b1e2e"))
    _wet_sidewalk()
    # Glass FLIDA door division (207..276)
    p.bevel_rect(206, 20, 276, 269, hx("#2e2636"))
    p.rect(214, 42, 268, 224, hx("#26223a"))
    p.rect(214, 108, 268, 224, hx("#3a2e40"))
    p.rect(260, 134, 264, 160, hx("#d8a65a"))  # brass pull handle
    p.rect(214, 226, 268, 236, hx("#4e3e38"))  # doormat
    p.warm_pool(242, 162, 74, 86, hx("#f2bd78"), 0.20)
    # Stacked wicker shopping baskets right of door
    p.bevel_rect(282, 176, 304, 214, hx("#b88c52"))
    p.rect(282, 186, 304, 188, hx("#7c5832"))
    p.rect(282, 198, 304, 200, hx("#7c5832"))
    # Warm 1988 interior right (276..719)
    p.rect(276, 0, 719, 204, hx("#3f3440"))
    p.rect(276, 0, 719, 22, hx("#28202c"))
    p.wall_patches(280, 26, 710, 196, hx("#493b48"), seed=46, count=14)
    # Rich bottle & cream shelves (312..534)
    p.bottle_shelf(312, 68, 412, 198, hx("#c8bca8"), hx("#2e2230"), rows=4, seed=47, price_tags=True)
    p.bottle_shelf(424, 68, 524, 198, hx("#c8bca8"), hx("#2e2230"), rows=4, seed=48, price_tags=True)
    # Warm glass tester vitrine right (552..702)
    p.bevel_rect(552, 108, 702, 204, hx("#543c44"))
    p.bevel_rect(546, 102, 708, 112, hx("#f0dfd0"))
    p.bottle_shelf(556, 54, 698, 102, hx("#dfd2be"), hx("#3a2834"), rows=1, seed=49)
    # Tiny cream jars displayed on top velvet tray
    p.rect(568, 96, 684, 102, hx("#7c3a44"))
    for jx, col in [(578, "#d46258"), (598, "#4c88a4"), (618, "#825444"), (638, "#c2444c"), (658, "#588c70"), (674, "#5c4a78")]:
        p.bevel_rect(jx, 84, jx + 12, 97, hx(col))
        p.rect(jx - 1, 80, jx + 13, 84, hx("#f0e6d4"))
    # Ceiling warm fluorescent tubes + pools
    for fx in (362, 474, 626):
        p.rect(fx - 26, 22, fx + 26, 26, hx("#fff2d8"))
        p.warm_pool(fx, 68, 84, 88, hx("#ffd292"), 0.22)
    # Perspective checkered shop floor
    p.persp_floor(204, 269, 498, 96, hx("#2c273a"), hx("#3e364c"), seam=hx("#221e2e"), scale_u=32, row_k=700)
    # Restore wet perspective sidewalk & curb over left side (0..206)
    p.rect(0, 202, 206, 204, hx("#343850"))
    p.rect(0, 205, 206, 208, hx("#1e2034"))
    _wet_sidewalk()
    p.save("flida")


def make_ovi_kint() -> None:
    p = Painter()
    p.sky_bands(0, 0, 479, 148, [hx("#16152a"), hx("#241e3c"), hx("#3a2c4f"), hx("#4e3658")], dither_h=12)
    p.clouds(0, 479, 18, 92, hx("#624a72"), hx("#423054"), hx("#281e3a"), seed=22, count=8)
    # Smoking factory chimneys far right
    for cx, cw, ch in ((264, 10, 92), (284, 8, 76)):
        p.rect(cx, 198 - ch, cx + cw, 198, hx("#241f38"))
        rng = random.Random(cx)
        for i in range(10):
            sx = cx + i * 7 + rng.randint(-2, 3)
            sy = 198 - ch - 4 - i * 4
            p.rect(sx, sy, sx + 9 + i, sy + 4, hx("#544668", 120 - i * 8))
    # 1988 Panel apartment towers with balconies & lit windows
    for bx0, by0, bx1, col in [(0, 96, 162, "#24243e"), (166, 86, 250, "#202138")]:
        p.rect(bx0, by0, bx1, 206, hx(col))
        for wy in range(by0 + 12, 186, 20):
            for wx in range(bx0 + 8, bx1 - 14, 20):
                lit = (wx * 7 + wy * 3) % 11 == 0 or (wy == by0 + 32 and wx < 90)
                p.rect(wx, wy, wx + 12, wy + 12, hx("#f2c478" if lit else "#30324e"))
                if lit:
                    p.warm_pool(wx + 6, wy + 6, 18, 18, hx("#ffca76"), 0.16)
    # Bare branching courtyard tree
    p.branch_tree(66, 206, 112, hx("#181526"), None, seed=55)
    # Detailed riveted red metal rocket jungle gym (center x=132, y=69..204)
    p.poly([(132, 69), (112, 106), (152, 106)], hx("#9e343a"))
    p.poly([(132, 69), (132, 106), (152, 106)], hx("#7c262d"))
    p.bevel_rect(112, 106, 152, 204, hx("#9c3238"))
    p.rect(112, 102, 152, 110, hx("#dce0e6"))  # white collar band
    # Porthole window + fins
    p.ellipse(132, 92, 8, 8, hx("#36425c"))
    p.ellipse(132, 92, 5, 5, hx("#6286a6"))
    p.poly([(112, 166), (98, 204), (112, 204)], hx("#7c262d"))
    p.poly([(152, 166), (166, 204), (152, 204)], hx("#681f26"))
    # White ladder rungs
    for ry in range(122, 198, 15):
        p.bevel_rect(120, ry, 144, ry + 3, hx("#ebe6da"))
    # Timber sandbox (186..240) + yellow bucket & shovel
    p.bevel_rect(186, 195, 240, 207, hx("#7c5838"))
    p.rect(190, 197, 236, 203, hx("#d6b474"))
    p.rect(200, 191, 208, 198, hx("#e2be48"))
    p.line(214, 198, 224, 191, hx("#c84244"), 2)
    # Brick-base ÓVODA building right (276..479)
    p.rect(276, 120, 479, 208, hx("#4e4658"))
    p.brick_wall(276, 186, 479, 208, [hx("#3e3646"), hx("#483e4e")], hx("#2c2636"), bw=14, bh=7, seed=58)
    p.rect(276, 114, 479, 122, hx("#383244"))
    # Upper dark windows
    for wx in (298, 356, 414):
        p.rect(wx, 134, wx + 36, 150, hx("#2e324a"))
    # Warm left window (300..342, 162..198, mullion 319..322 -> child peeks right pane!)
    p.bevel_rect(298, 160, 344, 200, hx("#2e2838"))
    p.rect(300, 162, 342, 198, hx("#f8d284"))
    p.rect(319, 162, 322, 198, hx("#342c3c"))
    p.warm_pool(321, 180, 54, 48, hx("#ffd288"), 0.28)
    # Entrance door & ÓVODA sign (centered on 356..398)
    p.bevel_rect(356, 142, 398, 159, hx("#38485c"))
    p.sign(368, 149, "OVODA", hx("#f8eed8"), 1)
    p.pt(369, 147, hx("#f8eed8"))  # crisp Ó acute accent
    p.pt(370, 146, hx("#f8eed8"))
    p.bevel_rect(358, 160, 396, 208, hx("#6e4c36"))
    p.rect(362, 164, 392, 204, hx("#f6d28c"))
    p.warm_pool(377, 186, 44, 42, hx("#ffd086"), 0.22)
    # Right warm window w/ tiny curtains
    p.bevel_rect(412, 160, 456, 200, hx("#2e2838"))
    p.rect(414, 162, 454, 198, hx("#f4cc82"))
    p.draped_curtain(414, 162, 426, 198, hx("#f2e4ce"), hx("#d6c2a4"), hx("#a69276"), folds=2)
    p.draped_curtain(442, 162, 454, 198, hx("#f2e4ce"), hx("#d6c2a4"), hx("#a69276"), folds=2)
    # Wet courtyard asphalt foreground + window spill
    p.rect(0, 206, 479, 269, hx("#1d1e30"))
    p.warm_pool(321, 214, 52, 26, hx("#f4c478"), 0.14)
    p.warm_pool(377, 214, 46, 24, hx("#f4c478"), 0.12)
    p.save("ovi_kint")


def make_ovi() -> None:
    p = Painter()
    # Soft overcast pastel-slate kindergarten room
    p.rect(0, 0, 479, 134, hx("#4e5466"))
    p.rect(0, 134, 479, 198, hx("#62706c"))  # sage wainscot
    p.rect(0, 132, 479, 136, hx("#867862"))
    # Tall overcast mullioned windows left & center
    for wx0, wx1 in ((28, 126), (346, 444)):
        p.bevel_rect(wx0 - 4, 24, wx1 + 4, 134, hx("#e0d8c8"))
        p.sky_bands(wx0, 28, wx1, 130, [hx("#7888a4"), hx("#96a6be"), hx("#b0bece")], dither_h=8)
        p.clouds(wx0, wx1, 36, 76, hx("#d6dce6"), hx("#b8c2d0"), hx("#9aa6b8"), seed=wx0, count=3, clip=(wx0, 28, wx1, 130))
        p.rect((wx0 + wx1) // 2 - 2, 28, (wx0 + wx1) // 2 + 2, 130, hx("#e0d8c8"))
        # Radiator beneath
        p.bevel_rect(wx0 + 10, 146, wx1 - 10, 184, hx("#cbc4b6"))
        for rx in range(wx0 + 16, wx1 - 14, 8):
            p.rect(rx, 150, rx + 2, 180, hx("#9c958a"))
    # Corkboard center w/ pinned colorful kids' drawings
    p.bevel_rect(164, 38, 308, 108, hx("#9a6e46"))
    p.rect(169, 43, 303, 103, hx("#b0865c"))
    for dx, dy, dc in [(180, 52, "#e86862"), (222, 54, "#f0ce68"), (264, 50, "#6ca8c8"), (198, 76, "#8ac27a"), (246, 78, "#f09ea8")]:
        p.rect(dx, dy, dx + 26, dy + 22, hx("#f6f0e2"))
        p.ellipse(dx + 13, dy + 11, 6, 5, hx(dc))
        p.rect(dx + 12, dy - 1, dx + 14, dy + 1, hx("#c8383c"))
    # Wooden cubbies w/ picture symbols (sailboat/apple/sun/flower)
    p.bevel_rect(152, 128, 320, 198, hx("#8c623e"))
    icons = [hx("#4888b4"), hx("#d84c48"), hx("#e8be48"), hx("#88c272")]
    for i in range(4):
        cx = 158 + i * 39
        p.bevel_rect(cx, 134, cx + 33, 192, hx("#a87a50"))
        p.rect(cx + 8, 140, cx + 25, 152, hx("#f4eee0"))
        p.ellipse(cx + 16, 146, 4, 4, icons[i])
        p.rect(cx + 6, 174, cx + 27, 188, hx("#62442c"))  # tiny boots recess
    # Potted fern & perspective warm play floor + woven block rug
    p.potted_plant(138, 198, hx("#b86644"), [hx("#46784c"), hx("#649862")], size=1.1, seed=61)
    p.persp_wood_floor(198, 269, 240, 100, [hx("#6e5240"), hx("#7a5a46"), hx("#644a3a")], hx("#463228"))
    # Cheerful muted rug center
    p.rect(128, 214, 352, 256, hx("#546e7c"))
    p.rect(136, 220, 344, 250, hx("#648290"))
    p.rect(144, 224, 336, 226, hx("#e2be68"))
    p.rect(144, 244, 336, 246, hx("#c85a50"))
    p.save("ovi")


def make_konyha() -> None:
    p = Painter()
    # Deep cool plaster walls (Cats and the Other Lives single-lamp mood!)
    p.rect(0, 0, 479, 126, hx("#36354a"))
    p.rect(0, 0, 479, 16, hx("#211f30"))
    p.wall_patches(0, 18, 479, 120, hx("#403e56"), seed=60, count=14)
    # Beveled ceramic tile wainscoting (y:126..210)
    p.tile_grid(0, 126, 479, 210, hx("#445260"), hx("#2b3442"), tw=16, th=12, seed=61, cracks=4)
    p.bevel_rect(0, 124, 479, 127, hx("#7c7264"))
    # Dark rainy night window left (33..132, 33..111) + lace half-curtain + geranium
    p.bevel_rect(28, 28, 137, 116, hx("#646a7a"))
    p.sky_bands(33, 33, 132, 88, [hx("#11162a"), hx("#1a2442"), hx("#223052")], dither_h=6)
    p.rect(33, 82, 132, 111, hx("#141a2e"))
    p.rect(108, 72, 116, 80, hx("#f0be6a"))
    p.rect(48, 78, 54, 84, hx("#d89c4c"))
    p.rect(81, 33, 84, 111, hx("#646a7a"))
    # Pleated cream half-curtain
    p.draped_curtain(33, 72, 132, 110, hx("#e2dac6"), hx("#c8beaa"), hx("#9a9282"), folds=8)
    p.bevel_rect(24, 112, 141, 117, hx("#747a8a"))
    p.potted_plant(48, 112, hx("#a85842"), [hx("#3e6a40"), hx("#588652")], size=0.65, seed=62)
    p.rect(44, 94, 48, 98, hx("#d4464e"))  # tiny geranium blooms
    p.rect(52, 92, 56, 96, hx("#e05c5c"))
    # Vintage blue-slate sink credenza left (24..142)
    p.bevel_rect(24, 152, 142, 212, hx("#2e5866"))
    p.bevel_rect(22, 148, 144, 154, hx("#a89882"))
    for dx in (32, 70, 108):
        p.bevel_rect(dx, 160, dx + 28, 204, hx("#366472"))
        p.rect(dx + 22, 178, dx + 24, 188, hx("#c8ccd2"))
    # Faucet + sponge
    p.rect(74, 136, 77, 148, hx("#aeb8c4"))
    p.rect(74, 134, 84, 137, hx("#c8d2dc"))
    # Enamel white gas stove center (180..249) w/ knobs, oven glass, polka-dot red pot & towel
    p.bevel_rect(180, 150, 249, 212, hx("#c8c6be"))
    p.rect(184, 148, 245, 152, hx("#3a3c46"))
    for kx in range(190, 242, 12):
        p.rect(kx, 156, kx + 5, 161, hx("#2e2e3a"))
    p.bevel_rect(188, 168, 241, 204, hx("#2e3242"))
    p.rect(194, 163, 235, 166, hx("#d8d8de"))  # handle
    # Hanging striped dish towel
    p.rect(206, 165, 222, 186, hx("#ece6d8"))
    for ty in (170, 176, 182):
        p.rect(206, ty, 222, ty + 2, hx("#c43e44"))
    # Polka-dot red enamel cooking pot
    p.bevel_rect(196, 132, 224, 149, hx("#b8383e"))
    p.rect(194, 130, 226, 133, hx("#9c2e34"))
    for px, py in ((202, 138), (212, 142), (218, 136)):
        p.rect(px, py, px + 2, py + 2, hx("#f4eee0"))
    # Spice shelf + jars + vintage wood tabletop radio
    p.bevel_rect(158, 96, 240, 101, hx("#62422e"))
    for jx, jc in [(164, "#c84846"), (176, "#d49840"), (188, "#588c52"), (200, "#7c5896")]:
        p.bevel_rect(jx, 80, jx + 9, 96, hx(jc))
        p.rect(jx, 78, jx + 9, 80, hx("#ebe4d6"))
    p.bevel_rect(214, 78, 238, 96, hx("#6c442c"))
    p.rect(218, 82, 230, 92, hx("#8c623c"))
    p.line(234, 78, 242, 62, hx("#aeb8c2"), 1)
    # 1988 October wall calendar (255..288, 39..87)
    p.bevel_rect(255, 39, 288, 87, hx("#ede5d4"))
    p.rect(255, 39, 288, 51, hx("#b4383e"))
    for ry in range(57, 83, 5):
        for rx in range(260, 284, 5):
            p.rect(rx, ry, rx + 2, ry + 2, hx("#444252"))
    # Gingham checkered table right (321..447) + wooden chairs + breadboard + red mug
    for cx in (306, 444):
        p.bevel_rect(cx, 138, cx + 10, 198, hx("#5c3a24"))
        p.rect(cx, 146, cx + 10, 149, hx("#7c5234"))
    p.rect(328, 186, 334, 214, hx("#4e321e"))
    p.rect(434, 186, 440, 214, hx("#4e321e"))
    p.rect(321, 146, 447, 190, hx("#f2ead8"))
    for ty in range(146, 190, 6):
        for tx in range(321, 447, 6):
            if ((tx - 321) // 6 + (ty - 146) // 6) % 2 == 0:
                p.rect(tx, ty, min(446, tx + 5), min(189, ty + 5), hx("#ba4242"))
    p.bevel_rect(352, 139, 386, 145, hx("#a27044"))  # breadboard
    p.bevel_rect(398, 134, 408, 146, hx("#c23e42"))  # red enamel mug
    # Hero warm golden pendant lamp (357, 69)
    p.line(357, 0, 357, 56, hx("#1e1a28"), 2)
    p.poly([(338, 72), (350, 56), (364, 56), (376, 72)], hx("#da943c"))
    p.rect(344, 72, 370, 76, hx("#fff0c0"))
    p.light_cone(357, 74, 26, 224, 178, hx("#ffca76"), 0.25)
    p.warm_pool(357, 78, 96, 72, hx("#ffd280"), 0.28)
    # Warm checkered floor
    p.persp_floor(210, 269, 240, 128, hx("#36262a"), hx("#251c28"), seam=hx("#1a1420"), scale_u=28, row_k=620)
    p.save("konyha")


def make_bomido() -> None:
    p = Painter()
    p.rect(0, 0, 479, 204, hx("#4e3c46"))
    p.rect(0, 0, 479, 21, hx("#2c222e"))
    p.wall_patches(0, 24, 479, 195, hx("#58444e"), seed=62, count=14)
    # Rainy glass entrance far-left + brushed-steel anti-theft gate pillars
    p.bevel_rect(8, 22, 82, 204, hx("#362c3a"))
    p.sky_bands(12, 26, 78, 148, [hx("#181a30"), hx("#222644"), hx("#2c3252")], dither_h=6)
    p.clouds(12, 78, 56, 118, hx("#444a6e"), hx("#303456"), hx("#22263e"), seed=10, count=3, clip=(12, 26, 78, 148))
    p.rect(12, 146, 78, 200, hx("#1e2032"))
    for gx in (36, 72):
        p.bevel_rect(gx, 108, gx + 6, 206, hx("#545c70"))
        p.rect(gx + 2, 114, gx + 4, 120, hx("#7c8aa0"))
    # Glowing coral BOMIDO sign overhead
    p.bevel_rect(138, 27, 318, 51, hx("#e07c36"), drop=2)
    p.sign(182, 33, "BOMIDO", hx("#fff6e4"), 3)
    p.warm_pool(228, 42, 114, 62, hx("#ff9868"), 0.22)
    # Rich perfume/cosmetic shelving bays packed with pastel bottles & warm LEDs
    p.bottle_shelf(156, 72, 228, 198, hx("#eed8c6"), hx("#342430"), rows=3, seed=65, price_tags=True)
    p.bottle_shelf(240, 72, 312, 198, hx("#eed8c6"), hx("#342430"), rows=3, seed=66, price_tags=True)
    # Coral tester island center-front (192..288) w/ mirrors, jars & tissue box
    p.bevel_rect(192, 162, 288, 204, hx("#4e2d38"))
    p.bevel_rect(186, 157, 294, 163, hx("#f0d8c8"))
    p.ellipse(216, 143, 8, 11, hx("#b8d4e0"))
    p.rect(215, 152, 217, 158, hx("#d4b49c"))
    p.bevel_rect(236, 144, 248, 157, hx("#84cbd0"))
    p.bevel_rect(254, 148, 266, 157, hx("#f2cc78"))
    p.bevel_rect(272, 150, 288, 157, hx("#eae2d6"))  # tissue box
    # Checkout counter right (366..474, y:151..207) w/ register, scanner & shopping bag
    p.bevel_rect(369, 156, 471, 206, hx("#3f2e3a"))
    p.bevel_rect(366, 151, 474, 157, hx("#e2904c"))
    p.bevel_rect(384, 132, 411, 151, hx("#485468"))
    p.rect(388, 136, 407, 144, hx("#94e0d8"))
    p.rect(418, 146, 428, 151, hx("#2e3242"))  # scanner
    p.bevel_rect(448, 158, 464, 178, hx("#d87842"))  # hanging paper bag
    # Ceiling warm strips
    for fx in (183, 276, 414):
        p.rect(fx - 18, 21, fx + 18, 24, hx("#fff2dc"))
        p.warm_pool(fx, 66, 78, 86, hx("#ffb69a"), 0.18)
    p.persp_floor(204, 269, 240, 114, hx("#2e293c"), hx("#3d354c"), seam=hx("#231f30"), scale_u=28, row_k=680)
    p.save("bomido")

    # Separate foreground counter lip so clerk hides naturally behind it (y >= 151 ONLY!)
    fg = Image.new("RGBA", (VW, VH), (0, 0, 0, 0))
    crop = p.img.crop((366, 151, 475, 208))
    fg.paste(crop, (366, 151))
    fg.save(os.path.join(SCENES_DIR, "bomido_counter_fg.png"), optimize=True)


def make_lift() -> None:
    p = Painter()
    p.wood_planks(0, 0, 72, 269, [hx("#4c3a32"), hx("#584238"), hx("#44332c")], vertical=True, pitch=14, seed=70)
    p.wood_planks(408, 0, 479, 269, [hx("#4c3a32"), hx("#584238"), hx("#44332c")], vertical=True, pitch=14, seed=71)
    p.rect(72, 0, 408, 224, hx("#4e586a"))
    # Brushed elevator doors center
    p.bevel_rect(126, 26, 354, 224, hx("#5d687a"))
    p.rect(239, 26, 241, 224, hx("#2a303e"))
    # Brushed horizontal sheen bands
    for ly in (64, 128, 178):
        p.rect(128, ly, 352, ly + 3, hx("#6d788c"))
    # Brass handrail + illuminated floor panel
    p.bevel_rect(82, 168, 122, 173, hx("#c89e5a"))
    p.bevel_rect(358, 168, 398, 173, hx("#c89e5a"))
    p.bevel_rect(368, 96, 396, 158, hx("#363d4d"))
    for by, lit in ((104, False), (118, False), (132, True), (146, False)):
        p.ellipse(382, by, 4, 4, hx("#ffbe5c" if lit else "#646e82"))
    # Frosted ceiling light bar & floor
    p.rect(152, 8, 328, 16, hx("#fff2d4"))
    p.warm_pool(240, 24, 148, 86, hx("#ffe0a4"), 0.24)
    p.persp_floor(224, 269, 240, 120, hx("#303242"), hx("#3a3c4e"), seam=hx("#222432"), scale_u=30, row_k=700)
    p.save("lift")


def make_halasbode() -> None:
    p = Painter()
    # Dramatic golden-amber backlit Balaton sunset benchmark!
    p.sky_bands(0, 0, 479, 156, [hx("#3f2d4f"), hx("#76424c"), hx("#b86442"), hx("#e89a4c"), hx("#f6cc76")], dither_h=12)
    p.clouds(0, 479, 16, 114, hx("#ffe4a0"), hx("#eb9c60"), hx("#9a4e50"), seed=1987, count=9, clip=(0, 0, 479, 156))
    # Huge luminous sun at (168, 114)
    for r, col in ((84, hx("#ffd880")), (62, hx("#ffea9f")), (42, hx("#fff6d4"))):
        p.ellipse(168, 114, r, r, col)
    # Volcanic Badacsony silhouette
    p.poly([(168, 148), (242, 128), (332, 102), (408, 106), (479, 86), (479, 156), (168, 156)], hx("#2b233e"))
    # Deep teal Balaton lake w/ sparkling sun path
    p.sky_bands(0, 156, 479, 214, [hx("#3c6d7b"), hx("#2d5a6c"), hx("#214559")], dither_h=6)
    rng = random.Random(87)
    for y in range(158, 212, 2):
        half = int(20 + (y - 156) * 1.45 + rng.randint(-12, 16))
        p.rect(168 - half, y, 168 + half, y, hx("#ffeaac" if y % 4 == 0 else "#f2b866"))
    # Weathered timber HAL lakeside shack (0..129)
    p.wood_planks(0, 96, 129, 214, [hx("#201826"), hx("#261d2e"), hx("#1b1420")], vertical=True, pitch=12, seed=80)
    p.bevel_rect(12, 74, 110, 98, hx("#f2ebd8"))
    p.sign(28, 78, "HAL", hx("#361e26"), 3)
    # Red-cream striped awning
    for sx in range(0, 142, 14):
        p.poly([(sx, 98), (sx + 10, 98), (sx + 15, 116), (sx + 5, 116)], hx("#8a282e" if (sx // 14) % 2 == 0 else "#e8dcc4"))
    # Warm glowing serving window + chalkboard menu
    p.rect(28, 124, 104, 174, hx("#f4d082"))
    p.rect(108, 128, 122, 164, hx("#282838"))
    p.rect(111, 134, 119, 136, hx("#d6cebe"))
    p.rect(111, 141, 118, 143, hx("#d6cebe"))
    # Weathered wooden pier deck foreground (y:213..269)
    p.rect(0, 213, 479, 269, hx("#1c1728"))
    for px in range(0, 480, 28):
        p.line(px + 6, 213, px - 14, 269, hx("#13101e"), 2)
    # Pier pilings right
    for bx in (402, 444):
        p.bevel_rect(bx, 186, bx + 11, 224, hx("#261f30"))
    # Wooden pier table center-right (216..309, 189)
    p.rect(216, 189, 309, 194, hx("#a27042"))
    p.rect(226, 194, 232, 216, hx("#1b1526"))
    p.rect(294, 194, 300, 216, hx("#1b1526"))
    p.save("halasbode")


def make_homokvar() -> None:
    p = Painter()
    p.sky_bands(0, 0, 479, 98, [hx("#54688c"), hx("#7688a6"), hx("#c8a882"), hx("#f0ce96")], dither_h=10)
    p.clouds(0, 479, 16, 68, hx("#fff2d2"), hx("#ebd2aa"), hx("#a4a2b8"), seed=15, count=7, clip=(0, 0, 479, 98))
    p.poly([(0, 98), (94, 80), (190, 96), (272, 92), (370, 74), (479, 90), (479, 102), (0, 102)], hx("#545b7c"))
    # Sparkling summer lake + 2 tiny white sailboats
    p.sky_bands(0, 102, 479, 152, [hx("#48889a"), hx("#367488"), hx("#285d72")], dither_h=6)
    rng = random.Random(16)
    for _ in range(52):
        rx = rng.randint(0, 460)
        ry = rng.randint(104, 150)
        p.rect(rx, ry, rx + rng.randint(5, 16), ry, hx("#f2e6c0"))
    for sx, sy in ((210, 108), (384, 114)):
        p.poly([(sx, sy), (sx, sy - 11), (sx + 7, sy)], hx("#f4eee0"))
        p.rect(sx - 4, sy, sx + 8, sy + 2, hx("#7c463c"))
    # Warm textured sand beach foreground
    p.rect(0, 152, 479, 269, hx("#d6b274"))
    p.rect(0, 152, 479, 166, hx("#c69e62"))
    for _ in range(44):
        sx = rng.randint(4, 474)
        sy = rng.randint(168, 264)
        p.rect(sx, sy, sx + 2, sy, hx("#be9860" if _ % 2 else "#ebd096"))
    # Sunbathing figure far right on striped towel (hair, swimwear, arms, legs)
    p.rect(366, 174, 444, 192, hx("#b84c52"))
    for tx in (384, 404, 424):
        p.rect(tx, 174, tx + 6, 192, hx("#ece6d8"))
    # Legs + feet right
    p.rect(420, 178, 438, 182, hx("#cf9570"))
    p.rect(420, 184, 438, 188, hx("#cf9570"))
    # Swimwear torso + arms + head + dark hair cap
    p.rect(396, 177, 420, 189, hx("#365a7e"))
    p.rect(406, 177, 412, 189, hx("#4e78a0"))
    p.rect(394, 175, 412, 177, hx("#d49c78"))
    p.rect(394, 189, 412, 191, hx("#d49c78"))
    p.ellipse(387, 183, 6, 5, hx("#d49c78"))
    p.rect(381, 178, 389, 183, hx("#4c3228"))
    p.rect(380, 181, 385, 187, hx("#4c3228"))
    # Distant standing father & child left (hair, trunks/swimsuit, arms, legs)
    p.rect(49, 162, 53, 174, hx("#c8906e"))
    p.rect(55, 162, 59, 174, hx("#c8906e"))
    p.rect(48, 154, 60, 163, hx("#3a4a66"))
    p.rect(48, 140, 60, 154, hx("#d49e7c"))
    p.rect(46, 141, 48, 154, hx("#c8906e"))
    p.rect(60, 141, 62, 153, hx("#c8906e"))
    p.rect(52, 137, 56, 140, hx("#c8906e"))
    p.ellipse(54, 133, 5, 5, hx("#d49e7c"))
    p.rect(49, 128, 59, 132, hx("#4e3a2e"))
    # Child right of father
    p.rect(89, 166, 91, 174, hx("#d09a78"))
    p.rect(93, 166, 95, 174, hx("#d09a78"))
    p.rect(88, 154, 96, 166, hx("#c25a5a"))
    p.rect(86, 155, 88, 163, hx("#d8a684"))
    p.rect(96, 155, 98, 163, hx("#d8a684"))
    p.ellipse(92, 149, 4, 4, hx("#d8a684"))
    p.rect(88, 145, 96, 148, hx("#7c5c3e"))
    # Ribbed blue plastic beach bucket left (69..108, 180..219) + seashells
    p.poly([(72, 186), (108, 186), (102, 220), (78, 220)], hx("#3c74b4"))
    p.bevel_rect(70, 181, 110, 186, hx("#5492d2"))
    p.rect(74, 194, 106, 196, hx("#4e88c8"))
    p.rect(76, 206, 104, 208, hx("#4e88c8"))
    p.line(74, 182, 90, 168, hx("#dce0e6"), 1)
    p.line(106, 182, 90, 168, hx("#dce0e6"), 1)
    for shx, shy in ((128, 212), (140, 220), (340, 216)):
        p.ellipse(shx, shy, 3, 2, hx("#f0e4d2"))
    p.save("homokvar")


def make_folyoso() -> None:
    p = Painter()
    p.rect(0, 0, 479, 48, hx("#262b40"))
    p.rect(0, 48, 479, 216, hx("#36425a"))
    # Twilight city silhouette outside long glass corridor
    for bx0, by0, bx1 in [(0, 112, 74), (82, 88, 168), (186, 104, 272), (294, 82, 386), (402, 98, 479)]:
        p.rect(bx0, by0, bx1, 216, hx("#22283e"))
        for wy in range(by0 + 12, 198, 16):
            for wx in range(bx0 + 8, bx1 - 10, 16):
                if (wx + wy) % 3 == 0:
                    p.rect(wx, wy, wx + 6, wy + 7, hx("#52607c"))
    for mx in range(0, 480, 68):
        p.rect(mx, 48, mx + 4, 216, hx("#23273b"))
    p.rect(0, 214, 479, 218, hx("#23273b"))
    # Overhead sconce strips + potted dracaena
    for sx in (80, 240, 380):
        p.rect(sx - 18, 26, sx + 18, 30, hx("#dce6f2"))
        p.warm_pool(sx, 54, 62, 38, hx("#9ab4d2"), 0.14)
    p.potted_plant(28, 218, hx("#4e5266"), [hx("#385a48"), hx("#507a60")], size=1.05, seed=91)
    # Keycard glass door far right (399..465) + reader LED
    p.bevel_rect(399, 64, 465, 216, hx("#5a6c82"))
    p.rect(405, 70, 459, 212, hx("#2f3e54"))
    p.bevel_rect(468, 134, 476, 152, hx("#2c3244"))
    p.rect(471, 140, 473, 142, hx("#e84e4e"))
    # Cool terrazzo floor w/ mullion sheen
    p.persp_floor(216, 269, 240, 114, hx("#202438"), hx("#282e44"), seam=None, scale_u=28, row_k=700)
    p.save("folyoso")


def make_nyaralo() -> None:
    p = Painter()
    # Rich 90s wooden Balaton summer cottage interior
    p.wood_planks(0, 0, 479, 198, [hx("#6c4e3c"), hx("#7a5842"), hx("#604434")], vertical=True, pitch=14, seed=90)
    p.rect(0, 0, 479, 22, hx("#443026"))
    # Overhead wooden ceiling beams
    for bx in (42, 162, 294, 418):
        p.rect(bx, 0, bx + 16, 26, hx("#36251e"))
    # Shadowed doorway hint far left (21..93) -> tiled bathroom glimpsed inside
    p.tile_grid(21, 30, 93, 198, hx("#3a5a68"), hx("#28404a"), tw=12, th=10, seed=92, cracks=0)
    p.rect(21, 30, 93, 198, hx("#141528", 128))
    p.rect(34, 108, 42, 128, hx("#d86670"))  # tiny shampoo bottle
    p.rect(46, 112, 54, 128, hx("#78b4b8"))
    p.bevel_rect(18, 28, 96, 33, hx("#543a2a"))
    # Checkered bed + horse-head wall tapestry
    p.bevel_rect(108, 52, 166, 118, hx("#efe6d4"))
    p.ellipse(137, 84, 14, 18, hx("#6e442c"))
    p.poly([(124, 72), (129, 60), (134, 72)], hx("#6e442c"))
    p.poly([(140, 72), (145, 60), (150, 72)], hx("#6e442c"))
    p.rect(122, 108, 152, 112, hx("#4a8498"))
    # Wide open sunlit terrace doors right (279..456, 30..189)
    p.sky_bands(279, 30, 456, 114, [hx("#6ea0c4"), hx("#a0c8dc"), hx("#d6eaf0")], dither_h=8)
    p.clouds(279, 456, 38, 84, hx("#ffffff"), hx("#e4eef6"), hx("#b8ccdc"), seed=94, count=4, clip=(279, 30, 456, 114))
    p.rect(279, 114, 456, 140, hx("#4e8aa4"))  # lake shimmer
    p.poly([(412, 124), (412, 112), (420, 124)], hx("#f4eee0"))  # tiny sailboat
    p.rect(279, 140, 456, 190, hx("#628a46"))  # sunny garden
    p.branch_tree(318, 152, 74, hx("#4a382c"), [hx("#669244"), hx("#84b054")], seed=95)
    p.branch_tree(428, 152, 82, hx("#4a382c"), [hx("#5a863e"), hx("#7aa64e")], seed=96)
    # Billowing cream lace curtains framing terrace doorway
    p.draped_curtain(279, 30, 314, 189, hx("#fff8ea"), hx("#e6dcc6"), hx("#c6baa0"), folds=4, sway_dir=-1)
    p.draped_curtain(422, 30, 456, 189, hx("#fff8ea"), hx("#e6dcc6"), hx("#c6baa0"), folds=4, sway_dir=1)
    p.bevel_rect(272, 26, 463, 33, hx("#efe4cc"))
    # Wooden table center-left (138..261, 156) w/ horse puzzle & retainer box
    p.bevel_rect(138, 156, 261, 165, hx("#8c5e3a"))
    p.rect(146, 165, 154, 200, hx("#623e24"))
    p.rect(244, 165, 252, 200, hx("#623e24"))
    p.bevel_rect(162, 147, 204, 156, hx("#5488b0"))  # puzzle box
    p.bevel_rect(214, 147, 232, 156, hx("#f0d8e0"))  # retainer case
    p.bevel_rect(240, 140, 252, 156, hx("#84cbd0"))  # hair gel
    # Perspective floorboards + bright diagonal terrace sunlight patch
    p.persp_wood_floor(194, 269, 310, 108, [hx("#6e4c36"), hx("#7c563c"), hx("#62422e")], hx("#422b1e"))
    p.poly([(279, 189), (456, 189), (479, 269), (210, 269)], hx("#ffebb0", 92))
    p.warm_pool(368, 180, 156, 98, hx("#ffeaac"), 0.24)
    p.save("nyaralo")


def make_puszta() -> None:
    p = Painter()
    p.sky_bands(0, 0, 479, 128, [hx("#58527a"), hx("#966c84"), hx("#d68d5e"), hx("#f2c678")], dither_h=12)
    p.clouds(0, 479, 14, 96, hx("#ffebd0"), hx("#f0be88"), hx("#a46e78"), seed=1992, count=8, clip=(0, 0, 479, 128))
    p.ellipse(104, 126, 36, 36, hx("#fff2be"))
    # Distant meadow + golden grass tufts & wildflowers
    p.rect(0, 128, 479, 150, hx("#7c804c"))
    p.rect(0, 150, 479, 269, hx("#5d6834"))
    # Authentic tall wooden gémeskút (sweep well)
    p.line(352, 182, 352, 104, hx("#3f3028"), 4)
    p.line(292, 134, 404, 88, hx("#3a2c24"), 3)
    p.line(398, 91, 398, 148, hx("#2c2220"), 1)
    p.bevel_rect(393, 146, 403, 156, hx("#5a4432"))  # hanging bucket
    p.bevel_rect(334, 174, 368, 186, hx("#6a5646"))  # stone well curb
    # Rustic timber fence
    for fx in range(18, 224, 30):
        p.rect(fx, 166, fx + 4, 182, hx("#5a4432"))
    p.rect(18, 170, 224, 173, hx("#70563f"))
    p.rect(18, 176, 224, 179, hx("#644c36"))
    # Distant grey cattle silhouettes (szürkemarha)
    for gx in (244, 268, 290):
        p.rect(gx, 166, gx + 14, 176, hx("#6e7688"))
        p.rect(gx + 2, 176, gx + 4, 181, hx("#545c6c"))
        p.rect(gx + 10, 176, gx + 12, 181, hx("#545c6c"))
        p.line(gx + 13, 166, gx + 18, 160, hx("#c8c6be"), 1)
        p.line(gx + 12, 166, gx + 15, 160, hx("#c8c6be"), 1)
    # Branching acacia trees & irregular multi-cluster bushes
    p.branch_tree(196, 182, 82, hx("#44342a"), [hx("#6a7a3e"), hx("#8c9a52")], seed=71)
    p.branch_tree(432, 182, 88, hx("#44342a"), [hx("#62723c"), hx("#80904c")], seed=72)
    for bx in (54, 152, 326):
        for ox, oy, rx, ry in ((-8, 0, 9, 5), (0, -4, 11, 6), (8, 0, 8, 5)):
            p.ellipse(bx + ox, 180 + oy, rx, ry, hx("#3e4a2c"))
    # Dusty sandy riding track
    p.rect(0, 198, 479, 228, hx("#a28a5e"))
    p.rect(0, 198, 479, 202, hx("#8c764c"))
    p.rect(0, 226, 479, 232, hx("#7c6844"))
    rng = random.Random(1993)
    for _ in range(38):
        tx = rng.randint(4, 474)
        ty = rng.randint(152, 194)
        p.rect(tx, ty, tx + 1, ty + 3, hx("#445026"))
        if _ % 5 == 0:
            p.rect(tx, ty, tx + 2, ty + 2, hx("#e8c864"))
    p.save("puszta")


def make_iroda() -> None:
    p = Painter()
    p.rect(0, 0, 479, 178, hx("#2c3248"))
    p.rect(0, 0, 479, 18, hx("#1e2234"))
    p.wall_patches(150, 22, 470, 168, hx("#343a54"), seed=82, count=12)
    # Tall rainy office window (exact rect 15..144, 33..159 = 129x126 for ablak_tenger!)
    p.bevel_rect(10, 28, 149, 164, hx("#1e2234"))
    p.sky_bands(15, 33, 144, 122, [hx("#283048"), hx("#343e58"), hx("#424e68")], dither_h=6)
    p.clouds(15, 144, 44, 88, hx("#54627c"), hx("#3c4660"), hx("#2b3248"), seed=83, count=3, clip=(15, 33, 144, 122))
    p.rect(15, 118, 144, 159, hx("#23293e"))
    p.rect(106, 130, 118, 146, hx("#f0bc68"))
    p.rect(78, 33, 81, 159, hx("#22263a"))
    # Radiator under window + potted ficus
    p.bevel_rect(22, 168, 136, 198, hx("#646c80"))
    for rx in range(28, 132, 9):
        p.rect(rx, 172, rx + 2, 194, hx("#444c5e"))
    p.potted_plant(168, 178, hx("#8c5c46"), [hx("#345a3e"), hx("#48744e"), hx("#628e60")], size=1.1, seed=84)
    # Corkboard + wall calendar (321..366, 39..84) + BLEIBE VERBUNDEN poster
    p.bevel_rect(210, 42, 306, 102, hx("#5e422e"))
    p.rect(214, 46, 302, 98, hx("#7c5c42"))
    for nx, ny, nc in [(224, 54, "#f4e07c"), (246, 62, "#f0a4a8"), (272, 52, "#a4d4e0")]:
        p.rect(nx, ny, nx + 16, ny + 14, hx(nc))
    p.bevel_rect(321, 39, 366, 84, hx("#ede5d4"))
    p.rect(321, 39, 366, 52, hx("#c8463e"))
    p.bevel_rect(386, 36, 462, 104, hx("#d86a2c"), drop=2)
    p.rect(412, 46, 434, 68, hx("#fff2dc"))
    p.sign(418, 50, "b", hx("#d86a2c"), 2)
    p.sign(394, 76, "BLEIBE", hx("#fff2dc"), 1)
    p.sign(394, 86, "VERBUNDEN", hx("#ffe0b2"), 1)
    # Ceiling fluorescent lights
    for fx in (176, 318, 432):
        p.rect(fx - 26, 18, fx + 26, 22, hx("#cad4e6"))
    p.persp_floor(178, 269, 240, 100, hx("#202438"), hx("#262b40"), seam=None, scale_u=28, row_k=680)
    p.save("iroda")

    # Acoustic desk partition foreground (iroda_elol.png, y >= 162) w/ mug, perfume flacon & notes
    fg = Painter(VW, VH, "#000000")
    fg.img = Image.new("RGBA", (VW, VH), (0, 0, 0, 0))
    fg.draw = ImageDraw.Draw(fg.img)
    fg.px = fg.img.load()
    fg.rect(0, 162, 479, 269, hx("#1e2236"))
    fg.rect(0, 162, 479, 168, hx("#363d56"))
    fg.bevel_rect(22, 148, 38, 168, hx("#6ca8c8"))  # faceted perfume flacon
    fg.rect(28, 142, 32, 148, hx("#e2dce4"))
    fg.bevel_rect(424, 148, 444, 168, hx("#9c8c7c"))  # ceramic mug
    fg.rect(444, 152, 448, 164, hx("#9c8c7c"))
    fg.bevel_rect(354, 152, 370, 168, hx("#4e566e"))  # pen cup
    fg.line(358, 152, 356, 142, hx("#e07c36"), 2)
    fg.line(364, 152, 367, 140, hx("#68a4c0"), 2)
    fg.save("iroda_elol")

    # Richly painted turquoise sea mirage overlay (exact size 129x126!)
    ab = Painter(129, 126)
    ab.sky_bands(0, 0, 128, 66, [hx("#549ec8"), hx("#84c4dc"), hx("#bce4ec")], dither_h=6)
    ab.clouds(0, 128, 12, 42, hx("#ffffff"), hx("#e4f2f8"), hx("#b0cedc"), seed=88, count=3)
    ab.sky_bands(0, 66, 128, 102, [hx("#2892aa"), hx("#36acc0"), hx("#5cc4cc")], dither_h=4)
    ab.rect(0, 102, 128, 125, hx("#ebd096"))
    ab.line(18, 108, 32, 38, hx("#6c4e36"), 4)
    for ang in (-0.8, -0.3, 0.2, 0.8, 1.5):
        ab.line(32, 38, 32 + math.cos(ang) * 28, 38 + math.sin(ang) * 16, hx("#3f7c46"), 3)
    # Tiny distant seagulls
    for gx, gy in ((86, 30), (96, 38)):
        ab.line(gx - 3, gy, gx, gy + 2, hx("#ffffff"), 1)
        ab.line(gx, gy + 2, gx + 3, gy, hx("#ffffff"), 1)
    ab.save("ablak_tenger")


def make_ora_terem() -> None:
    p = Painter()
    p.rect(0, 0, 479, 192, hx("#3b3448"))
    p.wall_patches(12, 24, 396, 180, hx("#443c52"), seed=98, count=14)
    # Tall misty mullioned windows left w/ burgundy pleated curtains & dark pines outside
    for wx0, wx1 in ((28, 86), (104, 162)):
        p.sky_bands(wx0, 28, wx1, 162, [hx("#546482"), hx("#7688a2")], dither_h=8)
        p.ragged_pine((wx0 + wx1) // 2, 160, 118, hx("#242a3c"), hx("#384258"), seed=wx0)
        p.draped_curtain(wx0 - 8, 26, wx0 + 8, 162, hx("#7a3242"), hx("#5c2432"), hx("#3a1620"), folds=2)
        p.draped_curtain(wx1 - 8, 26, wx1 + 8, 162, hx("#7a3242"), hx("#5c2432"), hx("#3a1620"), folds=2)
    # Triangular bunting + wall clock (312, 60)
    for i, bx in enumerate(range(176, 294, 20)):
        p.poly([(bx, 28), (bx + 14, 28), (bx + 7, 46)], hx("#c44246" if i % 2 == 0 else "#e8c462"))
    p.ellipse(312, 60, 15, 15, hx("#ede5d4"))
    p.ellipse(312, 60, 13, 13, hx("#f8f4e8"))
    # Beveled studio mirror (171..378, 87..183) w/ sheen + wooden ballet barre (y:153)
    p.bevel_rect(168, 84, 381, 186, hx("#443c50"))
    p.rect(171, 87, 378, 183, hx("#6e7e98"))
    p.poly([(196, 87), (228, 87), (190, 183), (171, 183)], hx("#8a9cb4"))
    p.bevel_rect(171, 150, 378, 155, hx("#8c623e"))
    # Bright sunlit open doorway far right (402..459)
    p.rect(402, 54, 459, 192, hx("#ffeaac"))
    p.warm_pool(430, 126, 74, 96, hx("#ffe49e"), 0.20)
    # Scuffed dark dancefloor
    p.persp_floor(192, 269, 240, 118, hx("#211d30"), hx("#282338"), seam=None, scale_u=28, row_k=700)
    p.save("ora_terem")

    fg = Image.new("RGBA", (VW, VH), (0, 0, 0, 0))
    d = ImageDraw.Draw(fg)
    d.rectangle([459, 50, 479, 206], fill=hx("#3a2834"))
    d.rectangle([459, 50, 461, 206], fill=hx("#543b48"))
    fg.save(os.path.join(SCENES_DIR, "ora_ajto_fg.png"), optimize=True)


def make_fius_szoba() -> None:
    p = Painter()
    p.wood_planks(0, 0, 479, 232, [hx("#342428"), hx("#3e2a2e"), hx("#2c1e24")], vertical=True, pitch=18, seed=1993)
    # Warm pleated desk lamp far left
    p.poly([(22, 148), (42, 98), (68, 98), (88, 148)], hx("#e8a64c"))
    p.rect(50, 148, 60, 212, hx("#6e4c36"))
    p.warm_pool(55, 134, 86, 86, hx("#ffcc7a"), 0.26)
    # Shelf of VHS tapes & cartridges far right
    p.bevel_rect(386, 74, 466, 80, hx("#543828"))
    for vx, vc in [(394, "#2c3448"), (406, "#5c3438"), (418, "#344842"), (430, "#4e4434"), (442, "#2c3244")]:
        p.rect(vx, 54, vx + 9, 74, hx(vc))
    # Chunky 1990s CRT TV cabinet (exact 240x156 pure dark screen x:120..359, y:30..185!)
    p.bevel_rect(104, 18, 378, 200, hx("#4e4a5e"), drop=4)
    p.bevel_rect(116, 26, 363, 189, hx("#363344"))
    for ky in (52, 74, 96):
        p.ellipse(368, ky, 5, 5, hx("#686478"))
        p.rect(367, ky - 3, 369, ky, hx("#242230"))
    for sy in range(118, 166, 6):
        p.rect(362, sy, 374, sy + 2, hx("#222030"))
    p.rect(364, 174, 372, 180, hx("#54c878"))  # green power LED
    # Wooden TV stand & floor + coiled joystick wire
    p.bevel_rect(88, 200, 394, 236, hx("#5a3e2c"))
    p.line(268, 200, 294, 236, hx("#181624"), 2)
    p.line(294, 236, 344, 248, hx("#181624"), 2)
    p.rect(0, 232, 479, 269, hx("#241e30"))
    # Restore crisp pure dark CRT screen AFTER all glow passes
    p.rect(120, 30, 359, 185, hx("#0e0c18"))
    p.save("fius_szoba")


def make_tabor_terem() -> None:
    p = Painter()
    p.rect(0, 0, 479, 198, hx("#2c283e"))
    # Brick wall right side
    p.brick_wall(362, 0, 479, 198, [hx("#3e2c36"), hx("#48323e"), hx("#362630")], hx("#241c24"), bw=16, bh=8, seed=101)
    # Painted forest-hill canvas backdrop center
    p.rect(78, 27, 330, 156, hx("#5e6454"))
    p.poly([(78, 156), (138, 118), (218, 134), (288, 108), (330, 128), (330, 156)], hx("#46503e"))
    # Deep crimson pleated stage curtains w/ gold tiebacks & scalloped valance
    p.draped_curtain(52, 18, 104, 178, hx("#9c3040"), hx("#762230"), hx("#4e1420"), folds=4, tie_y=128, tie_col=hx("#d8a846"))
    p.draped_curtain(304, 18, 356, 178, hx("#9c3040"), hx("#762230"), hx("#4e1420"), folds=4, tie_y=128, tie_col=hx("#d8a846"))
    for vx in range(52, 356, 26):
        p.ellipse(vx + 13, 18, 14, 12, hx("#7c2432"))
    # Paper lantern string overhead
    for i, lx in enumerate(range(108, 304, 28)):
        p.ellipse(lx, 42 + (i % 2) * 4, 5, 6, hx(["#d84c48", "#e8c462", "#68a4c0", "#8ac27a"][i % 4]))
    # Wooden stage apron & rolled projection screen bar
    p.bevel_rect(54, 162, 354, 182, hx("#5a3e2e"))
    p.bevel_rect(78, 18, 330, 28, hx("#aaa69e"))
    # Tall bright rainy window right (414..465, 39..162) with real dark mullions
    p.bevel_rect(410, 35, 469, 166, hx("#3a3242"))
    p.sky_bands(414, 39, 465, 162, [hx("#627898"), hx("#96aac2")], dither_h=8)
    p.ragged_pine(438, 160, 96, hx("#2c384e"), hx("#44546e"), seed=102)
    p.rect(439, 39, 441, 162, hx("#3a3242"))
    p.rect(414, 98, 465, 101, hx("#3a3242"))
    # Craft table foreground left (18..87, 195) + retro boombox & clay head
    p.bevel_rect(18, 195, 87, 204, hx("#745238"))
    p.rect(24, 204, 30, 232, hx("#4e3422"))
    p.rect(74, 204, 80, 232, hx("#4e3422"))
    p.bevel_rect(22, 174, 52, 195, hx("#3c4252"))
    p.ellipse(30, 185, 4, 4, hx("#202430"))
    p.ellipse(44, 185, 4, 4, hx("#202430"))
    p.rect(34, 179, 40, 184, hx("#546276"))
    p.persp_wood_floor(182, 269, 240, 108, [hx("#282236"), hx("#302840"), hx("#221c30")], hx("#181424"))
    p.save("tabor_terem")


def make_holland_gep() -> None:
    p = Painter()
    p.rect(0, 0, 479, 218, hx("#222136"))
    p.wall_patches(100, 20, 460, 200, hx("#2b2a42"), seed=110, count=10)
    # Small rainy night window left (18..93, 30..129)
    p.bevel_rect(14, 26, 97, 133, hx("#34344e"))
    p.sky_bands(18, 30, 93, 88, [hx("#12162a"), hx("#1d2642")], dither_h=6)
    p.rect(18, 86, 93, 129, hx("#16192c"))
    p.rect(36, 96, 48, 114, hx("#f0bc68"))
    p.rect(54, 30, 57, 129, hx("#34344e"))
    # Brass desk lamp right
    p.poly([(392, 144), (410, 100), (434, 100), (452, 144)], hx("#d89642"))
    p.rect(418, 144, 426, 218, hx("#7c583c"))
    p.warm_pool(422, 132, 92, 92, hx("#ffc874"), 0.25)
    # Chunky beige secondhand Dutch CRT monitor (exact 240x156 pure dark screen 120..359, 27..182!)
    p.bevel_rect(104, 15, 376, 198, hx("#b8b2a0"), drop=4)
    p.bevel_rect(116, 23, 363, 186, hx("#5c5a52"))
    p.bevel_rect(96, 198, 384, 224, hx("#aea896"))
    p.rect(306, 207, 362, 215, hx("#363544"))  # floppy drive slot
    p.rect(294, 209, 298, 213, hx("#58c872"))  # green LED
    # Wooden desktop + 3 detailed 3.5" floppy disks bottom-left
    p.wood_planks(0, 224, 479, 269, [hx("#48362a"), hx("#523e30")], vertical=False, pitch=12, seed=112)
    for fx, fc in ((33, "#365c84"), (69, "#7c3c46"), (105, "#466e4e")):
        p.bevel_rect(fx, 234, fx + 27, 258, hx(fc))
        p.rect(fx + 6, 234, fx + 21, 243, hx("#c8cfd6"))  # silver shutter
        p.rect(fx + 4, 246, fx + 23, 256, hx("#ece6d8"))  # cream label
    p.rect(120, 27, 359, 182, hx("#0e0c18"))
    p.save("holland_gep")


def make_este_otthon() -> None:
    p = Painter()
    p.rect(0, 0, 479, 194, hx("#2c263a"))
    p.wall_patches(10, 18, 468, 184, hx("#352e44"), seed=120, count=14)
    # Rainy indigo window left (27..129, 30..141) + trailing sill plant
    p.bevel_rect(23, 26, 133, 145, hx("#443d54"))
    p.sky_bands(27, 30, 129, 102, [hx("#14192e"), hx("#1e2846"), hx("#283658")], dither_h=6)
    p.clouds(27, 129, 44, 78, hx("#42506e"), hx("#2e3a56"), hx("#1e263e"), seed=121, count=3, clip=(27, 30, 129, 102))
    p.rect(27, 102, 129, 141, hx("#181e32"))
    for wx, wy in ((42, 114), (66, 120), (104, 110)):
        p.rect(wx, wy, wx + 12, wy + 16, hx("#f0be6a"))
    p.rect(76, 30, 80, 141, hx("#443d54"))
    p.bevel_rect(20, 142, 136, 149, hx("#544a62"))
    p.potted_plant(42, 142, hx("#9c5840"), [hx("#3c6844"), hx("#568658")], size=0.6, seed=122)
    # Vintage fabric floor lamp casting clean warm pool onto wall for Bluem's own shadow!
    p.poly([(154, 96), (168, 60), (194, 60), (208, 96)], hx("#e8a84a"))
    p.rect(178, 96, 182, 224, hx("#363042"))
    p.rect(168, 222, 192, 226, hx("#363042"))
    p.warm_pool(226, 126, 142, 106, hx("#ffd280"), 0.25)
    # Ornate wooden gallery frame w/ cream mat & exact 64x48 inner canvas (x:290..353, y:70..117!)
    p.bevel_rect(276, 56, 367, 131, hx("#7c5636"), drop=3)
    p.rect(284, 64, 359, 123, hx("#f0eadc"))  # passe-partout mat
    p.rect(290, 70, 353, 117, hx("#ece6d8"))  # inner 64x48 art slot!
    # Cozy tea counter & open wooden shelf far right (378..474)
    p.bevel_rect(378, 152, 474, 158, hx("#9c7048"))
    p.bevel_rect(382, 158, 470, 194, hx("#503c36"))
    p.bevel_rect(396, 136, 412, 152, hx("#6e94a4"))  # kettle
    p.rect(418, 140, 428, 152, hx("#c86848"))  # tea tin
    p.bevel_rect(386, 98, 468, 104, hx("#6e4c36"))
    p.rect(396, 84, 408, 98, hx("#e2be64"))
    p.rect(414, 86, 424, 98, hx("#6c9c78"))
    p.rect(438, 76, 456, 98, hx("#efe4cc"))  # postcard
    p.persp_floor(194, 269, 240, 112, hx("#282236"), hx("#322a40"), seam=None, scale_u=28, row_k=700)
    p.rect(290, 70, 353, 117, hx("#ece6d8"))  # keep exact art canvas pristine
    p.save("este_otthon")


# =========================================================================
# Part-ID Articulated SpriteBuf Painter (1.5x Hand-Shaded Sprites — ZERO black outer outlines!)
# =========================================================================
class SpriteBuf:
    """Pixel part-ID canvas producing directional shading & colored internal occlusion ONLY."""

    def __init__(self, w: int, h: int):
        self.w = w
        self.h = h
        self.grid: dict[tuple[int, int], int] = {}
        self.parts: list[tuple[tuple, bool, str | None]] = []

    def part(self, ramp, back: bool = False, tex: str | None = None) -> int:
        self.parts.append((ramp, back, tex))
        return len(self.parts) - 1

    def capsule(self, x0: float, y0: float, x1: float, y1: float, r: float, pid: int) -> None:
        ix0, ix1 = int(min(x0, x1) - r - 1), int(max(x0, x1) + r + 2)
        iy0, iy1 = int(min(y0, y1) - r - 1), int(max(y0, y1) + r + 2)
        dx, dy = x1 - x0, y1 - y0
        l2 = dx * dx + dy * dy or 1e-6
        rr = r * r
        for y in range(iy0, iy1):
            for x in range(ix0, ix1):
                px, py = x + 0.5, y + 0.5
                t = max(0.0, min(1.0, ((px - x0) * dx + (py - y0) * dy) / l2))
                if (px - x0 - t * dx) ** 2 + (py - y0 - t * dy) ** 2 <= rr:
                    if 0 <= x < self.w and 0 <= y < self.h:
                        self.grid[(x, y)] = pid

    def disc(self, cx: float, cy: float, rx: float, ry: float, pid: int) -> None:
        for y in range(int(cy - ry - 1), int(cy + ry + 2)):
            for x in range(int(cx - rx - 1), int(cx + rx + 2)):
                if ((x + 0.5 - cx) / max(0.5, rx)) ** 2 + ((y + 0.5 - cy) / max(0.5, ry)) ** 2 <= 1.0:
                    if 0 <= x < self.w and 0 <= y < self.h:
                        self.grid[(x, y)] = pid

    def poly(self, pts: list[tuple[float, float]], pid: int) -> None:
        xs = [p[0] for p in pts]
        ys = [p[1] for p in pts]
        for y in range(int(min(ys)), int(max(ys)) + 1):
            for x in range(int(min(xs)), int(max(xs)) + 1):
                px, py = x + 0.5, y + 0.5
                inside = False
                j = len(pts) - 1
                for i in range(len(pts)):
                    xi, yi = pts[i]
                    xj, yj = pts[j]
                    if (yi > py) != (yj > py) and px < (xj - xi) * (py - yi) / (yj - yi + 1e-9) + xi:
                        inside = not inside
                    j = i
                if inside and 0 <= x < self.w and 0 <= y < self.h:
                    self.grid[(x, y)] = pid

    def rect(self, x0: float, y0: float, x1: float, y1: float, pid: int) -> None:
        for y in range(max(0, int(round(y0))), min(self.h, int(round(y1)) + 1)):
            for x in range(max(0, int(round(x0))), min(self.w, int(round(x1)) + 1)):
                self.grid[(x, y)] = pid

    def blit_onto(self, img: Image.Image, ox: int, oy: int = 0) -> None:
        px = img.load()
        for (x, y), pid in self.grid.items():
            ramp, back, tex = self.parts[pid]
            up = self.grid.get((x, y - 1)) == pid
            dn = self.grid.get((x, y + 1)) == pid
            lt = self.grid.get((x - 1, y)) == pid
            rt = self.grid.get((x + 1, y)) == pid
            ti = 2
            if not up or not lt:
                ti = 3
            if not dn or not rt:
                ti = 1
            if back:
                ti -= 1
            # Subtle colored internal seam between overlapping parts (NO black outer outline!)
            for q in ((x, y - 1), (x, y + 1), (x - 1, y), (x + 1, y)):
                o = self.grid.get(q)
                if o is not None and o != pid and o < pid and not back:
                    ti = min(ti, 0 if ramp is self.parts[o][0] else 1)
                    break
            if tex == "rib" and (x % 2 == 0):
                ti -= 1
            elif tex == "stripe" and (y % 4 == 0):
                ti = min(3, ti + 1)
            elif tex == "knit" and ((x + y) % 3 == 0):
                ti -= 1
            elif tex == "strand" and (x % 2 == 0):
                ti -= 1
            px[ox + x, oy + y] = ramp[max(0, min(3, ti))]


def draw_person_hd(
    sheet: Image.Image,
    fx_off: int,
    fw: int,
    fh: int,
    *,
    h: float = 65.0,
    skin: str = "#e4b28e",
    hair: str = "#9a4a2c",
    hair_style: str = "long",
    beard: bool = False,
    glasses: bool = False,
    top: str = "#5e6e50",
    collar: str | None = None,
    pants: str = "#3c506c",
    shoe: str = "#2a2634",
    belt: str | None = None,
    tex: str | None = None,
    phase: float = 0.0,
    walking: bool = False,
    reach: float = 0.0,
    glance: bool = False,
    rear: bool = False,
    curvy: bool = False,
    cap: str | None = None,
    badge: bool = False,
    dress: bool = False,
    child: bool = False,
    mug: bool = False,
) -> None:
    sb = SpriteBuf(fw, fh)
    sc = h / 65.0
    cx = fw / 2.0
    foot_y = fh - 3.0

    r_skin = ramp4(skin)
    r_hair = ramp4(hair)
    r_top = ramp4(top)
    r_pants = ramp4(pants)
    r_shoe = ramp4(shoe)
    r_collar = ramp4(collar) if collar else None
    r_belt = ramp4(belt) if belt else None

    head_r = max(4.2, (5.2 if not child else 5.8) * sc)
    hip_y = foot_y - (26.5 if not child else 19.0) * sc
    sh_y = hip_y - (20.5 if not child else 15.5) * sc
    head_y = sh_y - head_r - 2.6 * sc
    sh_hw = (8.8 if not curvy else 9.8) * sc
    hip_hw = (6.8 if not curvy else 9.2) * sc

    bob = -1.5 if walking and abs(math.sin(phase)) > 0.7 else (0.0 if math.sin(phase) >= 0 or h < 60 else 1.0)
    sh_y += bob
    hip_y += bob
    head_y += bob

    stride = math.sin(phase) * (8.5 if not child else 6.0) * sc if walking else 0.0
    knee_bend_a = (0.35 + max(0.0, math.cos(phase)) * 0.55) if walking else 0.08
    knee_bend_b = (0.35 + max(0.0, -math.cos(phase)) * 0.55) if walking else 0.08

    if rear:
        p_tback = sb.part(r_top, back=True, tex=tex)
        p_top = sb.part(r_top, tex=tex)
        p_pback = sb.part(r_pants, back=True)
        p_pants = sb.part(r_pants)
        p_shoe = sb.part(r_shoe)
        p_skin = sb.part(r_skin)
        p_hair = sb.part(r_hair, tex="strand")
        arm_l_y = sh_y - (11 + math.sin(phase) * 6) * sc
        arm_r_y = sh_y - (11 - math.sin(phase) * 6) * sc
        kl = foot_y - (11 + max(0, math.sin(phase)) * 6) * sc
        kr = foot_y - (11 + max(0, -math.sin(phase)) * 6) * sc
        sb.capsule(cx - sh_hw + 1, sh_y + 1, cx - sh_hw - 2, arm_l_y, 2.2 * sc, p_tback)
        sb.capsule(cx + sh_hw - 1, sh_y + 1, cx + sh_hw + 2, arm_r_y, 2.2 * sc, p_top)
        sb.disc(cx - sh_hw - 2, arm_l_y, 2.0 * sc, 2.0 * sc, p_skin)
        sb.disc(cx + sh_hw + 2, arm_r_y, 2.0 * sc, 2.0 * sc, p_skin)
        sb.capsule(cx - 3.6 * sc, hip_y, cx - 4.5 * sc, kl, 2.6 * sc, p_pback)
        sb.capsule(cx + 3.6 * sc, hip_y, cx + 4.5 * sc, kr, 2.6 * sc, p_pants)
        sb.rect(cx - 6.0 * sc, kl, cx - 2.0 * sc, kl + 3.5, p_shoe)
        sb.rect(cx + 2.0 * sc, kr, cx + 6.0 * sc, kr + 3.5, p_shoe)
        sb.poly([(cx - sh_hw, sh_y), (cx + sh_hw, sh_y), (cx + hip_hw, hip_y + 2), (cx - hip_hw, hip_y + 2)], p_top)
        sb.disc(cx, head_y, head_r, head_r * 1.05, p_hair)
        if hair_style == "pony":
            p_tie = sb.part(ramp4("#c83e42"))
            sb.rect(cx - 2, head_y - 1, cx + 2, head_y + 1, p_tie)
            sb.poly([(cx - 2, head_y + 1), (cx + 2, head_y + 1), (cx + 3, head_y + 11 * sc), (cx - 3, head_y + 11 * sc)], p_hair)
        sb.blit_onto(sheet, fx_off, 0)
        return

    # 1. Far leg (hip -> knee -> ankle -> shaped shoe)
    p_pback = sb.part(r_pants, back=True)
    p_sback = sb.part(r_shoe, back=True)
    hip_f_x = cx - 2.2 * sc
    ankle_fx = cx - 2.6 * sc - stride * 0.9
    knee_fx = (hip_f_x + ankle_fx) * 0.5 + knee_bend_b * 3.8 * sc
    knee_fy = (hip_y + foot_y) * 0.5 - 1.5 * sc
    sb.capsule(hip_f_x, hip_y, knee_fx, knee_fy, 2.9 * sc, p_pback)
    sb.capsule(knee_fx, knee_fy, ankle_fx, foot_y - 3, 2.4 * sc, p_pback)
    sb.poly([(ankle_fx - 2.5 * sc, foot_y - 3), (ankle_fx + 4.8 * sc, foot_y - 1), (ankle_fx + 5.2 * sc, foot_y), (ankle_fx - 2.8 * sc, foot_y)], p_sback)

    # 2. Far arm (shoulder -> elbow -> forearm -> hand)
    p_tback = sb.part(r_top, back=True, tex=tex)
    p_skback = sb.part(r_skin, back=True)
    f_shx = cx + sh_hw * 0.55
    f_elx = f_shx + (stride * 0.4 if walking else 1.5 * sc) + reach * 3.0 * sc
    f_ely = sh_y + (9.5 - reach * 5.0) * sc
    f_hdx = f_elx + (stride * 0.4 if walking else 1.2 * sc) + reach * 5.5 * sc
    f_hdy = f_ely + (9.0 - reach * 6.0) * sc
    sb.capsule(f_shx, sh_y + 1, f_elx, f_ely, 2.2 * sc, p_tback)
    sb.capsule(f_elx, f_ely, f_hdx, f_hdy, 1.9 * sc, p_tback)
    sb.disc(f_hdx, f_hdy, 1.9 * sc, 1.9 * sc, p_skback)

    # 3. Flowing back hair (layered strands behind shoulders)
    p_hback = sb.part(r_hair, back=True, tex="strand")
    if hair_style == "long":
        sb.poly([(cx - head_r - 2, head_y - 1), (cx + head_r * 0.6, head_y), (cx - head_r + 3, sh_y + 16 * sc), (cx - head_r - 3.5, sh_y + 13 * sc)], p_hback)
    elif hair_style == "dreads":
        for ddx in (-5.5, -3.2, -1.0, 1.2, 3.2):
            sb.capsule(cx + ddx * sc, head_y - 2, cx + (ddx - 1.5) * sc, sh_y + 11 * sc, 1.3 * sc, p_hback)
    elif hair_style == "pony":
        sb.poly([(cx - head_r, head_y - 1), (cx - head_r - 6.5 * sc, head_y + 5 * sc), (cx - head_r - 3.5 * sc, head_y + 10 * sc)], p_hback)

    # 4. Near leg + weighted shaped shoe
    p_pants = sb.part(r_pants)
    p_shoe = sb.part(r_shoe)
    hip_nx = cx + 2.0 * sc
    ankle_nx = cx + 2.6 * sc + stride
    knee_nx = (hip_nx + ankle_nx) * 0.5 + knee_bend_a * 4.2 * sc
    knee_ny = (hip_y + foot_y) * 0.5 - 1.5 * sc
    sb.capsule(hip_nx, hip_y, knee_nx, knee_ny, 3.1 * sc, p_pants)
    sb.capsule(knee_nx, knee_ny, ankle_nx, foot_y - 3, 2.5 * sc, p_pants)
    sb.poly([(ankle_nx - 2.6 * sc, foot_y - 3), (ankle_nx + 5.4 * sc, foot_y - 1), (ankle_nx + 5.8 * sc, foot_y), (ankle_nx - 2.8 * sc, foot_y)], p_shoe)

    # 5. Torso (coat/jacket/sweater/dress w/ collar, belt, optional badge)
    p_top = sb.part(r_top, tex=tex)
    if dress:
        sb.poly([(cx - sh_hw, sh_y), (cx + sh_hw, sh_y), (cx + hip_hw + 4 * sc, foot_y - 7 * sc), (cx - hip_hw - 4 * sc, foot_y - 7 * sc)], p_top)
    else:
        sb.poly([(cx - sh_hw, sh_y), (cx + sh_hw, sh_y), (cx + hip_hw, hip_y + 3 * sc), (cx - hip_hw, hip_y + 3 * sc)], p_top)
    if r_collar:
        p_col = sb.part(r_collar)
        sb.poly([(cx - 3.2 * sc, sh_y - 1), (cx + 4.2 * sc, sh_y - 1), (cx + 1.8 * sc, sh_y + 5 * sc)], p_col)
    if r_belt:
        p_blt = sb.part(r_belt)
        sb.rect(cx - hip_hw + 1, hip_y - 2, cx + hip_hw - 1, hip_y + 1, p_blt)
    if badge:
        p_bdg = sb.part(ramp4("#d8c278"))
        sb.rect(cx + 2 * sc, sh_y + 4 * sc, cx + 4.5 * sc, sh_y + 7 * sc, p_bdg)

    # 6. Neck, shaped head, hair crown, beard, glasses
    p_skin = sb.part(r_skin)
    sb.capsule(cx, sh_y + 1, cx + 0.5, head_y + head_r - 1, 2.2 * sc, p_skin)
    sb.disc(cx + 0.6, head_y, head_r, head_r * 1.06, p_skin)
    # Subtle 1-px profile nose bridge (never pointy/cartoonish)
    sb.rect(cx + head_r - 0.6, head_y, cx + head_r + 0.4, head_y + 1.0, p_skin)

    p_hair = sb.part(r_hair, tex="strand")
    sb.disc(cx - 0.4, head_y - head_r * 0.45, head_r * 1.02, head_r * 0.65, p_hair)
    if hair_style == "bob":
        sb.poly([(cx - head_r - 1.5, head_y - 3), (cx - 1, head_y - 3), (cx - 0.5, head_y + head_r + 3), (cx - head_r - 2.5, head_y + head_r + 2)], p_hair)
    elif hair_style == "bun":
        sb.disc(cx - head_r - 0.5, head_y - head_r * 0.55, 3.2 * sc, 3.0 * sc, p_hair)
    elif hair_style == "dreads":
        for ddx in (-4.8, -2.5, -0.5):
            sb.capsule(cx + ddx * sc, head_y - 2, cx + (ddx - 1.0) * sc, sh_y + 6 * sc, 1.3 * sc, p_hair)
    elif hair_style == "short":
        sb.rect(cx - head_r, head_y - head_r, cx + head_r - 1, head_y - 1, p_hair)
    if cap:
        p_cap = sb.part(ramp4(cap))
        sb.disc(cx, head_y - head_r * 0.65, head_r * 1.08, head_r * 0.55, p_cap)
        sb.rect(cx + 0.5, head_y - 2.8, cx + head_r + 4.5, head_y - 1.0, p_cap)
    if beard:
        sb.poly([(cx - 1.0, head_y + 1.5), (cx + head_r + 0.8, head_y + 1.5), (cx + head_r - 0.4, head_y + head_r + 1.8), (cx - 2.0, head_y + head_r + 0.8)], p_hair)

    # 7. Near arm (shoulder -> elbow -> forearm -> hand + optional tea mug)
    n_shx = cx - sh_hw * 0.42
    n_elx = n_shx - (stride * 0.35 if walking else 0.6 * sc) + reach * 4.5 * sc
    n_ely = sh_y + (9.8 - reach * 5.2) * sc
    n_hdx = n_elx + (-stride * 0.35 if walking else 2.2 * sc) + reach * 8.0 * sc
    n_hdy = n_ely + (9.0 - reach * 6.5) * sc
    sb.capsule(n_shx, sh_y + 1, n_elx, n_ely, 2.3 * sc, p_top)
    sb.capsule(n_elx, n_ely, n_hdx, n_hdy, 2.0 * sc, p_top)
    sb.disc(n_hdx, n_hdy, 2.0 * sc, 2.0 * sc, p_skin)
    if mug:
        p_mug = sb.part(ramp4("#ece2cc"))
        sb.rect(n_hdx + 1, n_hdy - 4, n_hdx + 6, n_hdy + 3, p_mug)

    sb.blit_onto(sheet, fx_off, 0)

    # Crisp 1-px expressive eye + glasses glint drawn directly on top
    px = sheet.load()
    ex = int(round(fx_off + cx + (0.6 if glance else 2.7)))
    ey = int(round(head_y - 0.6))
    if 0 <= ex < sheet.width and 0 <= ey < sheet.height:
        px[ex, ey] = hx("#1c1526")
        if ey - 2 >= 0:
            px[ex, ey - 2] = r_hair[0]
            if ex - 1 >= 0:
                px[ex - 1, ey - 2] = r_hair[0]
    if glasses and 0 <= ex + 1 < sheet.width and 0 <= ey < sheet.height:
        px[ex + 1, ey] = hx("#d4e4f2")
        px[ex - 1, ey] = hx("#9eb8ce")


def make_sprites() -> None:
    os.makedirs(SPRITES_DIR, exist_ok=True)

    # 1. bluem_felnott (42x72 x 8)
    fw, fh = 42, 72
    im = Image.new("RGBA", (fw * 8, fh), (0, 0, 0, 0))
    for i in range(8):
        walk = i in (2, 3, 4, 5)
        ph = ((i - 2) / 4.0) * math.tau if walk else (0.0 if i == 0 else math.pi)
        draw_person_hd(im, i * fw, fw, fh, h=64, hair="#a64c2e", hair_style="long", top="#586d4c", collar="#e8e0cc", pants="#3a526e", shoe="#2a2430", belt="#3a2c24", tex="knit", phase=ph, walking=walk, reach=1.0 if i == 6 else 0.0, glance=i == 7)
    im.save(os.path.join(SPRITES_DIR, "bluem_felnott.png"), optimize=True)

    # 2. bluem_ovis (33x51 x 10)
    fw, fh = 33, 51
    im = Image.new("RGBA", (fw * 10, fh), (0, 0, 0, 0))
    for i in range(10):
        walk = i in (2, 3, 4, 5)
        rear = i >= 6
        ph = ((i - 2) / 4.0) * math.tau if walk else (((i - 6) / 4.0) * math.tau if rear else (0.0 if i == 0 else math.pi))
        draw_person_hd(im, i * fw, fw, fh, h=43, hair="#d4bc7c", hair_style="pony", top="#b6424a", collar="#f2ead8", pants="#36445e", shoe="#2c2430", phase=ph, walking=walk, rear=rear, child=True)
    im.save(os.path.join(SPRITES_DIR, "bluem_ovis.png"), optimize=True)

    # 3. bluem_kamasz (36x60 x 6)
    fw, fh = 36, 60
    im = Image.new("RGBA", (fw * 6, fh), (0, 0, 0, 0))
    for i in range(6):
        walk = i >= 2
        ph = ((i - 2) / 4.0) * math.tau if walk else (0.0 if i == 0 else math.pi)
        draw_person_hd(im, i * fw, fw, fh, h=52, hair="#9c7c58", hair_style="long", glasses=True, top="#4a747c", tex="rib", pants="#3a4c64", shoe="#282430", phase=ph, walking=walk)
    im.save(os.path.join(SPRITES_DIR, "bluem_kamasz.png"), optimize=True)

    # 4. anyu (42x72 x 6)
    fw, fh = 42, 72
    im = Image.new("RGBA", (fw * 6, fh), (0, 0, 0, 0))
    for i in range(6):
        walk = i in (2, 3, 4)
        ph = ((i - 2) / 3.0) * math.tau if walk else (0.0 if i == 0 else math.pi)
        draw_person_hd(im, i * fw, fw, fh, h=64, hair="#cca866", hair_style="bob", top="#4a6480", collar="#dcd4be", belt="#2c3a4c", pants="#2f374b", shoe="#221e2c", phase=ph, walking=walk, reach=0.9 if i == 5 else 0.0)
    im.save(os.path.join(SPRITES_DIR, "anyu.png"), optimize=True)

    # 5. or (45x75 x 6: broad Austrian store guard w/ badge, epaulets, belt, peaked cap)
    fw, fh = 45, 75
    im = Image.new("RGBA", (fw * 6, fh), (0, 0, 0, 0))
    for i in range(6):
        walk = i in (2, 3, 4)
        ph = ((i - 2) / 3.0) * math.tau if walk else (0.0 if i == 0 else math.pi)
        draw_person_hd(im, i * fw, fw, fh, h=68, hair="#403434", hair_style="short", top="#2e3e58", collar="#cad4e0", cap="#232f44", belt="#1c1c28", badge=True, pants="#222a3a", shoe="#181622", phase=ph, walking=walk, reach=1.0 if i == 5 else 0.0)
    im.save(os.path.join(SPRITES_DIR, "or.png"), optimize=True)

    # 6. ovono (42x72 x 4)
    fw, fh = 42, 72
    im = Image.new("RGBA", (fw * 4, fh), (0, 0, 0, 0))
    for i in range(4):
        draw_person_hd(im, i * fw, fw, fh, h=64, hair="#5e4032", hair_style="bun", top="#628478", collar="#f2ead8", dress=True, phase=i * 1.4, reach=0.7 if i >= 2 else 0.0)
    im.save(os.path.join(SPRITES_DIR, "ovono.png"), optimize=True)

    # 7. ovisok (33x51 x 6)
    fw, fh = 33, 51
    im = Image.new("RGBA", (fw * 6, fh), (0, 0, 0, 0))
    kids = [("#4a382e", "short", "#4a76a4", "stripe"), ("#9e7c52", "pony", "#c88644", "knit"), ("#32242a", "bob", "#5a8662", None)]
    for k, (hr, hs, tp, tx) in enumerate(kids):
        for f in range(2):
            draw_person_hd(im, (k * 2 + f) * fw, fw, fh, h=42, hair=hr, hair_style=hs, top=tp, tex=tx, pants="#3a4054", phase=f * math.pi, child=True, reach=0.5 if f == 1 else 0.0)
    im.save(os.path.join(SPRITES_DIR, "ovisok.png"), optimize=True)

    # 8. elado (42x72 x 4)
    fw, fh = 42, 72
    im = Image.new("RGBA", (fw * 4, fh), (0, 0, 0, 0))
    for i in range(4):
        draw_person_hd(im, i * fw, fw, fh, h=64, hair="#2d2632", hair_style="bun", top="#763242", collar="#ebe2d2", badge=True, pants="#2c2a3a", phase=i * 1.2, reach=0.6 if i >= 2 else 0.0)
    im.save(os.path.join(SPRITES_DIR, "elado.png"), optimize=True)

    # 9. terrence (45x75 x 5: warm brown skin, shoulder-length dreads, full beard, ribbed sage sweater, mug!)
    fw, fh = 45, 75
    im = Image.new("RGBA", (fw * 5, fh), (0, 0, 0, 0))
    for i in range(5):
        draw_person_hd(im, i * fw, fw, fh, h=67, skin="#b27c5a", hair="#221b1a", hair_style="dreads", beard=True, top="#586a5e", collar="#425048", tex="rib", pants="#344054", shoe="#221e28", phase=i * 1.2, reach=0.65 if i in (2, 3) else 0.0, mug=i in (0, 1, 2, 3))
    im.save(os.path.join(SPRITES_DIR, "terrence.png"), optimize=True)

    # 10. strand (42x66 x 5 backlit Badacsony silhouettes)
    fw, fh = 42, 66
    im = Image.new("RGBA", (fw * 5, fh), (0, 0, 0, 0))
    draw_person_hd(im, 0 * fw, fw, fh, h=60, hair="#68646e", hair_style="short", top="#3c4e64", pants="#2c3448", cap="#4a566a")
    draw_person_hd(im, 1 * fw, fw, fh, h=57, hair="#564a4c", hair_style="bun", top="#744456", dress=True, curvy=True)
    draw_person_hd(im, 2 * fw, fw, fh, h=38, hair="#c8b074", hair_style="pony", top="#a8444e", pants="#a8444e", child=True)
    draw_person_hd(im, 3 * fw, fw, fh, h=62, hair="#3e3434", hair_style="short", top="#c89a78", pants="#385668")
    draw_person_hd(im, 4 * fw, fw, fh, h=60, hair="#c4a668", hair_style="bob", top="#3c6278", pants="#3c6278")
    im.save(os.path.join(SPRITES_DIR, "strand.png"), optimize=True)

    # 11. nyaralo_csalad (42x72 x 4)
    fw, fh = 42, 72
    im = Image.new("RGBA", (fw * 4, fh), (0, 0, 0, 0))
    draw_person_hd(im, 0 * fw, fw, fh, h=51, hair="#d4bc74", hair_style="pony", top="#ece6dc", pants="#6898b8")
    draw_person_hd(im, 1 * fw, fw, fh, h=55, hair="#c89e64", hair_style="long", top="#f0e8e4", pants="#7c98a8")
    draw_person_hd(im, 2 * fw, fw, fh, h=64, hair="#d2b676", hair_style="bob", top="#e8c4c8", pants="#ece6dc")
    draw_person_hd(im, 3 * fw, fw, fh, h=67, hair="#9e8258", hair_style="short", top="#dcd8cc", pants="#546e88")
    im.save(os.path.join(SPRITES_DIR, "nyaralo_csalad.png"), optimize=True)

    # 12. poni (66x54 x 6: detailed chestnut pony w/ saddle/bridle/mane/hooves + shaggy corded black puli!)
    fw, fh = 66, 54
    im = Image.new("RGBA", (fw * 6, fh), (0, 0, 0, 0))
    r_coat = ramp4("#925e3c")
    r_mane = ramp4("#2c1e1d")
    r_sad = ramp4("#583828")
    r_hoof = ramp4("#221e28")
    for i in range(4):
        sb = SpriteBuf(fw, fh)
        p_bback = sb.part(r_coat, back=True)
        p_coat = sb.part(r_coat)
        p_mane = sb.part(r_mane, tex="strand")
        p_sad = sb.part(r_sad)
        p_hoof = sb.part(r_hoof)
        ox, by = fw * 0.5, 30.0 + (-6 if i == 3 else (-3 if i == 1 else 0))
        if i == 0:
            for lx, pid in ((-14, p_bback), (-8, p_coat), (9, p_bback), (15, p_coat)):
                sb.capsule(ox + lx, by + 6, ox + lx, 49, 2.2, pid)
                sb.rect(ox + lx - 2, 48, ox + lx + 2, 51, p_hoof)
        elif i == 1:
            sb.capsule(ox - 12, by + 7, ox - 22, 49, 2.2, p_bback)
            sb.capsule(ox - 7, by + 7, ox - 15, 49, 2.3, p_coat)
            sb.capsule(ox + 10, by + 7, ox + 21, 46, 2.2, p_bback)
            sb.capsule(ox + 14, by + 7, ox + 24, 48, 2.3, p_coat)
        elif i == 2:
            sb.capsule(ox - 12, by + 7, ox - 2, 49, 2.2, p_bback)
            sb.capsule(ox + 11, by + 7, ox + 2, 49, 2.3, p_coat)
        else:
            sb.capsule(ox - 13, by + 7, ox - 25, 42, 2.2, p_bback)
            sb.capsule(ox + 12, by + 7, ox + 25, 40, 2.3, p_coat)
        sb.disc(ox, by, 19, 8.5, p_coat)
        sb.poly([(ox + 10, by - 2), (ox + 22, by - 18), (ox + 28, by - 15), (ox + 18, by + 4)], p_coat)
        sb.disc(ox + 25, by - 16, 7.5, 4.2, p_coat)
        sb.poly([(ox + 19, by - 23), (ox + 23, by - 18), (ox + 18, by - 18)], p_coat)  # ear
        sb.poly([(ox + 12, by - 18), (ox + 19, by - 16), (ox + 14, by - 5), (ox + 8, by - 7)], p_mane)
        sb.poly([(ox - 18, by - 2), (ox - 28, by + 7 + (i % 2) * 2), (ox - 24, by + 13)], p_mane)
        sb.disc(ox, by - 5, 7, 3.8, p_sad)  # leather saddle
        sb.blit_onto(im, i * fw, 0)
    # Shaggy corded black puli (4 run, 5 sit)
    r_puli = ramp4("#1e1c2b")
    for i in (4, 5):
        sb = SpriteBuf(fw, fh)
        p_pu = sb.part(r_puli, tex="strand")
        ox = fw * 0.5
        if i == 4:
            sb.disc(ox, 40, 12, 7.5, p_pu)
            sb.disc(ox + 11, 36, 7.5, 6, p_pu)
            sb.rect(ox - 9, 46, ox - 5, 51, p_pu)
            sb.rect(ox + 7, 46, ox + 11, 51, p_pu)
        else:
            sb.disc(ox, 42, 9, 9, p_pu)
            sb.disc(ox + 6, 32, 7.5, 6, p_pu)
        sb.blit_onto(im, i * fw, 0)
    im.save(os.path.join(SPRITES_DIR, "poni.png"), optimize=True)


def make_contact_sheets(prefix: str) -> None:
    os.makedirs(os.path.dirname(prefix) or ".", exist_ok=True)
    names = [
        "title", "kantin", "auto_hatul", "flida", "ovi_kint", "ovi",
        "konyha", "bomido", "lift", "halasbode", "homokvar", "folyoso",
        "nyaralo", "puszta", "iroda", "ora_terem", "fius_szoba", "tabor_terem",
        "holland_gep", "este_otthon",
    ]
    tw, th = 480, 270
    for chunk_i in range(0, len(names), 8):
        sub = names[chunk_i:chunk_i + 8]
        cols = 2
        rows = (len(sub) + 1) // 2
        sheet = Image.new("RGB", (cols * tw, rows * th), (12, 12, 22))
        for idx, name in enumerate(sub):
            im = Image.open(os.path.join(SCENES_DIR, f"{name}.png")).convert("RGB")
            if im.width != tw or im.height != th:
                im = im.resize((tw, th), Image.NEAREST)
            sheet.paste(im, ((idx % cols) * tw, (idx // cols) * th))
        out = f"{prefix}_scenes_{chunk_i // 8 + 1}.png"
        sheet.save(out)
        print("  contact:", out)

    sp_names = [
        "bluem_felnott", "bluem_ovis", "bluem_kamasz", "anyu",
        "or", "ovono", "ovisok", "elado", "terrence", "strand",
        "nyaralo_csalad", "poni",
    ]
    sh = Image.new("RGBA", (960, len(sp_names) * 84), (56, 62, 82, 255))
    y = 4
    for name in sp_names:
        im = Image.open(os.path.join(SPRITES_DIR, f"{name}.png")).convert("RGBA")
        if im.width > 940:
            im = im.crop((0, 0, 940, im.height))
        sh.paste(im, (10, y), im)
        y += 84
    sp_out = f"{prefix}_sprites.png"
    sh.convert("RGB").save(sp_out)
    print("  contact:", sp_out)


def main() -> None:
    os.makedirs(SCENES_DIR, exist_ok=True)
    os.makedirs(SPRITES_DIR, exist_ok=True)
    make_title()
    make_kantin()
    make_auto_hatul()
    make_auto_oldal()
    make_flida()
    make_ovi_kint()
    make_ovi()
    make_konyha()
    make_bomido()
    make_lift()
    make_halasbode()
    make_homokvar()
    make_folyoso()
    make_nyaralo()
    make_puszta()
    make_iroda()
    make_ora_terem()
    make_fius_szoba()
    make_tabor_terem()
    make_holland_gep()
    make_este_otthon()
    make_sprites()
    print(f"Rendered {len(os.listdir(SCENES_DIR))} scene PNGs and {len(os.listdir(SPRITES_DIR))} sprite sheets.")
    if len(sys.argv) > 1:
        make_contact_sheets(sys.argv[1])


if __name__ == "__main__":
    main()
