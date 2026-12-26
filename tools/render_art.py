#!/usr/bin/env python3
"""Painterly 320x180 pixel-art generator for Sea Garden v10.

Built strictly around docs/kepi-irany.md & docs/PROJEKT.md:
  - Native 320x180 (16:9) scenes & 3/4-stance chunky silhouettes
  - ZERO black sticker outlines on backgrounds/furniture/sprites
  - ZERO global noisy Bayer stipple across flat walls (dither ONLY on soft sky seams & light pools)
  - Deep indigo/plum foreground shadows, calm muted midtones, ONE luminous warm accent per scene
  - Branching trees with sky showing through flat leaf clusters; flat irregular cloud bands
  - Emberforma 1. rész anatomy (head ~1/7, shoulders ~1/3, both arms & legs in 3/4 turn, loose pants)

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

VW, VH = 320, 180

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
    """Clean painterly RGBA pixel canvas (zero forced black outlines)."""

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

    def poly(self, pts, col) -> None:
        self.draw.polygon([(int(round(x)), int(round(y))) for x, y in pts], fill=col)

    def ellipse(self, cx: float, cy: float, rx: float, ry: float, col) -> None:
        self.draw.ellipse([int(cx - rx), int(cy - ry), int(cx + rx), int(cy + ry)], fill=col)

    def line(self, x0: float, y0: float, x1: float, y1: float, col, width: int = 1) -> None:
        self.draw.line([(int(x0), int(y0)), (int(x1), int(y1))], fill=col, width=width)

    def bayer_band(self, x0: int, y0: int, x1: int, y1: int, c_top, c_bot, seam_h: int = 6) -> None:
        """Vertical stepped sky/wall gradient using gentle 2-tone Bayer ONLY at band transitions."""
        total = max(1, y1 - y0)
        for y in range(max(0, y0), min(self.h, y1 + 1)):
            t = (y - y0) / total
            # Snap band transitions gently
            row = BAYER4[y & 3]
            for x in range(max(0, x0), min(self.w, x1 + 1)):
                if seam_h > 0:
                    if t > (row[x & 3] + 0.5) / 16.0:
                        self.px[x, y] = c_bot
                    else:
                        self.px[x, y] = c_top
                else:
                    self.px[x, y] = mix(c_top, c_bot, t)

    def sky_bands(self, x0: int, y0: int, x1: int, y1: int, cols: list, dither_h: int = 7) -> None:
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
        """Flat irregular horizontal cloud bands (kepi-irany.md puszta sky rule), strictly clipped."""
        cx0, cy0, cx1, cy1 = clip if clip else (x0, y0, x1, y1)
        rng = random.Random(seed)
        def crect(rx0, ry0, rx1, ry1, col):
            a0, b0 = max(cx0, int(rx0)), max(cy0, int(ry0))
            a1, b1 = min(cx1, int(rx1)), min(cy1, int(ry1))
            if a1 >= a0 and b1 >= b0:
                self.rect(a0, b0, a1, b1, col)
        for _ in range(count):
            cx = rng.randint(x0 - 12, x1 + 8)
            cy = rng.randint(y0, y1)
            w = rng.randint(24, 64)
            crect(cx - w // 2, cy + 2, cx + w // 2, cy + 3, sh)
            crect(cx - w // 2 + 5, cy, cx + w // 2 - 4, cy + 2, mid)
            for _j in range(rng.randint(2, 4)):
                pw = rng.randint(10, 24)
                px = cx + rng.randint(-w // 3, w // 3)
                ph = rng.randint(2, 4)
                crect(px - pw // 2, cy - ph, px + pw // 2, cy, mid)
                crect(px - pw // 2 + 2, cy - ph, px + pw // 2 - 2, cy - ph + 1, hi)

    def warm_pool(self, cx: float, cy: float, rx: float, ry: float, col, strength: float = 0.28, bayer_edge: bool = True, clip=None) -> None:
        """Smooth feathered radial light tint — ZERO hard cookie-cutter ellipse edges."""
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
                    # Delicate 1-px pixel-art dither feather without hard step jumps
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

    def wall_patches(self, x0: int, y0: int, x1: int, y1: int, col_alt, seed: int = 1, count: int = 18) -> None:
        """Subtle large flat plaster tone patches — NO noisy checkerboard stippling."""
        rng = random.Random(seed)
        for _ in range(count):
            px = rng.randint(x0, x1)
            py = rng.randint(y0, y1)
            pw = rng.randint(10, 32)
            ph = rng.randint(4, 14)
            self.rect(px, py, min(x1, px + pw), min(y1, py + ph), col_alt)

    def branch_tree(self, x: int, foot_y: int, h: int, trunk_col, leaves: list | None, seed: int = 1) -> None:
        """Organic branching tree with sky showing through flat horizontal leaf clusters."""
        rng = random.Random(seed)
        top_y = foot_y - h
        # Slightly curving tapering trunk
        cx = float(x)
        drift = rng.choice([-0.04, 0.03, 0.0, -0.02])
        for y in range(foot_y, top_y, -1):
            t = (foot_y - y) / max(1, h)
            w = max(1, int(round((1.0 - t * 0.75) * max(3, h / 18))))
            self.rect(cx - w / 2, y, cx + w / 2 - 0.5, y, trunk_col)
            if y % 3 == 0:
                cx += drift * 3
        tips = [(int(cx), top_y)]
        # Forked angled branches
        for i in range(rng.randint(4, 7)):
            side = -1 if i % 2 == 0 else 1
            by = foot_y - int(h * rng.uniform(0.42, 0.85))
            bx = int(x + (foot_y - by) * drift)
            blen = rng.randint(int(h * 0.22), int(h * 0.44))
            ex = bx + side * blen
            ey = by - rng.randint(int(blen * 0.25), int(blen * 0.65))
            self.line(bx, by, ex, ey, trunk_col, 2 if blen > 18 else 1)
            tips.append((ex, ey))
            if blen > 14:
                sx = (bx + ex) // 2
                sy = (by + ey) // 2
                ex2 = sx + side * rng.randint(5, 11)
                ey2 = sy - rng.randint(4, 9)
                self.line(sx, sy, ex2, ey2, trunk_col, 1)
                tips.append((ex2, ey2))
        if leaves:
            for tx, ty in tips:
                for _k in range(rng.randint(2, 4)):
                    ox = tx + rng.randint(-10, 10)
                    oy = ty + rng.randint(-4, 4)
                    lw = rng.randint(5, 13)
                    lh = rng.randint(2, 4)
                    c = rng.choice(leaves)
                    self.rect(ox - lw // 2, oy, ox + lw // 2, oy + lh - 1, c)
                    self.rect(ox - lw // 2 + 1, oy, ox + lw // 2 - 1, oy, mix(c, hx("#fff2d4"), 0.16))

    def ragged_pine(self, cx: int, foot_y: int, h: int, col_dark, col_hi, seed: int = 1) -> None:
        """Jagged tiered pine silhouette (határ fenyői rule)."""
        rng = random.Random(seed)
        self.rect(cx - 1, foot_y - 8, cx + 1, foot_y, col_dark)
        tiers = max(5, h // 6)
        for i in range(tiers):
            t = i / tiers
            y = foot_y - 6 - int(t * (h - 6))
            hw = int((1.0 - t * 0.85) * (h * 0.28) + rng.randint(-2, 3))
            hw = max(1, hw)
            self.rect(cx - hw, y - 3, cx + hw, y, col_dark)
            self.rect(cx - hw + 1, y - 3, cx - 1, y - 2, col_hi)
            # Jagged side needles
            self.rect(cx - hw - rng.randint(0, 2), y - 1, cx + hw + rng.randint(0, 2), y, col_dark)

    def persp_floor(self, y0: int, y1: int, vx: int, vy: int, c_a, c_b, seam=None, scale_u: float = 34.0, row_k: float = 650.0, checker: bool = True) -> None:
        for y in range(y0, y1 + 1):
            d = max(1.0, y - vy)
            row = int(row_k / d)
            for x in range(self.w):
                u = (x - vx) * scale_u / d
                col_i = int((u + 800) // 14)
                if checker:
                    c = c_a if (col_i + row) % 2 == 0 else c_b
                else:
                    c = c_a
                if seam is not None:
                    frac_u = ((u + 800) % 14)
                    frac_r = (row_k / d) % 1.0
                    if frac_u < 0.7 or frac_r < 0.08:
                        c = seam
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

    def clip_paste(self, src_img: Image.Image, box: tuple[int, int, int, int]) -> None:
        x0, y0, x1, y1 = box
        crop = src_img.crop((x0, y0, x1, y1))
        self.img.paste(crop, (x0, y0), crop)

    def save(self, name: str, out_dir: str = SCENES_DIR) -> None:
        os.makedirs(out_dir, exist_ok=True)
        path = os.path.join(out_dir, f"{name}.png")
        self.img.save(path, optimize=True)


# =========================================================================
# 21+ Painterly 320x180 Scenes (+ crisp foreground/mirage overlays)
# =========================================================================
def make_title() -> None:
    p = Painter()
    p.sky_bands(0, 0, 319, 108, [hx("#18162b"), hx("#211f3b"), hx("#2b2749"), hx("#362f58")], dither_h=8)
    p.clouds(0, 319, 16, 62, hx("#433c68"), hx("#322c52"), hx("#221e3c"), seed=4, count=8)
    # Distant misty skyline layer
    for x, w, h in ((0, 52, 54), (48, 38, 66), (82, 46, 48), (124, 62, 62), (180, 44, 56), (220, 50, 70), (266, 56, 52)):
        p.rect(x, 128 - h, x + w, 128, hx("#1e1b35"))
    # Midground street buildings flanking solitary warm shopfront
    p.rect(0, 62, 108, 134, hx("#201c34"))
    p.rect(212, 66, 319, 134, hx("#201c34"))
    p.rect(108, 80, 212, 134, hx("#26223c"))
    # Warm distant apartment windows
    for wx, wy in ((18, 76), (34, 76), (76, 94), (242, 82), (274, 82), (288, 102)):
        p.rect(wx, wy, wx + 8, wy + 12, hx("#e8be76"))
        p.rect(wx + 2, wy + 2, wx + 6, wy + 10, hx("#f8dca0"))
    for wx, wy in ((54, 76), (228, 102), (258, 82)):
        p.rect(wx, wy, wx + 8, wy + 12, hx("#2e304e"))
    # Organic street trees positioned in clear space beside lit windows
    p.branch_tree(94, 136, 60, hx("#171428"), [hx("#4c3332"), hx("#684136"), hx("#2e2438")], seed=11)
    p.branch_tree(226, 136, 58, hx("#171428"), [hx("#4c3332"), hx("#764a38"), hx("#2e2438")], seed=12)
    # Single glowing shopfront accent
    p.rect(118, 92, 202, 134, hx("#33232c"))
    p.rect(120, 94, 200, 105, hx("#df7c34"))
    p.sign(136, 97, "BOMIDO", hx("#fff4dc"), 1)
    p.rect(126, 108, 152, 134, hx("#f8d792"))
    p.rect(168, 108, 194, 134, hx("#f8d792"))
    p.rect(155, 110, 165, 134, hx("#e8b664"))
    # Wet indigo street + soft broken golden reflections
    p.rect(0, 134, 319, 179, hx("#141326"))
    p.rect(0, 134, 319, 137, hx("#282542"))
    p.warm_pool(160, 128, 88, 42, hx("#f5b05e"), 0.30)
    rng = random.Random(21)
    for y in range(140, 178, 2):
        w = rng.randint(12, 34)
        p.rect(160 - w + rng.randint(-12, 12), y, 160 + w + rng.randint(-12, 12), y, hx("#c89352", 120))
    for wx in (22, 80, 246, 278):
        for y in range(142, 170, 3):
            p.rect(wx - 4, y, wx + 4, y, hx("#e6be72", 70))
    p.save("title")


def make_kantin() -> None:
    p = Painter()
    # Tall panoramic window wall showing cool overcast autumn park
    p.rect(0, 0, 319, 128, hx("#282c42"))
    p.sky_bands(92, 14, 314, 78, [hx("#546282"), hx("#687898"), hx("#7e8ea8")], dither_h=6)
    p.clouds(92, 314, 22, 54, hx("#94a4be"), hx("#7c8ca6"), hx("#647490"), seed=8, count=5, clip=(92, 14, 314, 78))
    # Soft distant building silhouette & low park wall
    p.rect(92, 74, 314, 108, hx("#3f4c64"))
    p.rect(92, 78, 314, 108, hx("#4e5c6e"))
    p.rect(92, 66, 152, 86, hx("#485670"))
    p.rect(240, 62, 300, 86, hx("#485670"))
    # Branching autumn trees outside
    p.branch_tree(132, 108, 66, hx("#342c34"), [hx("#9c5f34"), hx("#c4843d"), hx("#7d482a")], seed=31)
    p.branch_tree(212, 108, 70, hx("#342c34"), [hx("#8c5230"), hx("#b87c3a"), hx("#cc9a48")], seed=32)
    p.branch_tree(282, 108, 62, hx("#342c34"), [hx("#78482e"), hx("#a66a38")], seed=33)
    # Window mullions (back-to-front crisp calm slate)
    for mx in (90, 164, 238, 312):
        p.rect(mx, 12, mx + 3, 112, hx("#23273b"))
    p.rect(88, 108, 319, 113, hx("#23273b"))
    p.rect(0, 0, 319, 13, hx("#1e2133"))
    # Left wall & BLEIBE SATT orange tile counter
    p.rect(0, 13, 89, 126, hx("#2d3147"))
    p.rect(6, 26, 82, 50, hx("#c8662c"))
    p.rect(12, 31, 28, 45, hx("#f4ead6"))
    p.sign(17, 33, "b", hx("#c8662c"), 2)
    p.sign(36, 32, "BLEIBE", hx("#fff4dc"), 1)
    p.sign(36, 41, "SATT", hx("#ffe0b2"), 1)
    # Serving counter tiled teal-slate
    p.rect(0, 74, 86, 124, hx("#344454"))
    for ty in range(78, 124, 6):
        p.line(0, ty, 85, ty, hx("#283544"))
    for tx in range(8, 86, 10):
        p.line(tx, 76, tx, 123, hx("#283544"))
    p.rect(0, 71, 88, 74, hx("#7c6858"))
    # Silver buffet dishes on counter
    for dx in (16, 36, 56):
        p.rect(dx, 66, dx + 14, 71, hx("#98a4b2"))
        p.rect(dx + 2, 64, dx + 12, 66, hx("#c8d2dc"))
    # Floor perspective cool muted slate
    p.persp_floor(113, 179, 190, 62, hx("#25293d"), hx("#2b3046"), seam=None, scale_u=26, row_k=440)
    # Soft cool window light streaks on floor
    for sx in (104, 178, 250):
        p.poly([(sx, 113), (sx + 48, 113), (sx + 68, 179), (sx + 10, 179)], hx("#7c96b8", 28))
    # Background tables & calm seated colleague silhouettes (tiny, quiet space)
    for tx in (118, 248):
        p.rect(tx - 16, 114, tx + 16, 118, hx("#544848"))
        p.rect(tx - 12, 118, tx - 10, 128, hx("#2a2636"))
        p.rect(tx + 10, 118, tx + 12, 128, hx("#2a2636"))
        p.ellipse(tx - 11, 106, 4, 4, hx("#3a384e"))
        p.rect(tx - 16, 110, tx - 6, 118, hx("#31364c"))
        p.ellipse(tx + 12, 107, 4, 4, hx("#433a4c"))
        p.rect(tx + 7, 111, tx + 17, 118, hx("#3e384e"))
    # Hanging pendant shades (subtle warm glow accents)
    for lx in (134, 212, 286):
        p.line(lx, 0, lx, 34, hx("#1e1f30"))
        p.poly([(lx - 7, 42), (lx - 2, 34), (lx + 2, 34), (lx + 7, 42)], hx("#b88856"))
        p.rect(lx - 4, 42, lx + 4, 43, hx("#f8e2b2"))
        p.warm_pool(lx, 46, 28, 22, hx("#f4c87a"), 0.14)
    # Foreground canteen table & empty chair right beside Bluem's spot
    p.rect(0, 134, 319, 179, hx("#6d6d74"))
    p.rect(0, 134, 319, 136, hx("#8d8b90"))
    p.rect(0, 168, 319, 179, hx("#4a4a54"))
    # Water glass right of bowl spot
    p.rect(202, 128, 214, 146, hx("#6e90a8", 150))
    p.rect(203, 133, 11, 12, hx("#8cb8d0", 140))
    p.rect(204, 129, 2, 15, hx("#d8eef8", 160))
    p.save("kantin")


def make_auto_hatul() -> None:
    p = Painter(fill="#141426")
    # Night windshield opening (clipped view of border road, white car brake lights!)
    win = (28, 16, 292, 112)
    p.sky_bands(win[0], win[1], win[2], 74, [hx("#111327"), hx("#1a1d36"), hx("#252746")], dither_h=6)
    p.clouds(win[0], win[2], 18, 52, hx("#363558"), hx("#282848"), hx("#1c1c36"), seed=19, count=6, clip=(28, 16, 292, 76))
    # Distant misty border ridge
    p.poly([(28, 82), (82, 62), (144, 72), (206, 58), (292, 68), (292, 92), (28, 92)], hx("#1d1b34"))
    # Border pines (határ fenyői)
    for px, ph, sd in ((46, 38, 1), (78, 46, 2), (112, 34, 3), (218, 42, 4), (268, 48, 5)):
        p.ragged_pine(px, 88, ph, hx("#141528"), hx("#232440"), seed=sd)
    # Distant border booth overhang on right
    p.rect(210, 44, 268, 49, hx("#4e4f68"))
    p.rect(210, 44, 268, 46, hx("#9c3c3c"))
    p.rect(222, 49, 256, 86, hx("#2c2a42"))
    p.rect(228, 56, 244, 72, hx("#f2d492"))
    # Wet night asphalt tapering toward vanishing point
    p.poly([(28, 112), (128, 82), (192, 82), (292, 112)], hx("#28283e"))
    for i in range(4):
        yy = 86 + i * 7
        p.rect(159, yy, 161, yy + 3, hx("#949ab2"))
    # White car ahead with strong luminous red brake lights (kepi-irany.md mood!)
    p.rect(142, 74, 178, 88, hx("#7c8498"))
    p.rect(146, 67, 174, 74, hx("#9aa2b4"))
    p.rect(149, 69, 171, 74, hx("#23273a"))
    # Two red brake lights + soft red glow spilling onto wet road
    p.rect(144, 78, 150, 82, hx("#ff4e4c"))
    p.rect(170, 78, 176, 82, hx("#ff4e4c"))
    p.warm_pool(147, 81, 20, 14, hx("#ff4e4c"), 0.36, clip=win)
    p.warm_pool(173, 81, 20, 14, hx("#ff4e4c"), 0.36, clip=win)
    # Soft reflections on wet asphalt
    for y in range(89, 108, 2):
        p.rect(142, y, 152, y, hx("#c83e42", 110))
        p.rect(168, y, 178, y, hx("#c83e42", 110))
    # Car cabin roof, pillars & curved dash
    p.rect(0, 0, 319, 16, hx("#141424"))
    p.poly([(0, 16), (28, 16), (22, 112), (0, 112)], hx("#181728"))
    p.poly([(292, 16), (319, 16), (319, 112), (298, 112)], hx("#181728"))
    # Rear-view mirror hanging dead center
    p.rect(158, 16, 162, 23, hx("#10101e"))
    p.rect(138, 23, 182, 33, hx("#1c1d30"))
    p.rect(140, 25, 180, 31, hx("#2e3148"))
    # Dashboard curving cleanly below glass
    p.rect(0, 112, 319, 146, hx("#221c2c"))
    p.rect(0, 112, 319, 114, hx("#362e42"))
    # Glowing amber radio dial in center console
    p.rect(142, 128, 178, 140, hx("#151422"))
    p.rect(146, 132, 174, 136, hx("#322c3c"))
    p.rect(150, 133, 166, 135, hx("#efa046"))
    p.warm_pool(158, 134, 24, 14, hx("#efa046"), 0.24)
    # Front seats + realistic shaded Apu (left) & Anyu (right) silhouettes from behind
    # Apu (left x ~ 74): steering wheel right-side peeking cleanly past shoulder!
    p.ellipse(98, 118, 15, 15, hx("#3e3c52"))
    p.ellipse(98, 118, 12, 12, hx("#221c2c"))
    # Seatback left
    p.rect(38, 122, 108, 166, hx("#24223a"))
    p.rect(40, 122, 106, 124, hx("#363350"))
    # Apu shoulders & neck & hair
    p.poly([(44, 138), (47, 122), (56, 112), (73, 108), (90, 112), (99, 122), (102, 138)], hx("#354058"))
    p.rect(68, 101, 78, 111, hx("#7c6258"))
    p.ellipse(73, 94, 10, 11, hx("#383034"))
    p.ellipse(73, 86, 13, 4, hx("#434e5e"))  # subtle cap brim/crown
    # Anyu (right x ~ 244)
    p.rect(210, 122, 282, 166, hx("#24223a"))
    p.rect(212, 122, 280, 124, hx("#363350"))
    p.poly([(218, 138), (221, 122), (230, 112), (246, 108), (262, 112), (271, 122), (274, 138)], hx("#5d313c"))
    p.rect(242, 101, 250, 111, hx("#8d6e62"))
    p.ellipse(246, 95, 9, 10, hx("#54382c"))
    p.ellipse(246, 84, 5, 5, hx("#3e281e"))  # hair bun
    # Cozy dark backseat floor/lap foreground
    p.rect(0, 146, 319, 179, hx("#141322"))
    p.save("auto_hatul")


def make_auto_oldal() -> None:
    p = Painter(fill="#000000")
    p.img = Image.new("RGBA", (VW, VH), (0, 0, 0, 0))
    p.draw = ImageDraw.Draw(p.img)
    p.px = p.img.load()
    # Thick curved dark door frame around left side window opening (x: 24..296, y: 18..146)
    p.rect(0, 0, 319, 18, hx("#151424"))
    p.rect(0, 146, 319, 179, hx("#1a1728"))
    p.rect(0, 18, 24, 146, hx("#151424"))
    p.rect(296, 18, 319, 146, hx("#151424"))
    p.rect(24, 144, 296, 148, hx("#2c283d"))
    # Window crank handle
    p.rect(86, 158, 92, 170, hx("#36334a"))
    p.ellipse(89, 172, 4, 4, hx("#524d68"))
    p.save("auto_oldal_fg")


def make_flida() -> None:
    # Wide 480x180 scrollable street -> glowing store!
    p = Painter(480, 180, fill="#161529")
    # LEFT: Cold indigo rainy Austrian street (0..136)
    p.sky_bands(0, 0, 136, 98, [hx("#15162b"), hx("#1e203d"), hx("#28284e")], dither_h=6)
    p.clouds(0, 136, 10, 56, hx("#3b3a66"), hx("#2a2a50"), hx("#1e1d3b"), seed=7, count=4)
    p.rect(0, 62, 62, 142, hx("#1b1a30"))
    p.rect(62, 54, 136, 142, hx("#222038"))
    for wx, wy in ((16, 76), (34, 76), (76, 72)):
        p.rect(wx, wy, wx + 8, wy + 12, hx("#2d3250"))
    p.rect(100, 72, 108, 84, hx("#f0cb82"))
    # Bare wet tree / signpost at x:40 where tied stray dog sits
    p.branch_tree(40, 142, 68, hx("#151424"), None, seed=40)
    # Pink-coral glowing neon FLIDA sign above glass entrance (124..144)
    p.rect(134, 24, 198, 44, hx("#381f38"))
    p.sign(144, 29, "FLIDA", hx("#ff78ae"), 2)
    p.warm_pool(166, 36, 48, 32, hx("#ff6ca8"), 0.30)
    # Wet street sidewalk + broken pink reflections
    p.rect(0, 142, 136, 179, hx("#16162a"))
    p.rect(0, 142, 136, 145, hx("#2a2b46"))
    # RIGHT: Warm luminous cosmetics drugstore interior (136..479)
    p.rect(136, 0, 479, 142, hx("#3a2b36"))
    p.rect(136, 0, 479, 16, hx("#291e28"))
    p.wall_patches(144, 18, 470, 136, hx("#43323f"), seed=55, count=14)
    # Glass door mullions dividing rain from warm interior
    p.rect(134, 16, 138, 142, hx("#241b26"))
    p.rect(138, 46, 184, 142, hx("#282136"))
    p.rect(142, 50, 180, 138, hx("#382b40"))
    # Three bright display shelves with colorful jars/bottles
    shelf_cols = [hx("#e0748a"), hx("#76c2c6"), hx("#f0c874"), hx("#e89a66"), hx("#8ea6dc"), hx("#f2e4cf")]
    rng = random.Random(101)
    for bay in range(3):
        bx = 200 + bay * 52
        p.rect(bx, 54, bx + 44, 138, hx("#2a1e28"))
        for row_i in range(4):
            ry = 72 + row_i * 20
            p.rect(bx + 2, ry, bx + 42, ry + 2, hx("#b88e7c"))
            for bi in range(6):
                jx = bx + 4 + bi * 6
                jh = rng.randint(8, 13)
                c = rng.choice(shelf_cols)
                p.rect(jx, ry - jh, jx + 4, ry - 1, c)
                p.rect(jx + 1, ry - jh, jx + 2, ry - jh + 2, mix(c, hx("#fff6e4"), 0.45))
    # Right pink-gold illuminated tester vitrine (370..464)
    p.rect(368, 52, 468, 138, hx("#4a2f3c"))
    p.rect(374, 58, 462, 106, hx("#f8d8e0"))
    p.rect(374, 106, 462, 138, hx("#6c4a52"))
    p.rect(374, 104, 462, 107, hx("#f0c8b4"))
    for bi in range(6):
        vx = 382 + bi * 13
        c = shelf_cols[bi % len(shelf_cols)]
        p.rect(vx, 84, vx + 8, 103, c)
        p.rect(vx + 2, 79, vx + 6, 84, hx("#e8c88c"))
    # Ceiling fluorescent warm strips
    for fx in (224, 294, 412):
        p.rect(fx - 18, 16, fx + 18, 18, hx("#fff2d2"))
        p.warm_pool(fx, 44, 62, 68, hx("#ffd8a6"), 0.24, clip=(136, 16, 479, 142))
    # Checkerboard perspective tile floor inside
    for y in range(142, 180):
        d = max(1.0, y - 82)
        row = int(420 / d)
        for x in range(136, 480):
            u = (x - 300) * 28 / d
            ci = int((u + 600) // 12)
            p.px[x, y] = hx("#392e40") if (ci + row) % 2 == 0 else hx("#504156")
    # Warm light spilling onto floor from vitrine & door
    p.warm_pool(416, 118, 66, 52, hx("#ff9eb8"), 0.22)
    p.warm_pool(160, 148, 38, 22, hx("#ff8eb8"), 0.16)
    p.save("flida")


def make_ovi_kint() -> None:
    p = Painter()
    # Moody violet-indigo banded sky (kepi-irany.md gyárkémények rule)
    p.sky_bands(0, 0, 319, 112, [hx("#1c1a36"), hx("#2b264e"), hx("#433564"), hx("#5c4472")], dither_h=8)
    p.clouds(0, 319, 16, 68, hx("#785c88"), hx("#56406c"), hx("#3a2b50"), seed=15, count=7)
    # Distant misty factory chimneys with soft dotted smoke
    for fx, fw in ((170, 8), (186, 6)):
        p.rect(fx, 56, fx + fw, 112, hx("#27213e"))
        for i in range(10):
            sx = fx + fw + i * 5
            sy = 54 - i * 3 + (i % 2)
            p.rect(sx, sy, sx + 4 + (i // 3), sy + 2, hx("#6d5780", max(35, 160 - i * 13)))
    # Socialist-realist panel blocks
    for bx, bw, by in ((0, 62, 54), (56, 52, 66), (110, 58, 48)):
        p.rect(bx, by, bx + bw, 134, hx("#24243e"))
        for wy in range(by + 8, 126, 12):
            for wx in range(bx + 6, bx + bw - 8, 11):
                lit = (wx * 7 + wy * 3) % 11 == 0
                p.rect(wx, wy, wx + 6, wy + 7, hx("#f4cf86") if lit else hx("#323452"))
    # Bare branching yard tree left
    p.branch_tree(44, 136, 68, hx("#181628"), None, seed=24)
    # Climbable red metal rocket jungle gym (center x=88, ladder y=80..136)
    rx = 88
    p.poly([(rx, 46), (rx - 10, 74), (rx + 10, 74)], hx("#8e323c"))
    p.rect(rx - 10, 74, rx + 10, 136, hx("#7c2c38"))
    p.rect(rx - 10, 74, rx - 6, 136, hx("#a8404a"))  # soft side highlight
    p.rect(rx - 10, 72, rx + 10, 78, hx("#d6d0c8"))  # white nose stripe
    p.ellipse(rx, 64, 3, 3, hx("#54789c"))  # porthole
    # Fins
    p.poly([(rx - 10, 112), (rx - 18, 136), (rx - 10, 136)], hx("#68222e"))
    p.poly([(rx + 10, 112), (rx + 18, 136), (rx + 10, 136)], hx("#68222e"))
    # Crisp horizontal white ladder rungs
    for ry in range(84, 134, 8):
        p.rect(rx - 6, ry, rx + 6, ry + 1, hx("#e8e2d8"))
    # Low warm-lit ÓVODA building right (x: 184..319)
    p.rect(184, 82, 319, 138, hx("#36304c"))
    p.rect(184, 80, 319, 83, hx("#4e4668"))
    # Upper dark windows
    for wx in (198, 238, 278):
        p.rect(wx, 90, wx + 22, 102, hx("#2c3252"))
    # Warm left window (lonely child peeks out at x:204..226, y:108..130!)
    p.rect(200, 108, 228, 132, hx("#f8dba0"))
    p.rect(213, 108, 215, 132, hx("#463844"))
    # Warm entrance door & ÓVODA sign
    p.rect(236, 102, 266, 110, hx("#3f4e68"))
    p.sign(241, 104, "ÓVODA", hx("#f2ead8"), 1)
    p.rect(240, 110, 262, 138, hx("#6d4e3c"))
    p.rect(243, 113, 259, 134, hx("#f8dca2"))
    # Right warm window
    p.rect(274, 108, 304, 132, hx("#f6d28c"))
    p.rect(288, 108, 290, 132, hx("#463844"))
    # Sandbox center-left (124..160, 130..142)
    p.rect(124, 130, 160, 141, hx("#4e3a34"))
    p.rect(127, 132, 157, 138, hx("#9c7c52"))
    # Wet courtyard asphalt foreground + warm window spill
    p.rect(0, 136, 319, 179, hx("#18182b"))
    p.rect(0, 136, 319, 139, hx("#2b2944"))
    p.warm_pool(214, 126, 40, 32, hx("#f6c67a"), 0.22)
    p.warm_pool(251, 128, 36, 32, hx("#f6c67a"), 0.20)
    p.warm_pool(289, 126, 36, 32, hx("#f6c67a"), 0.18)
    p.save("ovi_kint")


def make_ovi() -> None:
    p = Painter()
    # Warm overcast 1988 kindergarten wall (muted ochre-sage upper, blue-green wainscot)
    p.rect(0, 0, 319, 88, hx("#86786a"))
    p.wall_patches(0, 12, 319, 84, hx("#7c6e62"), seed=33, count=14)
    p.rect(0, 0, 319, 10, hx("#5c5252"))
    p.rect(0, 88, 319, 132, hx("#3f5662"))
    # Two tall overcast autumn windows
    for wx in (42, 214):
        p.rect(wx, 20, wx + 58, 76, hx("#6d809c"))
        p.clouds(wx, wx + 58, 24, 52, hx("#9eb0c8"), hx("#8296b0"), hx("#687a94"), seed=wx, count=3, clip=(wx, 20, wx + 58, 76))
        p.branch_tree(wx + 22, 78, 42, hx("#3e343a"), [hx("#a86e3c"), hx("#c89448")], seed=wx + 1)
        p.rect(wx + 28, 20, wx + 30, 76, hx("#605858"))
        p.rect(wx - 2, 76, wx + 60, 79, hx("#685e5a"))
        p.warm_pool(wx + 29, 76, 48, 38, hx("#c8d6e8"), 0.14)
    # Small wooden cubby locker row (left-center)
    p.rect(118, 54, 198, 126, hx("#6c4e38"))
    for i in range(4):
        cx = 122 + i * 19
        p.rect(cx, 58, cx + 16, 120, hx("#826042"))
        # Tiny cream picture emblems (sailboat on slot 2!)
        p.rect(cx + 3, 66, cx + 13, 76, hx("#e6dec8"))
        if i == 1:
            p.rect(cx + 4, 72, cx + 12, 75, hx("#4488b0"))
            p.poly([(cx + 8, 67), (cx + 12, 72), (cx + 8, 72)], hx("#3e64b0"))
    # Wooden blocks stacked on floor far-right
    for bx, by, bc in ((266, 128, hx("#b8524c")), (275, 128, hx("#4c7fa6")), (270, 120, hx("#d6a84c"))):
        p.rect(bx, by, bx + 8, by + 7, bc)
    # Warm wooden floor
    p.persp_floor(132, 179, 160, 82, hx("#543d32"), hx("#4c372d"), seam=None, scale_u=28, row_k=400)
    # Cozy woven circle-time rug
    p.ellipse(162, 152, 92, 18, hx("#4f6b64"))
    p.ellipse(162, 152, 82, 14, hx("#637d72"))
    # Little wooden chairs
    for chx in (74, 240):
        p.rect(chx, 122, chx + 16, 126, hx("#7c563a"))
        p.rect(chx, 110, chx + 3, 134, hx("#66442e"))
        p.rect(chx + 13, 122, chx + 16, 134, hx("#66442e"))
    p.save("ovi")


def make_konyha() -> None:
    p = Painter()
    # Moody 1988 evening kitchen (inspired by konyha_fest.py)
    p.rect(0, 0, 319, 80, hx("#363448"))
    p.rect(0, 0, 319, 8, hx("#242234"))
    p.wall_patches(0, 10, 319, 78, hx("#3e3a4e"), seed=77, count=16)
    # Cool blue-slate tiled wainscot (y: 80..134)
    p.rect(0, 80, 319, 134, hx("#3a4658"))
    for ty in range(80, 135, 9):
        p.line(0, ty, 319, ty, hx("#2b3444"))
    for tx in range(0, 320, 11):
        p.line(tx, 80, tx, 134, hx("#2b3444"))
    # Left dark-blue rainy night window + half-curtain
    p.rect(18, 18, 92, 78, hx("#66687c"))
    p.sky_bands(22, 22, 88, 74, [hx("#12162e"), hx("#1b2242"), hx("#263058")], dither_h=5)
    p.rect(22, 46, 88, 74, hx("#14192e"))
    for wx, wy in ((32, 54), (44, 54), (72, 50)):
        p.rect(wx, wy, wx + 4, wy + 6, hx("#f0c678"))
    # Cafe half-curtain across lower third
    for x in range(22, 88):
        shade_c = hx("#cdc4b4") if (x % 4) in (1, 2) else hx("#a49c90")
        p.line(x, 54, x, 73, shade_c)
    p.rect(54, 22, 56, 74, hx("#66687c"))
    p.rect(16, 78, 94, 81, hx("#7c7a88"))
    # Blue vintage credenza / sink counter left
    p.rect(16, 98, 94, 136, hx("#31535c"))
    p.rect(16, 96, 96, 99, hx("#80624a"))
    p.rect(48, 91, 56, 96, hx("#6a7886"))  # faucet
    # Wall shelf w/ jars & retro radio
    p.rect(104, 58, 158, 61, hx("#543828"))
    for i, c in enumerate((hx("#9c3638"), hx("#b0783c"), hx("#4e6e42"))):
        p.rect(108 + i * 8, 50, 114 + i * 8, 58, c)
        p.rect(108 + i * 8, 48, 114 + i * 8, 50, hx("#d8cbb6"))
    p.rect(136, 46, 154, 58, hx("#5a3f2d"))
    p.rect(139, 49, 148, 55, hx("#788088"))
    # 1988 October wall calendar
    p.rect(170, 26, 192, 58, hx("#dcd2be"))
    p.rect(170, 26, 192, 33, hx("#9c363c"))
    for ry in range(36, 56, 4):
        for rx in range(173, 190, 3):
            p.pt(rx, ry, hx("#34303a"))
    # White enamel stove & red polka-dot pot center
    p.rect(120, 96, 166, 134, hx("#b8b6b0"))
    p.rect(120, 96, 166, 98, hx("#d4d0c6"))
    p.rect(126, 108, 160, 128, hx("#2e3340"))
    for kx in (128, 138, 148, 158):
        p.rect(kx, 101, kx + 2, 103, hx("#2a2834"))
    p.rect(134, 86, 152, 96, hx("#b23a3c"))
    p.rect(137, 89, 138, 90, hx("#f2ead8"))
    p.rect(144, 92, 145, 93, hx("#f2ead8"))
    p.rect(148, 88, 149, 89, hx("#f2ead8"))
    # Red-white checkered tablecloth kitchen table right (214..298)
    for ty in range(98, 126, 4):
        for tx in range(214, 298, 4):
            c = hx("#a83e42") if ((tx // 4 + ty // 4) % 2 == 0) else hx("#dcd2bc")
            p.rect(tx, ty, tx + 3, ty + 3, c)
    p.rect(222, 126, 226, 140, hx("#3c261c"))
    p.rect(286, 126, 290, 140, hx("#3c261c"))
    # Perspective linoleum checkerboard floor
    p.persp_floor(134, 179, 160, 88, hx("#2b2938"), hx("#3d2f34"), seam=None, scale_u=28, row_k=440)
    # Single warm golden hanging lamp cone (hero lighting!)
    p.line(238, 0, 238, 34, hx("#1e1a28"))
    p.poly([(222, 46), (233, 34), (243, 34), (254, 46)], hx("#d49a4a"))
    p.rect(230, 46, 246, 48, hx("#fff2c8"))
    p.light_cone(238, 48, 18, 152, 126, hx("#ffcf78"), 0.28)
    p.warm_pool(238, 72, 108, 72, hx("#f4b65e"), 0.24)
    p.save("konyha")


def make_bomido() -> None:
    p = Painter()
    # Warm coral-tinted interior wall
    p.rect(0, 0, 319, 136, hx("#4e3c46"))
    p.rect(0, 0, 319, 14, hx("#2c222e"))
    p.wall_patches(0, 16, 319, 130, hx("#58444e"), seed=62, count=12)
    # Rainy glass entrance far-left + anti-theft gate pillars
    p.rect(6, 32, 54, 136, hx("#22243e"))
    p.clouds(8, 52, 40, 84, hx("#3f4068"), hx("#2e2e52"), hx("#20203a"), seed=10, count=3, clip=(6, 32, 54, 96))
    p.rect(24, 72, 28, 138, hx("#4a5064"))
    p.rect(48, 72, 52, 138, hx("#4a5064"))
    # Glowing coral BOMIDO sign overhead
    p.rect(92, 18, 212, 34, hx("#e07c36"))
    p.sign(126, 22, "BOMIDO", hx("#fff6e4"), 2)
    p.warm_pool(152, 28, 76, 42, hx("#ff9868"), 0.22)
    # Sleek center perfume/cream shelves + tester island
    cols = [hx("#f08892"), hx("#84cbd0"), hx("#f2cc78"), hx("#e8a272"), hx("#c8cce0")]
    rng = random.Random(65)
    for bay in range(2):
        bx = 104 + bay * 56
        p.rect(bx, 48, bx + 48, 132, hx("#342430"))
        for row in range(3):
            ry = 68 + row * 22
            p.rect(bx + 2, ry, bx + 46, ry + 2, hx("#e8c8b6"))
            for i in range(6):
                jx = bx + 4 + i * 7
                jh = rng.randint(10, 14)
                p.rect(jx, ry - jh, jx + 4, ry - 1, rng.choice(cols))
    # Coral tester table center-front
    p.rect(128, 108, 192, 136, hx("#4a2d38"))
    p.rect(124, 105, 196, 109, hx("#f0d8c8"))
    p.rect(136, 98, 144, 105, hx("#f08892"))
    p.rect(152, 95, 160, 105, hx("#84cbd0"))
    p.rect(170, 99, 178, 105, hx("#f2cc78"))
    # Right checkout counter base (clerk stands behind; foreground lip saved separately!)
    p.rect(246, 104, 314, 136, hx("#3f2e3a"))
    p.rect(244, 101, 316, 105, hx("#e2904c"))
    p.rect(256, 88, 274, 101, hx("#485468"))  # register
    p.rect(259, 91, 271, 96, hx("#94e0d8"))
    # Ceiling warm strips
    for fx in (122, 184, 276):
        p.rect(fx - 12, 14, fx + 12, 16, hx("#fff2dc"))
        p.warm_pool(fx, 44, 52, 60, hx("#ffb69a"), 0.18)
    # Perspective polished store floor
    p.persp_floor(136, 179, 160, 76, hx("#2e293c"), hx("#3d354c"), seam=None, scale_u=28, row_k=460)
    p.save("bomido")

    # Separate foreground counter lip so clerk hides naturally behind it
    fg = Image.new("RGBA", (VW, VH), (0, 0, 0, 0))
    crop = p.img.crop((244, 101, 316, 138))
    fg.paste(crop, (244, 101))
    fg.save(os.path.join(SCENES_DIR, "bomido_counter_fg.png"), optimize=True)


def make_lift() -> None:
    p = Painter()
    # Tight brushed steel elevator interior
    p.rect(0, 0, 319, 179, hx("#2e3646"))
    p.rect(58, 12, 262, 148, hx("#3d475a"))
    p.rect(62, 16, 158, 148, hx("#475266"))
    p.rect(162, 16, 258, 148, hx("#424d60"))
    # Elevator center seam
    p.line(160, 14, 160, 148, hx("#262d3b"), 2)
    # Floor button panel right
    p.rect(272, 68, 294, 114, hx("#272d3a"))
    for bi in range(6):
        by = 74 + bi * 6
        p.rect(276, by, 281, by + 3, hx("#f2c872") if bi == 2 else hx("#7e8a9c"))
    # BLEIBE OBEN orange plaque overhead
    p.rect(128, 2, 192, 12, hx("#d87430"))
    p.sign(136, 5, "BLEIBE OBEN", hx("#fff4dc"), 1)
    # Cool fluorescent overhead bar
    p.rect(112, 16, 208, 19, hx("#dff2f4"))
    p.light_cone(160, 19, 92, 160, 128, hx("#c8e2ea"), 0.16)
    # Dark brushed floor
    p.rect(0, 148, 319, 179, hx("#222736"))
    p.rect(58, 148, 262, 151, hx("#546072"))
    p.save("lift")


def make_halasbode() -> None:
    """Visual centerpiece — kepi-irany.md benchmark: blinding golden sun, crisp silhouettes."""
    p = Painter()
    # Warm golden-rose-violet banded summer sunset sky
    p.sky_bands(0, 0, 319, 96, [hx("#62365c"), hx("#9c4e58"), hx("#d47c4c"), hx("#f0ae5a"), hx("#fcd884")], dither_h=7)
    p.clouds(0, 319, 8, 56, hx("#ffe8b0"), hx("#f4a664"), hx("#a65458"), seed=23, count=8)
    # Huge blinding low golden sun (left-center x=112, y=72)
    p.ellipse(112, 76, 48, 44, hx("#fcd47e"))
    p.ellipse(112, 78, 36, 34, hx("#ffeaa8"))
    p.ellipse(112, 80, 24, 22, hx("#fff9dc"))
    # Deep indigo Badacsony hill ridges behind sun
    p.poly([(0, 92), (0, 62), (24, 58), (58, 72), (82, 88), (110, 92)], hx("#3b2848"))
    p.poly([(138, 92), (176, 78), (222, 62), (272, 66), (319, 54), (319, 92)], hx("#352444"))
    # Lake Balaton teal-to-amber water
    p.sky_bands(0, 92, 319, 142, [hx("#548894"), hx("#3d6d7c"), hx("#2b5264")], dither_h=6)
    # Broken golden sun path shimmering down water
    rng = random.Random(88)
    for y in range(94, 140, 2):
        spread = int(14 + (y - 94) * 0.9)
        for _k in range(3):
            w = rng.randint(6, 22)
            x = 112 + rng.randint(-spread, spread) - w // 2
            p.rect(x, y, x + w, y, hx("#fff4cc") if y < 110 else hx("#f6cc76"))
    # Dark foreground wooden HAL shack on left (x: 0..86)
    p.rect(0, 56, 86, 144, hx("#1c1424"))
    p.rect(8, 44, 72, 58, hx("#f4ebd8"))
    p.sign(20, 46, "HAL", hx("#4e1c28"), 2)
    # Striped awning
    for i in range(10):
        c = hx("#7a2634") if i % 2 == 0 else hx("#e6d8be")
        p.poly([(i * 9 - 2, 70), (i * 9 + 7, 70), (i * 9 + 11, 80), (i * 9 + 2, 80)], c)
    # Glowing shack serving window
    p.rect(18, 84, 68, 114, hx("#f6d284"))
    # Hanging dark towel & fishing net silhouettes on wooden wall right
    p.rect(72, 92, 82, 114, hx("#2e2032"))
    # Wooden pier deck foreground (y: 142..179)
    p.rect(0, 142, 319, 179, hx("#1c1526"))
    p.rect(0, 142, 319, 145, hx("#543a44"))  # sunlit rim edge!
    for px in range(18, 320, 24):
        p.line(px, 145, px - 10, 179, hx("#140f1e"))
    # Wooden pier table center-right
    p.rect(144, 126, 206, 130, hx("#2a1e2e"))
    p.rect(144, 126, 206, 127, hx("#b88254"))
    p.rect(152, 130, 156, 146, hx("#181220"))
    p.rect(194, 130, 198, 146, hx("#181220"))
    # Distant wooden mooring posts far-right
    for post_x in (268, 296):
        p.rect(post_x, 128, post_x + 7, 154, hx("#1b1526"))
        p.rect(post_x, 128, post_x + 2, 154, hx("#6d504a"))
    p.save("halasbode")


def make_homokvar() -> None:
    p = Painter()
    # Bright low-angle Balaton shore view from a 4-year-old kneeling on sand
    p.sky_bands(0, 0, 319, 64, [hx("#547094"), hx("#8494ac"), hx("#c8a888"), hx("#f0d296")], dither_h=6)
    p.clouds(0, 319, 8, 42, hx("#fff2cc"), hx("#e6c49c"), hx("#b09ca8"), seed=14, count=5)
    p.poly([(0, 64), (72, 50), (156, 62), (242, 48), (319, 58), (319, 68), (0, 68)], hx("#68708e"))
    # Sparkling lake water
    p.sky_bands(0, 64, 319, 108, [hx("#5896a4"), hx("#427c8c"), hx("#366678")], dither_h=6)
    rng = random.Random(30)
    for y in range(68, 104, 3):
        for _k in range(5):
            rx = rng.randint(10, 300)
            p.rect(rx, y, rx + rng.randint(5, 16), y, hx("#fff0c4", 180))
    # Far sunlit beach strip where Anyu sunbathes on a towel (top-right) & another dad+kid build castle (far-left)
    p.rect(0, 102, 319, 179, hx("#d6b478"))
    p.rect(0, 102, 319, 108, hx("#b89c68"))  # damp shoreline
    p.warm_pool(160, 138, 180, 60, hx("#fff0c2"), 0.14)
    # Distant Anyu sunbathing on striped towel right (x: 244..294)
    p.rect(244, 110, 294, 120, hx("#b84e52"))
    p.rect(254, 110, 260, 120, hx("#f2ead6"))
    p.rect(274, 110, 280, 120, hx("#f2ead6"))
    p.ellipse(258, 114, 5, 4, hx("#d8a07a"))
    p.rect(262, 112, 280, 117, hx("#3c6486"))
    # Distant dad + child building a neat tower left (x: 24..68)
    p.rect(32, 104, 42, 114, hx("#9c7e4e"))
    p.rect(22, 92, 28, 114, hx("#3a4460"))
    p.ellipse(25, 89, 3, 3, hx("#c89270"))
    p.rect(48, 102, 52, 114, hx("#c8524c"))
    p.ellipse(50, 99, 2, 2, hx("#d8a47c"))
    # Blue bucket resting beside sand mound left (x: 46..72, y: 120..146)
    p.poly([(48, 124), (72, 124), (69, 146), (51, 146)], hx("#4272a8"))
    p.rect(48, 122, 72, 125, hx("#6ca0d8"))
    p.line(51, 124, 60, 114, hx("#c8d0dc"), 1)
    p.line(60, 114, 69, 124, hx("#c8d0dc"), 1)
    p.save("homokvar")


def make_folyoso() -> None:
    p = Painter()
    # Cool pale Bleibe corridor with long reflective back glass wall
    p.rect(0, 0, 319, 126, hx("#6a7688"))
    p.rect(0, 0, 319, 16, hx("#4e586a"))
    # Long cool glass window wall spanning behind Bluem (for 4yo reflection!)
    p.rect(18, 28, 248, 126, hx("#7c90a4"))
    p.rect(18, 86, 248, 126, hx("#5c6c82"))
    # Subtle soft sky band reflection inside glass
    p.sky_bands(18, 28, 248, 86, [hx("#8fa4b8"), hx("#7c90a4")], dither_h=6)
    for mx in (18, 76, 134, 192, 248):
        p.rect(mx, 28, mx + 3, 126, hx("#465062"))
    # Cool overhead ceiling lights
    for lx in (64, 152, 240):
        p.rect(lx - 16, 12, lx + 16, 14, hx("#eef6f8"))
    # Glass keycard door on far right (x: 266..310)
    p.rect(266, 42, 310, 126, hx("#4e5c70"))
    p.rect(272, 48, 304, 120, hx("#8ca4b8"))
    # Keycard reader box (x: 256, y: 84)
    p.rect(254, 82, 262, 94, hx("#28303e"))
    p.rect(257, 85, 259, 87, hx("#5ed894"))
    # Smooth pale grey corridor floor
    p.persp_floor(126, 179, 160, 74, hx("#4e5668"), hx("#586274"), seam=None, scale_u=28, row_k=440)
    p.save("folyoso")


def make_nyaralo() -> None:
    p = Painter()
    # Left cooler shadowed interior hallway (where Anyu stands!)
    p.rect(0, 0, 78, 138, hx("#3f4054"))
    p.rect(14, 34, 62, 136, hx("#262436"))
    # Warm sunlit lakeside summer-house room
    p.rect(78, 0, 319, 136, hx("#c8a882"))
    p.wall_patches(84, 14, 196, 128, hx("#bca07a"), seed=17, count=10)
    p.rect(0, 0, 319, 12, hx("#7c624e"))
    # Wide bright open terrace doorway right (x: 186..304, y: 20..126) -> golden garden & lake!
    p.sky_bands(186, 20, 304, 72, [hx("#78b0d0"), hx("#a6d2e4"), hx("#d6ebd8")], dither_h=5)
    p.clouds(186, 304, 24, 50, hx("#fffef4"), hx("#e4f0f4"), hx("#b8d0dc"), seed=44, count=4, clip=(186, 20, 304, 72))
    p.rect(186, 72, 304, 92, hx("#5a96a6"))  # bright lake sliver
    p.rect(186, 92, 304, 126, hx("#7ea65c"))  # sunny garden grass
    p.branch_tree(214, 108, 52, hx("#4c3a2c"), [hx("#6aa24a"), hx("#96c458"), hx("#b8d86c")], seed=45)
    p.branch_tree(286, 110, 56, hx("#4c3a2c"), [hx("#5a9244"), hx("#86b852")], seed=46)
    p.rect(182, 18, 186, 128, hx("#eee8d8"))
    p.rect(304, 18, 308, 128, hx("#eee8d8"))
    # Wooden table center-left with horse puzzle & retainer box
    p.rect(92, 104, 174, 110, hx("#865c3e"))
    p.rect(96, 110, 100, 134, hx("#66442c"))
    p.rect(166, 110, 170, 134, hx("#66442c"))
    p.rect(108, 99, 130, 104, hx("#7ca4c4"))  # puzzle box
    p.rect(142, 99, 152, 104, hx("#f2e4ee"))  # pastel retainer case
    p.rect(158, 95, 164, 104, hx("#6cbcb8"))  # German shower gel bottle
    # Sunlit wood plank floor
    p.persp_floor(126, 179, 220, 62, hx("#9c724c"), hx("#8c6442"), seam=None, scale_u=28, row_k=400)
    # Golden sunlight spilling across floor around German family zone
    p.poly([(186, 126), (304, 126), (319, 179), (146, 179)], hx("#fff2b4", 72))
    p.warm_pool(245, 92, 110, 88, hx("#ffe8a0"), 0.24)
    p.save("nyaralo")


def make_puszta() -> None:
    p = Painter()
    # Flat golden-rose Hungarian puszta sky (kepi-irany.md signature cloud drawing!)
    p.sky_bands(0, 0, 319, 106, [hx("#6e6694"), hx("#a47e94"), hx("#d69a74"), hx("#f2c886")], dither_h=5)
    p.clouds(0, 319, 16, 72, hx("#fff2cc"), hx("#f2ba8c"), hx("#b88284"), seed=52, count=8)
    # Low warm sun far-left
    p.ellipse(76, 86, 18, 16, hx("#ffe8a8"))
    # Flat distant plain & subtle purple-blue far bush ridge
    p.rect(0, 106, 319, 112, hx("#98885e"))
    # Traditional sweep well (gémeskút) silhouette right-center
    p.line(236, 110, 236, 78, hx("#4e3f3c"), 2)
    p.line(208, 92, 260, 70, hx("#4e3f3c"), 2)
    p.line(258, 70, 258, 102, hx("#4e3f3c"), 1)
    # Distant branching poplars & grey cattle silhouettes
    p.branch_tree(134, 109, 44, hx("#54463c"), [hx("#78804a"), hx("#a09652")], seed=53)
    p.branch_tree(290, 110, 50, hx("#54463c"), [hx("#6e7646"), hx("#968e4c")], seed=54)
    for cx in (164, 178, 190):
        p.rect(cx, 104, cx + 8, 109, hx("#686870"))
        p.rect(cx + 1, 109, cx + 2, 111, hx("#686870"))
        p.rect(cx + 6, 109, cx + 7, 111, hx("#686870"))
        p.pt(cx + 9, 102, hx("#9898a2"))  # long horns
    # Warm golden-olive meadow foreground
    p.sky_bands(0, 112, 319, 179, [hx("#8c844a"), hx("#76703e"), hx("#585832")], dither_h=6)
    # Subtle sandy riding track
    p.rect(0, 134, 319, 152, hx("#b89c6a"))
    # Low bush clumps along background edge (NOT cones!)
    for bx in (26, 98, 212):
        for dx, dy, r in ((-5, 0, 5), (0, -3, 6), (6, 0, 4)):
            p.ellipse(bx + dx, 114 + dy, r, r - 1, hx("#545a36"))
    p.save("puszta")


def make_iroda() -> None:
    p = Painter()
    # Cool corporate blue-grey Bleibe office interior
    p.rect(0, 0, 319, 134, hx("#364258"))
    p.rect(0, 0, 319, 14, hx("#242e40"))
    p.wall_patches(0, 16, 319, 128, hx("#3e4a62"), seed=9, count=12)
    # Left tall rainy office window (exact rect 10..96, 22..106 for ablak_tenger mirage overlay!)
    p.sky_bands(10, 22, 96, 106, [hx("#28344e"), hx("#3a4866"), hx("#4c5c7a")], dither_h=6)
    p.clouds(10, 96, 26, 62, hx("#6c7e9c"), hx("#526482"), hx("#3e4e6a"), seed=60, count=4, clip=(10, 22, 96, 68))
    p.rect(10, 68, 96, 106, hx("#222b40"))
    for wx, wy in ((22, 78), (42, 82), (72, 76)):
        p.rect(wx, wy, wx + 6, wy + 8, hx("#e4c07a"))
    p.rect(52, 22, 54, 106, hx("#2a3448"))
    p.rect(8, 106, 98, 109, hx("#2a3448"))
    # Orange BLEIBE VERBUNDEN poster right-center
    p.rect(254, 24, 308, 66, hx("#d66e2c"))
    p.ellipse(281, 35, 6, 6, hx("#fff4dc"))
    p.sign(278, 30, "b", hx("#d66e2c"), 2)
    p.sign(269, 45, "BLEIBE", hx("#fff4dc"), 1)
    p.sign(261, 54, "VERBUNDEN", hx("#fff4dc"), 1)
    # Wall calendar showing Monday (HÉTFŐ)
    p.rect(214, 26, 244, 56, hx("#e6e0d2"))
    p.rect(214, 26, 244, 33, hx("#4e6484"))
    p.sign(220, 28, "HÉT", hx("#fff8ea"), 1)
    p.sign(221, 41, "01", hx("#2c3448"), 2)
    # Potted ficus plant beside window
    p.rect(98, 110, 110, 126, hx("#8c4e3e"))
    p.branch_tree(104, 110, 32, hx("#4c382c"), [hx("#4c7e52"), hx("#68a066")], seed=67)
    # Glass BLEIBE KIND corner back-right
    p.rect(128, 30, 198, 72, hx("#2c4252"))
    p.rect(128, 22, 198, 30, hx("#242e40"))
    p.sign(136, 24, "BLEIBE KIND", hx("#94dce0"), 1)
    p.rect(144, 58, 180, 68, hx("#3a7462"))
    # Cool floor behind cubicle partition
    p.rect(0, 126, 319, 179, hx("#283044"))
    # Overhead fluorescent bars
    for lx in (110, 200, 278):
        p.rect(lx - 18, 12, lx + 18, 14, hx("#d6ecf2"))
    p.save("iroda")

    # Cubicle foreground partition overlay (iroda_elol.png) so 6 colleagues rise cleanly behind it!
    fg = Image.new("RGBA", (VW, VH), (0, 0, 0, 0))
    fd = ImageDraw.Draw(fg)
    fd.rectangle([0, 108, 319, 179], fill=hx("#222a3c"))
    fd.rectangle([0, 106, 319, 109], fill=hx("#6c7a90"))
    # Desk laptop screen edge bottom-center & coffee mug right
    fd.rectangle([282, 134, 304, 152], fill=hx("#dcd2c0"))
    fd.rectangle([304, 138, 308, 148], fill=hx("#dcd2c0"))
    fd.rectangle([284, 136, 302, 138], fill=hx("#543a2c"))
    fg.save(os.path.join(SCENES_DIR, "iroda_elol.png"), optimize=True)

    # Perfume sea/palm/seagull mirage overlay (exact size of office window 86x84)
    mir = Painter(86, 84, fill="#4aa4c8")
    mir.sky_bands(0, 0, 85, 50, [hx("#3c8ec0"), hx("#68bad8"), hx("#a8e2ea")], dither_h=5)
    mir.clouds(0, 85, 8, 30, hx("#fffef4"), hx("#e0f4f8"), hx("#a6d4e2"), seed=9, count=3)
    mir.ellipse(66, 18, 7, 7, hx("#fff2b4"))
    mir.sky_bands(0, 50, 85, 83, [hx("#2886a4"), hx("#1e6e88")], dither_h=4)
    mir.rect(0, 74, 85, 83, hx("#e4c88c"))
    # Curved palm silhouette
    for i in range(18):
        mir.rect(18 + i // 4, 74 - i * 2, 20 + i // 4, 76 - i * 2, hx("#543c2c"))
    for ang in (-2.4, -1.6, -0.7, 0.2):
        for r in range(16):
            fx = int(22 + math.cos(ang) * r)
            fy = int(38 + math.sin(ang) * r + r * r * 0.04)
            mir.rect(fx - 1, fy, fx + 1, fy + 1, hx("#367844"))
    # Little white seagull
    mir.line(48, 22, 52, 20, hx("#fffef4"))
    mir.line(52, 20, 56, 22, hx("#fffef4"))
    mir.save("ablak_tenger")


def make_ora_terem() -> None:
    p = Painter()
    # Small-town theater/gym hall: dusty rose-slate wall, black linoleum floor, bright right doorway
    p.rect(0, 0, 319, 128, hx("#3e384e"))
    p.wall_patches(0, 14, 319, 120, hx("#464058"), seed=81, count=12)
    p.rect(0, 0, 319, 12, hx("#282334"))
    # Tall misty windows left side (18..108)
    for wx in (18, 66):
        p.sky_bands(wx, 22, wx + 36, 98, [hx("#4c5a78"), hx("#687a98")], dither_h=5)
        p.ragged_pine(wx + 18, 98, 52, hx("#2a3048"), hx("#3a4262"), seed=wx)
        # Side velvet drapes
        p.rect(wx - 4, 20, wx + 3, 102, hx("#5e2838"))
        p.rect(wx + 33, 20, wx + 40, 102, hx("#5e2838"))
    # Hanging climbing rope & small bunting flags
    p.line(222, 0, 222, 86, hx("#9c8664"), 2)
    for fx in range(118, 198, 14):
        p.poly([(fx, 26), (fx + 10, 26), (fx + 5, 34)], hx("#c44e56") if (fx // 14) % 2 == 0 else hx("#e4c876"))
    # Tall studio mirror strip behind dancers (114..252, y: 58..122)
    p.rect(114, 56, 252, 124, hx("#54627c"))
    p.rect(116, 58, 250, 122, hx("#62728e"))
    # Subtle diagonal sheen across mirror
    p.poly([(136, 58), (156, 58), (126, 122), (116, 122)], hx("#8498b4", 70))
    # Wooden ballet barre across mirror
    p.rect(114, 102, 252, 104, hx("#86583a"))
    # Bright open doorway on far right (Anyu stands here!)
    p.rect(268, 40, 306, 130, hx("#fce4a4"))
    p.warm_pool(284, 96, 58, 62, hx("#ffd88c"), 0.26)
    # Wall clock above mirror
    p.ellipse(208, 40, 7, 7, hx("#ece6d8"))
    p.line(208, 40, 208, 35, hx("#2c2636"))
    p.line(208, 40, 212, 42, hx("#2c2636"))
    # Black linoleum theater floor
    p.persp_floor(124, 179, 160, 76, hx("#201e2c"), hx("#262334"), seam=None, scale_u=30, row_k=440)
    p.save("ora_terem")

    # Door-leaf foreground right edge (so Anyu stands inside doorway!)
    fg = Image.new("RGBA", (VW, VH), (0, 0, 0, 0))
    fd = ImageDraw.Draw(fg)
    fd.rectangle([306, 36, 319, 134], fill=hx("#382a34"))
    fd.rectangle([306, 36, 308, 134], fill=hx("#644a4c"))
    fg.save(os.path.join(SCENES_DIR, "ora_ajto_fg.png"), optimize=True)


def make_fius_szoba() -> None:
    p = Painter()
    # Warm wood-paneled 1993 living room focused on glowing CRT TV
    p.rect(0, 0, 319, 138, hx("#36262a"))
    for px in range(0, 320, 16):
        p.line(px, 0, px, 138, hx("#2a1e22"))
    # Warm desk lamp glow far left
    p.rect(24, 88, 34, 138, hx("#4e3628"))
    p.poly([(14, 88), (22, 66), (36, 66), (44, 88)], hx("#d89448"))
    p.warm_pool(32, 92, 68, 56, hx("#f6c474"), 0.24)
    # Chunky 1990s CRT TV cabinet centered (exact 160x104 black screen x: 80..240, y: 20..124!)
    p.rect(68, 12, 266, 134, hx("#2c2632"))
    p.rect(70, 14, 264, 132, hx("#48404e"))
    p.rect(78, 18, 242, 126, hx("#1e1a24"))
    p.rect(80, 20, 239, 123, hx("#0e0c18"))  # crisp inner screen slot!
    # Right channel knobs & speaker grille
    for ky in (34, 48, 62):
        p.ellipse(252, ky, 4, 4, hx("#282430"))
        p.rect(251, ky - 2, 253, ky, hx("#7c7686"))
    for gy in range(82, 118, 4):
        p.line(246, gy, 258, gy, hx("#24202c"))
    p.rect(248, 122, 252, 124, hx("#5ce67e"))  # power LED
    # Wooden stand & carpet foreground
    p.rect(58, 134, 276, 154, hx("#4c3224"))
    p.rect(0, 154, 319, 179, hx("#2a1e2e"))
    p.rect(0, 154, 319, 157, hx("#3e2e40"))
    # Trailing joystick cable curving gently down
    p.line(180, 134, 198, 166, hx("#181520"), 2)
    p.line(198, 166, 224, 172, hx("#181520"), 2)
    p.warm_pool(160, 72, 138, 86, hx("#78a4e0"), 0.14)
    p.rect(80, 20, 239, 123, hx("#0e0c18"))  # restore crisp pure dark CRT screen
    p.save("fius_szoba")


def make_tabor_terem() -> None:
    p = Painter()
    # Small-town theater hall w/ painted layered forest backdrop & bright right window
    p.rect(0, 0, 319, 136, hx("#2d2638"))
    # Painted stage proscenium & forest backdrop (x: 44..228, y: 18..112)
    p.rect(40, 14, 232, 114, hx("#542834"))  # crimson side curtains
    p.sky_bands(54, 22, 218, 108, [hx("#283652"), hx("#384c68"), hx("#4e667c")], dither_h=6)
    for tx, th, sd in ((74, 58, 1), (108, 66, 2), (144, 52, 3), (178, 64, 4), (204, 50, 5)):
        p.ragged_pine(tx, 108, th, hx("#1e2e3e"), hx("#324e58"), seed=sd)
    # Wooden stage lip
    p.rect(36, 108, 236, 118, hx("#5a3e2e"))
    p.rect(36, 108, 236, 110, hx("#866044"))
    # Rolled-up cinema screen cylinder mounted above stage (pulled down interactively!)
    p.rect(52, 12, 220, 18, hx("#ded8c8"))
    p.rect(52, 17, 220, 19, hx("#888278"))
    # Bright tall rainy window on far right (276..310, y: 26..108) — coverable by blanket!
    p.sky_bands(276, 26, 310, 108, [hx("#94a8c4"), hx("#b8cce0"), hx("#dae8f0")], dither_h=5)
    p.rect(292, 26, 294, 108, hx("#4e5668"))
    p.warm_pool(286, 76, 68, 74, hx("#c8dcf0"), 0.22)
    # Little wooden craft table foreground-left (clay heads)
    p.rect(12, 130, 58, 136, hx("#6a4a34"))
    p.rect(16, 136, 19, 152, hx("#4c3424"))
    p.rect(51, 136, 54, 152, hx("#4c3424"))
    # Black linoleum hall floor
    p.persp_floor(118, 179, 146, 74, hx("#1d1a28"), hx("#242130"), seam=None, scale_u=28, row_k=440)
    p.save("tabor_terem")


def make_holland_gep() -> None:
    p = Painter()
    # Quiet rainy night bedroom desk with secondhand beige Dutch computer!
    p.rect(0, 0, 319, 132, hx("#26243c"))
    p.wall_patches(0, 12, 319, 124, hx("#2e2a46"), seed=71, count=10)
    # Small rainy night window far-left
    p.sky_bands(14, 22, 66, 92, [hx("#111328"), hx("#1d2040"), hx("#282c54")], dither_h=5)
    p.rect(14, 62, 66, 92, hx("#141628"))
    p.rect(24, 68, 30, 76, hx("#e4b86a"))
    p.rect(39, 22, 41, 92, hx("#1e1b30"))
    # Desk lamp warm glow far-right
    p.rect(278, 86, 286, 132, hx("#4e3f3a"))
    p.poly([(264, 86), (274, 66), (290, 66), (300, 86)], hx("#c88a42"))
    p.warm_pool(282, 88, 66, 54, hx("#f8c878"), 0.24)
    # Beige secondhand CRT monitor (clean 160x104 black screen x: 80..240, y: 18..122!)
    p.rect(68, 10, 252, 130, hx("#9c9684"))
    p.rect(70, 12, 250, 128, hx("#c8c0a8"))
    p.rect(78, 16, 242, 124, hx("#5c584e"))
    p.rect(80, 18, 239, 121, hx("#101424"))  # inner screen!
    # Tiny beige desktop unit & keyboard under desk
    p.rect(64, 130, 256, 148, hx("#b2aa94"))
    p.rect(204, 136, 242, 140, hx("#28262e"))  # floppy drive slot!
    # Desk surface & 3 unlabeled 5.25/3.5 floppy disks laid out cleanly
    p.rect(0, 146, 319, 179, hx("#42302a"))
    p.rect(0, 146, 319, 149, hx("#64483a"))
    for i, dc in enumerate((hx("#365a84"), hx("#8c444c"), hx("#4e7858"))):
        dx = 22 + i * 24
        p.rect(dx, 156, dx + 18, 172, dc)
        p.rect(dx + 4, 156, dx + 14, 161, hx("#b8c0c8"))
        p.rect(dx + 3, 164, dx + 15, 170, hx("#ece4d4"))
    p.save("holland_gep")


def make_este_otthon() -> None:
    p = Painter()
    # Warm quiet rainy evening apartment — space for player's own 32x24 framed art + Bluem's own shadow!
    p.rect(0, 0, 319, 128, hx("#332c44"))
    p.wall_patches(0, 14, 319, 122, hx("#3b334e"), seed=92, count=12)
    p.rect(0, 0, 319, 12, hx("#221e30"))
    # Rainy indigo window left
    p.sky_bands(20, 24, 92, 98, [hx("#141730"), hx("#1e2446"), hx("#28305a")], dither_h=5)
    p.clouds(20, 92, 28, 56, hx("#3b446c"), hx("#2a3256"), hx("#1c223e"), seed=19, count=3, clip=(20, 24, 92, 68))
    p.rect(20, 68, 92, 98, hx("#161a2e"))
    for wx, wy in ((30, 76), (48, 80), (74, 72)):
        p.rect(wx, wy, wx + 6, wy + 8, hx("#e8be72"))
    p.rect(55, 24, 57, 98, hx("#262236"))
    p.rect(18, 98, 94, 101, hx("#4e4252"))
    # Empty wooden picture frame (inner 32x24 EXACT: x: 199..231, y: 51..75!)
    p.rect(195, 47, 235, 79, hx("#6e4c36"))
    p.rect(197, 49, 233, 77, hx("#8c6244"))
    p.rect(199, 51, 230, 74, hx("#ece6d8"))  # player painting goes right here!
    # Cozy tea counter far-right where Terrence stands
    p.rect(254, 98, 314, 130, hx("#4a3838"))
    p.rect(252, 96, 316, 99, hx("#8c664a"))
    p.rect(270, 86, 280, 96, hx("#6e8a9c"))  # kettle
    # Floor lamp center-left casting clean warm pool onto wall for Bluem's own shadow!
    p.line(120, 128, 120, 56, hx("#241e2e"), 2)
    p.poly([(106, 56), (114, 40), (126, 40), (134, 56)], hx("#e2aa56"))
    p.rect(112, 56, 128, 58, hx("#fff2cc"))
    p.warm_pool(168, 86, 98, 72, hx("#f4b864"), 0.28)
    # Warm wooden floor
    p.persp_floor(128, 179, 160, 74, hx("#2c2234"), hx("#362a3e"), seam=None, scale_u=28, row_k=440)
    p.warm_pool(160, 148, 88, 28, hx("#f4b864"), 0.14)
    p.rect(199, 51, 230, 74, hx("#ece6d8"))  # keep framed art canvas clean
    p.save("este_otthon")


# =========================================================================
# 3/4-Stance Organic Sprite Sheets (Emberforma 1. rész — ZERO black outlines)
# =========================================================================
def _limb(p: Painter, x0: float, y0: float, x1: float, y1: float, w: int, col) -> None:
    steps = max(1, int(max(abs(x1 - x0), abs(y1 - y0)) * 1.4))
    r = w / 2.0
    for i in range(steps + 1):
        t = i / steps
        px = x0 + (x1 - x0) * t
        py = y0 + (y1 - y0) * t
        p.rect(px - r + 0.5, py - r + 0.5, px + r - 0.5, py + r - 0.5, col)


def draw_person(
    p: Painter,
    ox: int,
    foot_y: int,
    *,
    h: int = 44,
    skin: str = "#e4b28e",
    hair: str = "#9a4a2c",
    hair_style: str = "long",  # long | bob | bun | dreads | pony | short
    beard: bool = False,
    top: str = "#5e6e50",
    pants: str = "#3c506c",
    shoe: str = "#2a2634",
    phase: float = 0.0,
    walking: bool = False,
    reach: float = 0.0,
    glance: bool = False,
    rear: bool = False,
    curvy: bool = False,
    cap: str | None = None,
    dress: bool = False,
    child: bool = False,
) -> None:
    """Chunky 3/4-stance person (head ~1/7, shoulders ~1/3, loose pants, both arms/legs visible)."""
    sc = h / 44.0
    cx = ox
    c_skin = hx(skin)
    c_skin_sh = shade(c_skin, 0.78)
    c_hair = hx(hair)
    c_hair_hi = shade(c_hair, 1.24)
    c_hair_sh = shade(c_hair, 0.72)
    c_top = hx(top)
    c_top_sh = shade(c_top, 0.76)
    c_top_hi = shade(c_top, 1.18)
    c_pants = hx(pants)
    c_pants_sh = shade(c_pants, 0.74)
    c_shoe = hx(shoe)

    head_r = max(3, int(round((3.4 if not child else 3.8) * sc)))
    hip_y = foot_y - int(round((18.0 if not child else 13.0) * sc))
    sh_y = hip_y - int(round((14.0 if not child else 10.5) * sc))
    head_y = sh_y - head_r - max(1, int(round(1.5 * sc)))
    sh_hw = max(4, int(round((5.8 if not curvy else 6.6) * sc)))
    hip_hw = max(3, int(round((4.6 if not curvy else 6.0) * sc)))

    bob = -1 if walking and abs(math.sin(phase)) > 0.7 else 0
    if not walking:
        bob = 0 if math.sin(phase) >= 0 else 1 if h >= 42 else 0
    sh_y += bob
    hip_y += bob
    head_y += bob

    stride = math.sin(phase) * (5.2 if not child else 3.8) * sc if walking else 0.0
    lift_a = max(0.0, math.cos(phase)) * 1.8 * sc if walking else 0.0
    lift_b = max(0.0, -math.cos(phase)) * 1.8 * sc if walking else 0.0

    if rear:
        # Rear view (e.g. climbing rocket ladder!)
        arm_l_y = sh_y - int(round((8 + math.sin(phase) * 4) * sc))
        arm_r_y = sh_y - int(round((8 - math.sin(phase) * 4) * sc))
        knee_l_y = foot_y - int(round((7 + max(0, math.sin(phase)) * 4) * sc))
        knee_r_y = foot_y - int(round((7 + max(0, -math.sin(phase)) * 4) * sc))
        _limb(p, cx - sh_hw + 1, sh_y + 1, cx - sh_hw - 1, arm_l_y, max(2, int(2.6 * sc)), c_top_sh)
        _limb(p, cx + sh_hw - 1, sh_y + 1, cx + sh_hw + 1, arm_r_y, max(2, int(2.6 * sc)), c_top)
        p.rect(cx - sh_hw - 2, arm_l_y - 1, cx - sh_hw, arm_l_y + 1, c_skin)
        p.rect(cx + sh_hw, arm_r_y - 1, cx + sh_hw + 2, arm_r_y + 1, c_skin)
        _limb(p, cx - 2.5 * sc, hip_y, cx - 3 * sc, knee_l_y, max(2, int(3.4 * sc)), c_pants_sh)
        _limb(p, cx + 2.5 * sc, hip_y, cx + 3 * sc, knee_r_y, max(2, int(3.4 * sc)), c_pants)
        p.rect(cx - 4 * sc, knee_l_y, cx - 1 * sc, knee_l_y + 2, c_shoe)
        p.rect(cx + 1 * sc, knee_r_y, cx + 4 * sc, knee_r_y + 2, c_shoe)
        p.poly([(cx - sh_hw, sh_y), (cx + sh_hw, sh_y), (cx + hip_hw, hip_y), (cx - hip_hw, hip_y)], c_top)
        p.ellipse(cx, head_y, head_r, head_r, c_hair)
        if hair_style == "pony":
            p.rect(cx - 1, head_y - head_r + 1, cx + 1, head_y + head_r + 4, c_hair_sh)
        return

    # Far leg + shoe (slightly recessed & shaded)
    fx_a = cx - 2.2 * sc - stride * 0.9
    _limb(p, cx - 1.5 * sc, hip_y, fx_a, foot_y - 2 - lift_b, max(2, int(3.5 * sc)), c_pants_sh)
    p.rect(fx_a - 2, foot_y - 2 - lift_b, fx_a + 3 * sc, foot_y - lift_b, c_shoe)
    # Far arm
    arm_far_x = cx + sh_hw * 0.6 + (stride * 0.55 if walking else 1.5 * sc) + reach * 4 * sc
    arm_far_y = sh_y + int(round((11.5 - reach * 7.5) * sc))
    _limb(p, cx + sh_hw * 0.55, sh_y + 1, arm_far_x, arm_far_y, max(2, int(2.6 * sc)), c_top_sh)
    p.rect(arm_far_x - 1, arm_far_y - 1, arm_far_x + 1, arm_far_y + 1, c_skin_sh)

    # Flowing hair behind neck/shoulders (for long/dreads/pony)
    if hair_style == "long":
        p.poly([(cx - head_r - 1, head_y - 1), (cx + head_r, head_y), (cx - head_r + 2, sh_y + 10 * sc), (cx - head_r - 2, sh_y + 9 * sc)], c_hair_sh)
    elif hair_style == "dreads":
        for ddx in (-4, -2, 0, 2):
            p.line(cx + ddx * sc - 1, head_y - 1, cx + ddx * sc - 2, sh_y + 6 * sc, c_hair_sh if ddx < 0 else c_hair, max(1, int(1.6 * sc)))
    elif hair_style == "pony":
        p.poly([(cx - head_r, head_y - 1), (cx - head_r - 4 * sc, head_y + 3 * sc), (cx - head_r - 2 * sc, head_y + 6 * sc)], c_hair_sh)

    # Loose near leg + weighted shoe
    fx_b = cx + 1.8 * sc + stride
    _limb(p, cx + 1.6 * sc, hip_y, fx_b, foot_y - 2 - lift_a, max(2, int(3.7 * sc)), c_pants)
    p.rect(fx_b - 2, foot_y - 2 - lift_a, fx_b + 3.5 * sc, foot_y - lift_a, c_shoe)

    # Torso (3/4 shape with waist/hip curve — dress option for ovono/nagyi!)
    if dress:
        p.poly([
            (cx - sh_hw, sh_y),
            (cx + sh_hw, sh_y),
            (cx + hip_hw + 2.5 * sc, foot_y - 5 * sc),
            (cx - hip_hw - 2.5 * sc, foot_y - 5 * sc),
        ], c_top)
        p.rect(cx - sh_hw, sh_y, cx - sh_hw + 2, foot_y - 6 * sc, c_top_sh)
    else:
        p.poly([
            (cx - sh_hw, sh_y),
            (cx + sh_hw, sh_y),
            (cx + hip_hw, hip_y + 2 * sc),
            (cx - hip_hw, hip_y + 2 * sc),
        ], c_top)
        p.rect(cx - sh_hw, sh_y, cx - sh_hw + 2, hip_y + 1 * sc, c_top_sh)
        p.rect(cx + 1, sh_y, cx + sh_hw, sh_y + 2, c_top_hi)

    # Narrow neck + shaded head (one unified form, zero floating pieces!)
    p.rect(cx - 1.3 * sc, head_y + head_r - 1, cx + 1.7 * sc, sh_y + 1, c_skin_sh)
    p.ellipse(cx + 0.4, head_y, head_r, head_r, c_skin)
    p.rect(cx - head_r + 1, head_y - head_r, cx + head_r - 1, head_y - head_r + 2, c_hair)
    if hair_style == "bob":
        p.rect(cx - head_r - 1, head_y - 2, cx - 1, head_y + head_r + 1, c_hair)
    elif hair_style == "bun":
        p.ellipse(cx - head_r + 1, head_y - head_r + 1, max(2, int(2.2 * sc)), max(2, int(2.2 * sc)), c_hair_sh)
    elif hair_style == "dreads":
        p.rect(cx - head_r - 1, head_y - head_r, cx + head_r, head_y - 1, c_hair)
        p.rect(cx - head_r - 1, head_y - 1, cx - 1, sh_y + 2, c_hair_sh)
    elif hair_style == "short":
        p.rect(cx - head_r, head_y - head_r, cx + head_r, head_y - 1, c_hair)
    if hair_style in ("long", "bob", "pony"):
        p.rect(cx - head_r + 1, head_y - head_r, cx + 2, head_y - head_r + 1, c_hair_hi)
    if cap:
        p.rect(cx - head_r - 1, head_y - head_r - 1, cx + head_r + 1, head_y - 2, hx(cap))
        p.rect(cx + 1, head_y - 2, cx + head_r + 3, head_y - 1, shade(hx(cap), 0.72))
    if beard:
        p.rect(cx - 1, head_y + 1, cx + head_r, head_y + head_r, c_hair)
    # Minimal subtle eye dot (shifted back slightly when glancing!)
    ex = cx + (0.2 if glance else 1.8)
    p.pt(int(round(ex)), int(round(head_y - 0.3)), hx("#1e1828"))

    # Near arm (attached at shoulder!)
    arm_near_x = cx - sh_hw * 0.35 + (-stride * 0.65 if walking else 0.5) + reach * 8.0 * sc
    arm_near_y = sh_y + int(round((12.5 - reach * 8.5) * sc))
    _limb(p, cx - sh_hw * 0.45, sh_y + 1, arm_near_x, arm_near_y, max(2, int(2.7 * sc)), c_top_hi if reach > 0.3 else c_top)
    p.rect(arm_near_x - 1, arm_near_y - 1, arm_near_x + 1, arm_near_y + 1, c_skin)


def make_sprites() -> None:
    os.makedirs(SPRITES_DIR, exist_ok=True)

    # 1. bluem_felnott (28x48 x 8 frames: copper hair, moss-olive jacket, loose slate jeans)
    s = Painter(28 * 8, 48, "#000000")
    s.img = Image.new("RGBA", (28 * 8, 48), (0, 0, 0, 0))
    s.draw = ImageDraw.Draw(s.img)
    s.px = s.img.load()
    for i in range(8):
        ox = i * 28 + 14
        walk = i in (2, 3, 4, 5)
        ph = ((i - 2) / 4.0) * math.tau if walk else (0.0 if i == 0 else math.pi)
        draw_person(s, ox, 46, h=43, hair="#a64c2e", hair_style="long", top="#586d4c", pants="#3a526e", shoe="#2a2430", phase=ph, walking=walk, reach=1.0 if i == 6 else 0.0, glance=i == 7)
    s.save("bluem_felnott", SPRITES_DIR)

    # 2. bluem_ovis (22x34 x 10 frames: blonde ponytail, red cardigan, 4 rear climbing frames!)
    s = Painter(22 * 10, 34, "#000000")
    s.img = Image.new("RGBA", (22 * 10, 34), (0, 0, 0, 0))
    s.draw = ImageDraw.Draw(s.img)
    s.px = s.img.load()
    for i in range(10):
        ox = i * 22 + 11
        walk = i in (2, 3, 4, 5)
        rear = i >= 6
        ph = ((i - 2) / 4.0) * math.tau if walk else (((i - 6) / 4.0) * math.tau if rear else (0.0 if i == 0 else math.pi))
        draw_person(s, ox, 32, h=29, hair="#d4bc7c", hair_style="pony", top="#b6424a", pants="#36445e", shoe="#2c2430", phase=ph, walking=walk, rear=rear, child=True)
    s.save("bluem_ovis", SPRITES_DIR)

    # 3. bluem_kamasz (24x40 x 6 frames: light-brown hair, dusty teal sweater)
    s = Painter(24 * 6, 40, "#000000")
    s.img = Image.new("RGBA", (24 * 6, 40), (0, 0, 0, 0))
    s.draw = ImageDraw.Draw(s.img)
    s.px = s.img.load()
    for i in range(6):
        ox = i * 24 + 12
        walk = i >= 2
        ph = ((i - 2) / 4.0) * math.tau if walk else (0.0 if i == 0 else math.pi)
        draw_person(s, ox, 38, h=35, hair="#9c7c58", hair_style="long", top="#4a747c", pants="#3a4c64", shoe="#282430", phase=ph, walking=walk)
    s.save("bluem_kamasz", SPRITES_DIR)

    # 4. anyu (28x48 x 6 frames)
    s = Painter(28 * 6, 48, "#000000")
    s.img = Image.new("RGBA", (28 * 6, 48), (0, 0, 0, 0))
    s.draw = ImageDraw.Draw(s.img)
    s.px = s.img.load()
    for i in range(6):
        ox = i * 28 + 14
        walk = i in (2, 3, 4)
        ph = ((i - 2) / 3.0) * math.tau if walk else (0.0 if i == 0 else math.pi)
        draw_person(s, ox, 46, h=43, hair="#c6aa6e", hair_style="bob", top="#526c88", pants="#363e52", shoe="#2a2430", phase=ph, walking=walk, reach=0.8 if i == 5 else 0.0)
    s.save("anyu", SPRITES_DIR)

    # 5. or (30x50 x 6 frames: relaxed flat-cap border/store guard!)
    s = Painter(30 * 6, 50, "#000000")
    s.img = Image.new("RGBA", (30 * 6, 50), (0, 0, 0, 0))
    s.draw = ImageDraw.Draw(s.img)
    s.px = s.img.load()
    for i in range(6):
        ox = i * 30 + 15
        walk = i in (2, 3, 4)
        ph = ((i - 2) / 3.0) * math.tau if walk else (0.0 if i == 0 else math.pi)
        draw_person(s, ox, 48, h=45, hair="#3e3636", hair_style="short", top="#344058", pants="#242c40", shoe="#181622", phase=ph, walking=walk, reach=0.85 if i == 5 else 0.0, cap="#262e42")
    s.save("or", SPRITES_DIR)

    # 6. ovono (28x48 x 4 frames)
    s = Painter(28 * 4, 48, "#000000")
    s.img = Image.new("RGBA", (28 * 4, 48), (0, 0, 0, 0))
    s.draw = ImageDraw.Draw(s.img)
    s.px = s.img.load()
    for i in range(4):
        draw_person(s, i * 28 + 14, 46, h=43, hair="#5e4032", hair_style="bun", top="#628478", dress=True, phase=i * 1.4, reach=0.7 if i >= 2 else 0.0)
    s.save("ovono", SPRITES_DIR)

    # 7. ovisok (22x34 x 6 frames: 3 distinct kids x 2)
    s = Painter(22 * 6, 34, "#000000")
    s.img = Image.new("RGBA", (22 * 6, 34), (0, 0, 0, 0))
    s.draw = ImageDraw.Draw(s.img)
    s.px = s.img.load()
    kids = [("#4a382e", "short", "#4a76a4"), ("#9e7c52", "pony", "#c88644"), ("#32242a", "bob", "#5a8662")]
    for k, (hr, hs, tp) in enumerate(kids):
        for f in range(2):
            draw_person(s, (k * 2 + f) * 22 + 11, 32, h=28, hair=hr, hair_style=hs, top=tp, pants="#3a4054", phase=f * math.pi, child=True, reach=0.5 if f == 1 else 0.0)
    s.save("ovisok", SPRITES_DIR)

    # 8. elado (28x48 x 4 frames: BOMIDO clerk)
    s = Painter(28 * 4, 48, "#000000")
    s.img = Image.new("RGBA", (28 * 4, 48), (0, 0, 0, 0))
    s.draw = ImageDraw.Draw(s.img)
    s.px = s.img.load()
    for i in range(4):
        draw_person(s, i * 28 + 14, 46, h=43, hair="#2d2632", hair_style="bun", top="#763242", pants="#2c2a3a", phase=i * 1.2, reach=0.6 if i >= 2 else 0.0)
    s.save("elado", SPRITES_DIR)

    # 9. terrence (30x50 x 5 frames: shoulder-length dreads + beard + cozy sweater!)
    s = Painter(30 * 5, 50, "#000000")
    s.img = Image.new("RGBA", (30 * 5, 50), (0, 0, 0, 0))
    s.draw = ImageDraw.Draw(s.img)
    s.px = s.img.load()
    for i in range(5):
        ox = i * 30 + 15
        draw_person(s, ox, 48, h=45, skin="#9a684a", hair="#221b1a", hair_style="dreads", beard=True, top="#58665e", pants="#344054", shoe="#221e28", phase=i * 1.2, reach=0.65 if i in (2, 3) else 0.0)
        # Warm ceramic mug when idle/sipping
        if i in (0, 1, 2, 3):
            mx = ox + (8 if i in (2, 3) else 5)
            my = 23 if i in (2, 3) else 29
            s.rect(mx, my, mx + 3, my + 4, hx("#ece2cc"))
    s.save("terrence", SPRITES_DIR)

    # 10. strand (28x44 x 5 backlit Badacsony silhouettes: Papa, Nagyi [curvy!], Bluem, Apu, Anyu)
    s = Painter(28 * 5, 44, "#000000")
    s.img = Image.new("RGBA", (28 * 5, 44), (0, 0, 0, 0))
    s.draw = ImageDraw.Draw(s.img)
    s.px = s.img.load()
    draw_person(s, 14, 42, h=40, hair="#68646e", hair_style="short", top="#3c4e64", pants="#2c3448", cap="#4a566a")
    draw_person(s, 28 + 14, 42, h=38, hair="#564a4c", hair_style="bun", top="#744456", dress=True, curvy=True)
    draw_person(s, 56 + 14, 42, h=25, hair="#c8b074", hair_style="pony", top="#a8444e", pants="#a8444e", child=True)
    draw_person(s, 84 + 14, 42, h=42, hair="#3e3434", hair_style="short", top="#c89a78", pants="#385668")
    draw_person(s, 112 + 14, 42, h=40, hair="#c4a668", hair_style="bob", top="#3c6278", pants="#3c6278")
    s.save("strand", SPRITES_DIR)

    # 11. nyaralo_csalad (28x48 x 4: Ingrid, Heidi, Ute, Uwe in bright summer whites/pastels)
    s = Painter(28 * 4, 48, "#000000")
    s.img = Image.new("RGBA", (28 * 4, 48), (0, 0, 0, 0))
    s.draw = ImageDraw.Draw(s.img)
    s.px = s.img.load()
    draw_person(s, 14, 46, h=34, hair="#d4bc74", hair_style="pony", top="#ece6dc", pants="#6898b8")
    draw_person(s, 28 + 14, 46, h=37, hair="#c89e64", hair_style="long", top="#f0e8e4", pants="#7c98a8")
    draw_person(s, 56 + 14, 46, h=43, hair="#d2b676", hair_style="bob", top="#e8c4c8", pants="#ece6dc")
    draw_person(s, 84 + 14, 46, h=45, hair="#9e8258", hair_style="short", top="#dcd8cc", pants="#546e88")
    s.save("nyaralo_csalad", SPRITES_DIR)

    # 12. poni (44x36 x 6: 0 stand, 1-2 gallop, 3 jump, 4-5 shaggy black puli run/sit!)
    s = Painter(44 * 6, 36, "#000000")
    s.img = Image.new("RGBA", (44 * 6, 36), (0, 0, 0, 0))
    s.draw = ImageDraw.Draw(s.img)
    s.px = s.img.load()
    c_body, c_hi, c_sh, c_mane = hx("#8e5e3e"), hx("#b07c56"), hx("#643e28"), hx("#2e201e")
    for i in range(4):
        ox = i * 44 + 22
        lift = -4 if i == 3 else (0 if i == 0 else (-2 if i == 1 else 0))
        by = 20 + lift
        # Legs
        if i == 0:
            for lx in (-9, -5, 6, 10):
                s.rect(ox + lx, by + 5, ox + lx + 2, 34, c_sh if lx < 0 else c_body)
        elif i == 1:
            _limb(s, ox - 8, by + 5, ox - 15, 34, 3, c_sh)
            _limb(s, ox - 5, by + 5, ox - 10, 34, 3, c_body)
            _limb(s, ox + 7, by + 5, ox + 14, 32, 3, c_sh)
            _limb(s, ox + 9, by + 5, ox + 16, 33, 3, c_body)
        elif i == 2:
            _limb(s, ox - 8, by + 5, ox - 2, 34, 3, c_sh)
            _limb(s, ox + 7, by + 5, ox + 1, 34, 3, c_body)
        else:  # jump
            _limb(s, ox - 9, by + 5, ox - 17, 29, 3, c_sh)
            _limb(s, ox + 8, by + 5, ox + 17, 27, 3, c_body)
        # Body, arched neck, head, tail, mane
        s.ellipse(ox, by, 13, 6, c_body)
        s.rect(ox - 10, by - 4, ox + 10, by - 2, c_hi)
        s.poly([(ox + 7, by - 2), (ox + 15, by - 12), (ox + 19, by - 10), (ox + 12, by + 2)], c_body)
        s.ellipse(ox + 17, by - 11, 5, 3, c_body)
        s.rect(ox + 12, by - 15, ox + 15, by - 12, c_body)  # ear
        s.rect(ox + 9, by - 13, ox + 13, by - 4, c_mane)    # mane
        s.poly([(ox - 12, by - 1), (ox - 19, by + 5 + (i % 2)), (ox - 16, by + 8)], c_mane)
    # Shaggy black puli frames (4 run, 5 sit)
    for i in (4, 5):
        ox = i * 44 + 22
        c_p = hx("#1c1a28")
        c_ph = hx("#38364e")
        if i == 4:
            s.ellipse(ox, 27, 8, 5, c_p)
            s.ellipse(ox + 7, 24, 5, 4, c_p)
            s.rect(ox - 6, 31, ox - 4, 34, c_p)
            s.rect(ox + 5, 31, ox + 7, 34, c_p)
        else:
            s.ellipse(ox, 28, 6, 6, c_p)
            s.ellipse(ox + 4, 21, 5, 4, c_p)
        s.rect(ox - 4, 24, ox + 3, 25, c_ph)
    s.save("poni", SPRITES_DIR)


def make_contact_sheets(prefix: str) -> None:
    names = [
        "title", "kantin", "auto_hatul", "flida", "ovi_kint", "ovi",
        "konyha", "bomido", "lift", "halasbode", "homokvar", "folyoso",
        "nyaralo", "puszta", "iroda", "ora_terem", "fius_szoba", "tabor_terem",
        "holland_gep", "este_otthon",
    ]
    tw, th = 320, 180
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

    # Sprite contact sheet (scaled 2x on calm neutral mid-slate bg so silhouettes read cleanly)
    sp_names = [
        "bluem_felnott", "bluem_ovis", "bluem_kamasz", "anyu",
        "or", "ovono", "ovisok", "elado", "terrence", "strand",
        "nyaralo_csalad", "poni",
    ]
    sh = Image.new("RGBA", (640, len(sp_names) * 58), (44, 48, 66, 255))
    y = 4
    for name in sp_names:
        im = Image.open(os.path.join(SPRITES_DIR, f"{name}.png")).convert("RGBA")
        # Crop width if wide sheet
        if im.width > 620:
            im = im.crop((0, 0, 620, im.height))
        sh.paste(im, (10, y), im)
        y += 58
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
