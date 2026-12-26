#!/usr/bin/env python3
"""Unified 480x270 MaterialCanvas pixel-art scene painter for Sea Garden v9.

Rebuilt completely around Virág's feedback & docs/kepi-irany.md:
  - 6-8 stop material ramps shifting from deep indigo/violet shadows to warm lit tones
  - Material + surface tone buffers -> ONE unified 4x4 Bayer-dithered lighting pass
  - Zero speckled opaque light-cone dots, zero flat 3-color boxes, zero black outlines
  - Strict clip() stack so window clouds/trees NEVER spill onto indoor walls
  - Real 1-point perspective tiled/plank floors, bevelled furniture, mottled plaster
  - Includes 3 brand-new interior scenes: dacia_belul, bomido_belul, nappali_1994!

Outputs all 25 PNGs into art/scenes/ and optional contact sheets (<arg>_1..3.png).
"""
from __future__ import annotations

import contextlib
import math
import os
import random
import sys
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "art", "scenes")
VW, VH = 480, 270

BAYER4 = (
    (0, 8, 2, 10),
    (12, 4, 14, 6),
    (3, 11, 1, 9),
    (15, 7, 13, 5),
)


def hx(s: str) -> tuple[int, int, int, int]:
    s = s.lstrip("#")
    if len(s) == 6:
        return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16), 255)
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16), int(s[6:8], 16))


def clamp_f(v: float, lo: float = 0.0, hi: float = 1.0) -> float:
    return lo if v < lo else (hi if v > hi else v)


def clamp_i(v: int, lo: int, hi: int) -> int:
    return lo if v < lo else (hi if v > hi else v)


SIGN_FONT = {
    "A": ("0110", "1001", "1111", "1001", "1001"),
    "B": ("1110", "1001", "1110", "1001", "1110"),
    "C": ("0111", "1000", "1000", "1000", "0111"),
    "D": ("1110", "1001", "1001", "1001", "1110"),
    "E": ("1111", "1000", "1110", "1000", "1111"),
    "F": ("1111", "1000", "1110", "1000", "1000"),
    "G": ("0111", "1000", "1011", "1001", "0111"),
    "H": ("1001", "1001", "1111", "1001", "1001"),
    "I": ("111", "010", "010", "010", "111"),
    "K": ("1001", "1010", "1100", "1010", "1001"),
    "L": ("1000", "1000", "1000", "1000", "1111"),
    "M": ("10001", "11011", "10101", "10001", "10001"),
    "N": ("1001", "1101", "1011", "1001", "1001"),
    "O": ("0110", "1001", "1001", "1001", "0110"),
    "Ó": ("0110", "1001", "1001", "1001", "0110"),
    "P": ("1110", "1001", "1110", "1000", "1000"),
    "R": ("1110", "1001", "1110", "1010", "1001"),
    "S": ("0111", "1000", "0110", "0001", "1110"),
    "T": ("111", "010", "010", "010", "010"),
    "U": ("1001", "1001", "1001", "1001", "0110"),
    "V": ("1001", "1001", "1001", "0110", "0110"),
    "b": ("1000", "1110", "1001", "1001", "1110"),
    " ": ("00", "00", "00", "00", "00"),
}


class MaterialCanvas:
    """Two-buffer pixel-art engine: (material, tone) -> single unified Bayer light pass."""

    def __init__(self, w: int = VW, h: int = VH, seed: int = 7, transparent: bool = False):
        self.w = w
        self.h = h
        self.transparent = transparent
        self.mat: list[list[str | None]] = [[None] * w for _ in range(h)]
        self.tone: list[list[float]] = [[0.0] * w for _ in range(h)]
        self.ramps: dict[str, list[tuple[int, int, int, int]]] = {}
        self.fixed: dict[str, bool] = {}
        self.lights: list[tuple] = []
        self.ambient: float = 0.22
        self._clip: tuple[int, int, int, int] | None = None
        self.rng = random.Random(seed)
        # Shared deep-indigo structural line (never pure black!)
        self.add_mat("line", "#121024", fixed=True)
        self.add_mat("line_warm", "#221626", fixed=True)
        self.add_mat("glow_w", "#f2bc64 #ffd886 #fff2be #fffbe2", fixed=True)
        self.add_mat("glow_b", "#486898 #6e92c2 #a4c2e0 #d8e8f4", fixed=True)
        self.add_mat("glow_c", "#286e78 #4ca8a8 #88e2dc #c8f8f0", fixed=True)
        self.add_mat("glow_r", "#78202c #c83842 #f06868 #ffaaa4", fixed=True)
        self.add_mat("glow_g", "#20583e #3a9464 #68d892 #b4f8c8", fixed=True)
        self.add_mat("glow_o", "#9c481e #d86e2a #f09242 #ffd098", fixed=True)
        self.add_mat("cream", "#2e283c #544650 #866e66 #ba9c82 #e0c8a6 #f4e6cc", fixed=False)
        self.add_mat("white_f", "#eae4d8 #f6f2e8 #fffcf4", fixed=True)

    def add_mat(self, name: str, colors: str, fixed: bool = False) -> None:
        self.ramps[name] = [hx(c) for c in colors.split()]
        self.fixed[name] = fixed

    @contextlib.contextmanager
    def clip(self, x0: int, y0: int, x1: int, y1: int):
        prev = self._clip
        nx0, ny0, nx1, ny1 = max(0, x0), max(0, y0), min(self.w - 1, x1), min(self.h - 1, y1)
        if prev is not None:
            nx0, ny0 = max(nx0, prev[0]), max(ny0, prev[1])
            nx1, ny1 = min(nx1, prev[2]), min(ny1, prev[3])
        self._clip = (nx0, ny0, nx1, ny1)
        try:
            yield
        finally:
            self._clip = prev

    def point_light(self, x: float, y: float, rx: float, ry: float | None = None, power: float = 0.85) -> None:
        self.lights.append(("pt", x, y, rx, rx if ry is None else ry, power))

    def cone_light(self, cx: float, y_top: float, w_top: float, w_bot: float, h: float, power: float = 0.72) -> None:
        self.lights.append(("cone", cx, y_top, w_top, w_bot, h, power))

    def px(self, x: int, y: int, mat: str, tone: float = 0.72) -> None:
        if x < 0 or x >= self.w or y < 0 or y >= self.h:
            return
        if self._clip is not None:
            c0, c1, c2, c3 = self._clip
            if not (c0 <= x <= c2 and c1 <= y <= c3):
                return
        self.mat[y][x] = mat
        self.tone[y][x] = tone

    def rect(self, x0: int, y0: int, x1: int, y1: int, mat: str, tone: float = 0.72) -> None:
        ax, bx = max(0, int(min(x0, x1))), min(self.w - 1, int(max(x0, x1)))
        ay, by = max(0, int(min(y0, y1))), min(self.h - 1, int(max(y0, y1)))
        if self._clip is not None:
            c0, c1, c2, c3 = self._clip
            ax, bx = max(ax, c0), min(bx, c2)
            ay, by = max(ay, c1), min(by, c3)
        if ax > bx or ay > by:
            return
        for y in range(ay, by + 1):
            rm, rt = self.mat[y], self.tone[y]
            for x in range(ax, bx + 1):
                rm[x] = mat
                rt[x] = tone

    def grad_v(self, x0: int, y0: int, x1: int, y1: int, mat: str, t_top: float, t_bot: float) -> None:
        ay, by = int(min(y0, y1)), int(max(y0, y1))
        span = max(1, by - ay)
        for y in range(ay, by + 1):
            t = t_top + (t_bot - t_top) * ((y - ay) / span)
            self.rect(x0, y, x1, y, mat, t)

    def frame(self, x0: int, y0: int, x1: int, y1: int, mat: str = "line", tone: float = 0.5) -> None:
        self.rect(x0, y0, x1, y0, mat, tone)
        self.rect(x0, y1, x1, y1, mat, tone)
        self.rect(x0, y0, x0, y1, mat, tone)
        self.rect(x1, y0, x1, y1, mat, tone)

    def bevel_box(
        self,
        x0: int,
        y0: int,
        x1: int,
        y1: int,
        mat: str,
        tone: float = 0.72,
        edge_mat: str | None = "line",
        bevel: float = 0.14,
    ) -> None:
        self.rect(x0, y0, x1, y1, mat, tone)
        self.rect(x0, y0, x1, y0, mat, tone + bevel)
        self.rect(x0, y0, x0, y1, mat, tone + bevel * 0.65)
        self.rect(x0, y1, x1, y1, mat, tone - bevel)
        self.rect(x1, y0, x1, y1, mat, tone - bevel * 0.75)
        if edge_mat:
            self.frame(x0 - 1, y0 - 1, x1 + 1, y1 + 1, edge_mat)

    def line(self, x0: float, y0: float, x1: float, y1: float, mat: str, tone: float = 0.65, thick: int = 1) -> None:
        steps = max(abs(int(x1 - x0)), abs(int(y1 - y0)), 1)
        for i in range(steps + 1):
            u = i / steps
            px = int(round(x0 + (x1 - x0) * u))
            py = int(round(y0 + (y1 - y0) * u))
            if thick <= 1:
                self.px(px, py, mat, tone)
            else:
                r = thick // 2
                self.rect(px - r, py - r, px + r - (1 - (thick & 1)), py + r - (1 - (thick & 1)), mat, tone)

    def ellipse(self, cx: float, cy: float, rx: float, ry: float, mat: str, tone: float = 0.72, shade: float = 0.0) -> None:
        for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
            dy = (y + 0.5 - cy) / max(0.5, ry)
            for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
                dx = (x + 0.5 - cx) / max(0.5, rx)
                if dx * dx + dy * dy <= 1.0:
                    self.px(x, y, mat, tone - shade * (dx * 0.45 + dy * 0.55))

    def poly(self, pts: list[tuple[float, float]], mat: str, tone: float = 0.72) -> None:
        xs = [p[0] for p in pts]
        ys = [p[1] for p in pts]
        n = len(pts)
        for y in range(max(0, int(math.floor(min(ys)))), min(self.h - 1, int(math.ceil(max(ys)))) + 1):
            py = y + 0.5
            cuts = []
            for i in range(n):
                ax, ay = pts[i]
                bx, by = pts[(i + 1) % n]
                if (ay <= py < by) or (by <= py < ay):
                    cuts.append(ax + (py - ay) * (bx - ax) / (by - ay))
            cuts.sort()
            for j in range(0, len(cuts) - 1, 2):
                lx = int(math.ceil(cuts[j]))
                rx = int(math.floor(cuts[j + 1]))
                self.rect(lx, y, rx, y, mat, tone)

    def mottle(self, x0: int, y0: int, x1: int, y1: int, mat: str, amp: float = 0.08, radius: int = 8, count: int = 40) -> None:
        """Organic plaster/wood/fabric tone patches (only modifies matching material!)."""
        for _ in range(count):
            cx = self.rng.randint(x0, x1)
            cy = self.rng.randint(y0, y1)
            rx = self.rng.randint(max(2, radius // 2), radius + 4)
            ry = self.rng.randint(max(2, radius // 3), max(3, radius))
            dt = self.rng.uniform(-amp, amp)
            for y in range(max(y0, cy - ry), min(y1, cy + ry) + 1):
                if not (0 <= y < self.h):
                    continue
                rm, rt = self.mat[y], self.tone[y]
                dy = (y - cy) / max(1, ry)
                for x in range(max(x0, cx - rx), min(x1, cx + rx) + 1):
                    if 0 <= x < self.w and rm[x] == mat:
                        dx = (x - cx) / max(1, rx)
                        fall = 1.0 - (dx * dx + dy * dy)
                        if fall > 0:
                            rt[x] += dt * fall

    def wood_grain(self, x0: int, y0: int, x1: int, y1: int, mat: str, amp: float = 0.07, step: int = 3) -> None:
        for y in range(max(0, y0), min(self.h, y1 + 1), step):
            x = x0
            while x < x1:
                ln = self.rng.randint(6, 22)
                dt = self.rng.uniform(-amp, amp * 0.8)
                for xx in range(x, min(x1 + 1, x + ln)):
                    if 0 <= xx < self.w and self.mat[y][xx] == mat:
                        self.tone[y][xx] += dt
                x += ln + self.rng.randint(2, 8)

    def persp_floor(
        self,
        y0: int,
        y1: int,
        vx: float,
        vy: float,
        mat_a: str,
        mat_b: str | None = None,
        scale_u: float = 36.0,
        row_k: float = 820.0,
        tone_base: float = 0.68,
        seam_mat: str | None = None,
        checker: bool = True,
    ) -> None:
        """True 1-point perspective checkerboard or plank floor receding naturally into room depth."""
        for y in range(max(0, y0), min(self.h, y1 + 1)):
            dist = max(4.0, float(y - vy))
            depth_row = int(row_k / dist)
            row_frac = (row_k / dist) - depth_row
            t_depth = tone_base + (y - y0) * 0.0022
            for x in range(self.w):
                u = (x - vx) * scale_u / dist
                col_i = int(math.floor((u + 2000.0) / 14.0))
                col_frac = ((u + 2000.0) / 14.0) - col_i
                is_seam = (seam_mat is not None) and (row_frac < 0.07 or (checker and col_frac < 0.05) or (not checker and ((u + depth_row * 5.0) % 14.0 < 0.55)))
                if is_seam:
                    self.px(x, y, seam_mat, 0.52)
                elif mat_b is not None and checker:
                    use_a = ((col_i + depth_row) & 1) == 0
                    self.px(x, y, mat_a if use_a else mat_b, t_depth + (0.04 if use_a else -0.04))
                else:
                    plank_var = (((col_i * 7 + depth_row * 13) & 7) / 7.0 - 0.5) * 0.09
                    self.px(x, y, mat_a, t_depth + plank_var)
        # Soft contact AO strip beneath baseboard
        for y in range(max(0, y0), min(self.h, y0 + 5)):
            ao = 0.14 * (y0 + 5 - y) / 5.0
            for x in range(self.w):
                self.tone[y][x] -= ao

    def draw_room(
        self,
        floor_y: int,
        ceil_y: int,
        side_w: int,
        wall_m: str,
        side_m: str,
        ceil_m: str,
        base_m: str = "wood",
    ) -> None:
        self.rect(side_w, ceil_y, self.w - side_w - 1, floor_y, wall_m, 0.72)
        self.mottle(side_w, ceil_y, self.w - side_w - 1, floor_y, wall_m, amp=0.07, radius=10, count=52)
        self.poly([(0, 0), (self.w - 1, 0), (self.w - side_w, ceil_y), (side_w, ceil_y)], ceil_m, 0.55)
        self.mottle(0, 0, self.w - 1, ceil_y, ceil_m, amp=0.05, radius=12, count=24)
        self.poly([(0, 0), (side_w, ceil_y), (side_w, floor_y), (0, floor_y + 38)], side_m, 0.58)
        self.poly([(self.w - 1, 0), (self.w - side_w, ceil_y), (self.w - side_w, floor_y), (self.w - 1, floor_y + 38)], side_m, 0.58)
        self.mottle(0, 0, side_w, floor_y + 38, side_m, amp=0.06, radius=9, count=18)
        self.mottle(self.w - side_w, 0, self.w - 1, floor_y + 38, side_m, amp=0.06, radius=9, count=18)
        # Crown & baseboard trim + structural corner indigo seams
        self.rect(side_w, ceil_y - 2, self.w - side_w - 1, ceil_y, "line", 0.5)
        self.rect(side_w, floor_y - 4, self.w - side_w - 1, floor_y, base_m, 0.60)
        self.rect(side_w, floor_y - 5, self.w - side_w - 1, floor_y - 5, "line", 0.5)
        self.line(0, floor_y + 36, side_w, floor_y - 1, base_m, 0.55, thick=3)
        self.line(self.w - 1, floor_y + 36, self.w - side_w, floor_y - 1, base_m, 0.55, thick=3)
        self.line(side_w, ceil_y, side_w, floor_y - 5, "line")
        self.line(self.w - side_w, ceil_y, self.w - side_w, floor_y - 5, "line")

    def draw_clouds(self, x0: int, x1: int, y0: int, y1: int, mat: str, tones: tuple[float, ...], seed: int = 1) -> None:
        rng = random.Random(seed)
        cnt = max(3, (y1 - y0) // 11)
        for i in range(cnt):
            by = int(y0 + (i / max(1, cnt)) * (y1 - y0) + rng.randint(-3, 3))
            bw = rng.randint(max(24, (x1 - x0) // 5), max(40, (x1 - x0) // 2))
            bx = rng.randint(x0 - 12, x1 - 12)
            bh = rng.randint(4, 9)
            t0 = tones[i % len(tones)]
            t1 = tones[min(len(tones) - 1, (i % len(tones)) + 1)]
            self.rect(bx, by, bx + bw, by + bh, mat, t0)
            for _ in range(rng.randint(2, 4)):
                ox = bx + rng.randint(4, max(5, bw - 18))
                ow = rng.randint(12, max(16, bw // 3))
                oh = rng.randint(2, 5)
                self.rect(ox, by - oh, ox + ow, by, mat, t1)
            self.rect(bx + 4, by + bh - 1, bx + bw - 4, by + bh, mat, max(0.05, t0 - 0.14))

    def draw_branch_tree(
        self,
        tx: int,
        base_y: int,
        h: int,
        trunk_m: str,
        leaf_m: str | None = None,
        seed: int = 1,
        bare: bool = False,
        spread: float = 1.0,
    ) -> None:
        rng = random.Random(seed)
        top_y = base_y - h
        tw = max(3, h // 22)
        for y in range(top_y + int(h * 0.36), base_y + 1):
            u = (y - top_y) / max(1, h)
            cx = tx + int(math.sin(u * 2.2 + seed) * 1.8)
            hw = max(1, int(tw * (0.45 + 0.55 * u)))
            self.rect(cx - hw, y, cx + hw, y, trunk_m, 0.52)
            if hw >= 2:
                self.rect(cx, y, cx + hw - 1, y, trunk_m, 0.72)

        tips = []
        for i in range(5 if bare else 4):
            side = -1 if i % 2 == 0 else 1
            sy = base_y - int(h * (0.44 + 0.11 * i))
            ang = side * rng.uniform(0.55, 1.02)
            bl = int(h * rng.uniform(0.28, 0.42) * spread)
            ex = tx + int(math.sin(ang) * bl)
            ey = sy - int(math.cos(ang) * bl * 0.70)
            self.line(tx, sy, ex, ey, trunk_m, 0.46, thick=2 if bl > 22 else 1)
            tips.append((ex, ey))
            mx, my = (tx + ex) // 2, (sy + ey) // 2
            ex2 = mx + int(side * rng.uniform(8, 20) * spread)
            ey2 = my - int(rng.uniform(8, 18))
            self.line(mx, my, ex2, ey2, trunk_m, 0.50, thick=1)
            tips.append((ex2, ey2))
            if bare:
                self.line(ex, ey, ex + int(side * rng.uniform(6, 13)), ey - int(rng.uniform(6, 14)), trunk_m, 0.44)
        self.line(tx, top_y + int(h * 0.40), tx + rng.randint(-4, 4), top_y + 4, trunk_m, 0.48, thick=2)
        tips.append((tx, top_y + 6))

        if bare or not leaf_m:
            return
        for bx, by in tips:
            for p in range(rng.randint(2, 4)):
                px = bx + rng.randint(-12, 12)
                py = by + rng.randint(-7, 6)
                pw = rng.randint(10, 22)
                ph = rng.randint(3, 5)
                t_val = clamp_f(0.40 + (1.0 - (py - top_y) / max(1, h)) * 0.45 + rng.uniform(-0.10, 0.10))
                self.rect(px - pw // 2, py, px + pw // 2, py + ph - 1, leaf_m, t_val)
                self.rect(px - pw // 2 + 2, py + ph, px + pw // 2 - 2, py + ph, leaf_m, max(0.08, t_val - 0.22))

    def draw_ragged_pine(self, tx: int, base_y: int, h: int, mat: str, seed: int = 1) -> None:
        rng = random.Random(seed)
        top_y = base_y - h
        self.rect(tx - 1, top_y + 6, tx + 1, base_y, mat, 0.18)
        y = top_y
        while y < base_y - 8:
            u = (y - top_y) / max(1, h)
            span = int(3 + u * h * 0.24)
            lw = max(3, int(span * rng.uniform(0.76, 1.18)))
            rw = max(3, int(span * rng.uniform(0.76, 1.18)))
            ht = rng.randint(3, 5)
            self.rect(tx - lw, y, tx + rw, y + ht, mat, 0.26)
            self.rect(tx - lw + 2, y, tx + max(0, rw - 3), y, mat, 0.48)
            self.rect(tx - lw - 2, y + ht - 1, tx - lw, y + ht + 1, mat, 0.20)
            self.rect(tx + rw, y + ht - 1, tx + rw + 2, y + ht + 1, mat, 0.20)
            y += rng.randint(5, 8)

    def sign(self, x: int, y: int, text: str, mat: str = "white_f", tone: float = 0.9, scale: int = 1) -> None:
        cx = x
        for ch in text:
            glyph = SIGN_FONT.get(ch) or SIGN_FONT.get(ch.upper()) or SIGN_FONT[" "]
            gw = len(glyph[0])
            for ry, row in enumerate(glyph):
                for rx, bit in enumerate(row):
                    if bit == "1":
                        self.rect(cx + rx * scale, y + ry * scale, cx + (rx + 1) * scale - 1, y + (ry + 1) * scale - 1, mat, tone)
            if ch == "Ó":
                self.rect(cx + 2 * scale, y - 2 * scale, cx + 3 * scale - 1, y - scale - 1, mat, tone)
            cx += (gw + 1) * scale

    def sign_w(self, text: str, scale: int = 1) -> int:
        w = 0
        for i, ch in enumerate(text):
            g = SIGN_FONT.get(ch) or SIGN_FONT.get(ch.upper()) or SIGN_FONT[" "]
            w += (len(g[0]) + (1 if i < len(text) - 1 else 0)) * scale
        return w

    def _light_at(self, x: int, y: int) -> float:
        lv = self.ambient
        for lt in self.lights:
            if lt[0] == "pt":
                _, lx, ly, rx, ry, pw = lt
                dx = (x - lx) / rx
                dy = (y - ly) / ry
                d2 = dx * dx + dy * dy
                if d2 < 1.0:
                    d = math.sqrt(d2)
                    lv += (1.0 - d) * (1.0 - d * 0.35) * pw
            else:
                _, cx, yt, wt, wb, h, pw = lt
                if yt <= y <= yt + h:
                    u = (y - yt) / h
                    half = (wt + (wb - wt) * u) * 0.5
                    ax = abs(x - cx)
                    if ax < half:
                        edge = 1.0 - (ax / half) ** 1.6
                        lv += edge * (1.0 - u * 0.42) * pw
        return lv

    def render(self) -> Image.Image:
        img = Image.new("RGBA", (self.w, self.h), (0, 0, 0, 0) if self.transparent else hx("#0c0c1e"))
        pb = img.load()
        ramps = self.ramps
        fixed = self.fixed
        for y in range(self.h):
            rm = self.mat[y]
            rt = self.tone[y]
            rb = BAYER4[y & 3]
            for x in range(self.w):
                m = rm[x]
                if m is None:
                    continue
                rp = ramps[m]
                n = len(rp) - 1
                if n == 0:
                    pb[x, y] = rp[0]
                    continue
                v = rt[x] if fixed[m] else (rt[x] * clamp_f(self._light_at(x, y), 0.08, 1.38))
                f = clamp_f(v, 0.0, 1.0) * n
                i = int(f)
                if i >= n:
                    pb[x, y] = rp[n]
                else:
                    frac = f - i
                    pb[x, y] = rp[i + 1] if frac > ((rb[x & 3] + 0.5) / 16.0) else rp[i]
        return img

    def save(self, name: str) -> Image.Image:
        im = self.render()
        path = os.path.join(OUT, f"{name}.png")
        im.save(path, optimize=True)
        print(f"  {name:20s} {self.w}x{self.h} {os.path.getsize(path)/1024:5.1f} KB")
        return im


# Shared material library helpers (ALL darks lean deep indigo/violet!)
def register_room_mats(c: MaterialCanvas) -> None:
    c.add_mat("wall_ind", "#0f0e22 #181834 #252448 #38355c #544c72 #7a6882 #a48a94")
    c.add_mat("wall_warm", "#141226 #221d38 #362c4a #524058 #765c62 #a48272 #cbb08c")
    c.add_mat("wall_blue", "#0f1428 #19223e #273658 #3c5074 #5a7290 #8498ac #b4c2cc")
    c.add_mat("wall_sage", "#111626 #1c263a #2b3c50 #425866 #607a7c #88a096 #b4c2ae")
    c.add_mat("wall_cream", "#1c182c #302840 #4e3f52 #745c62 #a28276 #ceb094 #ebd4b4")
    c.add_mat("ceil_ind", "#0a0a1a #121226 #1c1b36 #292748 #3c385c")
    c.add_mat("wood", "#120e1e #22182a #362432 #50343a #704a42 #96664c #bd865c")
    c.add_mat("wood_dk", "#0e0c1c #1a1426 #2c2030 #422e36 #5c403e #7c5646")
    c.add_mat("floor_a", "#100e20 #1c1830 #2c243a #443444 #624a4c #866858")
    c.add_mat("floor_b", "#0d0c1c #161428 #231f36 #342c42 #4c3e50 #68545c")
    c.add_mat("tile_w", "#181a30 #282c48 #404664 #606884 #888ea2 #b4b4bc #dcd4c8")
    c.add_mat("tile_g", "#101e2c #183444 #244e5c #346c74 #4e8c8c #74aa9e")
    c.add_mat("red", "#221020 #44182a #6c2434 #9c343e #c84c4a #e87262")
    c.add_mat("blue", "#10162c #1a284c #28406e #3c5c90 #5c80ae #88a8cc")
    c.add_mat("teal", "#10202e #1a3848 #285662 #3a787c #589c94 #86c0ae")
    c.add_mat("gold", "#2a2024 #543c2c #845e36 #b88844 #e0b458 #f6d884")
    c.add_mat("leaf_aut", "#281828 #4e2830 #7c3c36 #b05c38 #d88640 #f0b658")
    c.add_mat("leaf_grn", "#102024 #183834 #265446 #3c7656 #5c9a68 #88be7e")
    c.add_mat("metal", "#121428 #1e243e #303856 #485472 #6c7892 #9aa2b2 #cbd0d6")
    c.add_mat("sky_ngt", "#0d1026 #161d40 #222d5c #324076 #4a5a8e", fixed=True)
    c.add_mat("sky_dsk", "#161634 #262656 #3c366e #5c487c #8c5c7c #c87c6e", fixed=True)
    c.add_mat("sky_day", "#4a6c9c #6e94be #98bad6 #c4d8e4 #e6eef0", fixed=True)
    c.add_mat("glass_d", "#182442 #283a64 #3e5888 #6480aa #98b2cc", fixed=True)
    c.add_mat("asph", "#0c0e20 #151830 #222542 #34385a #4e4e6e")
    c.add_mat("curt_ind", "#12142c #1e2246 #303664 #4a5082 #6c709e")
    c.add_mat("enam", "#202438 #384056 #586274 #828c98 #b2b8ba #dcdad0 #f2ece0")


# =========================================================================
# 1 & 2. Lakás · reggel & este
# =========================================================================
def paint_lakas(evening: bool = False) -> Image.Image:
    c = MaterialCanvas(seed=102 if evening else 101)
    register_room_mats(c)
    c.ambient = 0.24 if evening else 0.34
    c.point_light(326, 138, 175, 160, 1.15 if evening else 0.92)
    c.cone_light(326, 142, 34, 142, 108, 0.72 if evening else 0.50)
    c.point_light(185, 118, 140, 130, 0.38 if evening else 0.72)

    c.draw_room(212, 34, 34, "wall_warm" if evening else "wall_ind", "wall_ind", "ceil_ind", "wood_dk")
    c.persp_floor(212, 269, 240, 142, "floor_a", "floor_b", scale_u=38, row_k=780, tone_base=0.66, seam_mat="line", checker=False)

    # Framed painting between piano & window
    c.bevel_box(112, 78, 136, 110, "wood_dk", 0.65)
    c.rect(115, 81, 133, 95, "sky_dsk", 0.45)
    c.rect(115, 96, 133, 107, "teal", 0.55)
    c.ellipse(124, 90, 3, 3, "glow_w", 0.55)

    # Bookshelf above piano
    c.bevel_box(46, 86, 102, 91, "wood", 0.62)
    for i, m in enumerate(("red", "blue", "gold", "teal", "wall_warm")):
        c.bevel_box(50 + i * 9, 71 + (i % 2) * 3, 56 + i * 9, 85, m, 0.78, edge_mat="line")

    # Strictly clipped rainy window (x: 148..222, y: 58..176)
    c.bevel_box(144, 54, 226, 180, "wood_dk", 0.65)
    with c.clip(148, 58, 222, 176):
        c.grad_v(148, 58, 222, 176, "sky_ngt" if evening else "sky_dsk", 0.12, 0.65 if not evening else 0.42)
        c.draw_clouds(148, 222, 64, 114, "sky_ngt" if evening else "sky_dsk", (0.38, 0.60, 0.76), seed=11)
        c.rect(148, 134, 168, 176, "curt_ind", 0.25)
        c.rect(169, 122, 198, 176, "curt_ind", 0.18)
        c.rect(199, 138, 222, 176, "curt_ind", 0.28)
        for wx, wy in ((155, 144), (176, 134), (186, 152), (206, 146)):
            c.rect(wx, wy, wx + 4, wy + 6, "glow_w" if (wx + wy) % 2 == 0 else "glass_d", 0.50)
    c.rect(184, 58, 186, 176, "wood_dk", 0.52)
    c.rect(148, 116, 222, 119, "wood_dk", 0.52)
    c.bevel_box(142, 176, 228, 182, "cream", 0.64)
    # Draped indigo curtains
    for cx0, cx1 in ((133, 147), (223, 237)):
        c.bevel_box(cx0, 52, cx1, 188, "curt_ind", 0.68)
        for fx in range(cx0 + 3, cx1, 4):
            c.line(fx, 53, fx, 187, "curt_ind", 0.45)

    # Upright piano left (x: 42..108, y: 134..226, hotspot x=74)
    c.bevel_box(42, 134, 108, 224, "wood_dk", 0.68)
    c.rect(40, 131, 110, 135, "wood", 0.72)
    c.bevel_box(62, 142, 86, 158, "white_f", 0.60, edge_mat="line")
    for ry in range(145, 156, 3):
        c.line(64, ry, 84, ry, "metal", 0.35)
    c.rect(44, 174, 106, 183, "white_f", 0.80)
    for kx in range(48, 104, 5):
        c.rect(kx, 174, kx + 2, 178, "line")
    c.rect(42, 184, 108, 190, "wood_dk", 0.48)
    c.bevel_box(62, 206, 88, 211, "wood", 0.66)
    c.rect(65, 212, 68, 228, "wood_dk", 0.52)
    c.rect(82, 212, 85, 228, "wood_dk", 0.52)

    # Terrence coffee corner (x: 236..298, y: 186..232)
    c.bevel_box(236, 188, 298, 194, "wood", 0.76)
    c.wood_grain(237, 189, 297, 193, "wood", 0.08, 2)
    c.rect(240, 195, 244, 232, "wood_dk", 0.54)
    c.rect(290, 195, 294, 232, "wood_dk", 0.54)
    c.bevel_box(254, 180, 260, 187, "white_f", 0.66, edge_mat="line")
    c.bevel_box(242, 184, 251, 187, "teal", 0.78, edge_mat="line")
    if evening:
        c.ellipse(274, 188, 8, 3, "white_f", 0.72)
        c.ellipse(274, 187, 5, 2, "gold", 0.48)

    # Single warm floor lamp (x=326)
    c.rect(324, 146, 327, 222, "wood_dk", 0.60)
    c.rect(316, 220, 336, 225, "metal", 0.42)
    c.poly([(314, 122), (338, 122), (344, 146), (308, 146)], "glow_w", 0.52)
    c.poly([(317, 125), (335, 125), (340, 144), (312, 144)], "glow_w", 0.88)
    c.rect(308, 145, 344, 146, "gold", 0.68)

    # Dresser right (perfume x=306, driver license x=344, jeans x=368)
    c.bevel_box(300, 178, 382, 224, "wood", 0.74)
    for dy in (188, 200, 212):
        c.bevel_box(304, dy, 378, dy + 8, "wood_dk", 0.70, edge_mat="line")
        c.rect(338, dy + 3, 344, dy + 4, "gold", 0.82)
    # Perfume bottle (Salted Coconut — visibly nearly EMPTY!)
    c.bevel_box(303, 165, 310, 177, "glow_c", 0.50, edge_mat="line")
    c.rect(304, 166, 309, 173, "wall_ind", 0.25)  # empty upper glass!
    c.rect(305, 162, 308, 164, "cream", 0.72)
    c.rect(339, 174, 350, 177, "white_f", 0.72)
    c.rect(340, 175, 344, 176, "blue", 0.65)
    c.bevel_box(359, 170, 377, 177, "blue", 0.66, edge_mat="line")

    # Entry door right (x: 396..436, y: 94..228)
    c.bevel_box(392, 90, 440, 228, "wood_dk", 0.56)
    c.bevel_box(396, 94, 436, 228, "wood", 0.66)
    c.bevel_box(402, 102, 430, 146, "wood_dk", 0.58)
    c.bevel_box(402, 156, 430, 212, "wood_dk", 0.58)
    c.rect(402, 149, 408, 152, "gold", 0.85)

    # Dark indigo foreground silhouettes framing room corners
    c.rect(0, 226, 24, 269, "wood_dk", 0.20)
    with c.clip(0, 170, 44, 260):
        c.draw_branch_tree(10, 248, 56, "wood_dk", "leaf_grn", seed=4, spread=0.72)
    c.bevel_box(450, 198, 479, 269, "wood_dk", 0.20, edge_mat="line")
    return c.save("lakas_este" if evening else "lakas")


# =========================================================================
# 3..6. Utca plaza, title_street, fg, echo
# =========================================================================
def _build_street(c: MaterialCanvas, wide: bool = False) -> None:
    register_room_mats(c)
    c.ambient = 0.26
    c.point_light(240, 182, 200, 155, 1.25)
    c.point_light(140, 132, 110, 115, 0.58)
    if wide:
        c.cone_light(240, 140, 96, 260, 130, 0.52)

    c.grad_v(0, 0, VW - 1, 132, "sky_dsk", 0.06, 0.72)
    c.draw_clouds(0, VW - 1, 14, 98, "sky_dsk", (0.28, 0.48, 0.66, 0.80), seed=23)

    # Distant background houses & facades
    for bx, bw, bh in ((0, 74, 108), (74, 86, 94), (160, 152, 116), (312, 92, 102), (404, 76, 114)):
        c.rect(bx, 188 - bh, bx + bw, 226, "wall_ind", 0.34)
    c.bevel_box(0, 88, 166, 226, "wall_ind", 0.58, edge_mat=None)
    c.bevel_box(312, 92, 479, 226, "wall_ind", 0.56, edge_mat=None)
    for wx in (22, 74, 122, 344, 398, 444):
        c.bevel_box(wx, 104, wx + 22, 132, "wood_dk", 0.45)
        c.rect(wx + 2, 106, wx + 20, 130, "glow_w" if wx in (74, 398) else "glass_d", 0.52 if wx in (74, 398) else 0.25)
        c.rect(wx + 10, 106, wx + 12, 130, "line")

    # Left rolled-down metal shutter (hotspot x=96)
    c.bevel_box(66, 152, 126, 220, "metal", 0.58)
    for sy in range(156, 220, 6):
        c.rect(66, sy, 126, sy, "line")

    # Single focal BOMIDO storefront (x: 170..310, y: 124..226)
    c.bevel_box(164, 122, 316, 226, "wood_dk", 0.58)
    c.bevel_box(170, 124, 310, 146, "glow_o", 0.62, edge_mat="line")
    sw = c.sign_w("BOMIDO", 2)
    c.sign(240 - sw // 2, 130, "BOMIDO", "white_f", 0.96, 2)
    for wx0, wx1 in ((174, 218), (262, 306)):
        c.bevel_box(wx0, 150, wx1, 222, "glow_w", 0.72)
        for sy in (168, 184, 200):
            c.rect(wx0 + 4, sy, wx1 - 4, sy + 2, "wood_dk", 0.60)
            for bx in range(wx0 + 6, wx1 - 6, 8):
                c.rect(bx, sy - 6, bx + 4, sy - 1, "red" if (bx // 8) % 2 == 0 else "teal", 0.85)
    c.grad_v(222, 150, 258, 226, "glow_w", 0.80, 0.25)
    c.rect(222, 150, 224, 226, "line")
    c.rect(256, 150, 258, 226, "line")

    # Advertising pillar (hotspot x=368)
    c.bevel_box(356, 154, 380, 226, "wall_blue", 0.62)
    c.bevel_box(353, 148, 383, 154, "metal", 0.45)
    c.bevel_box(360, 166, 376, 198, "white_f", 0.65, edge_mat="line")
    c.rect(362, 170, 374, 178, "red", 0.82)
    c.rect(362, 182, 374, 190, "blue", 0.78)

    # Autumn branching trees
    c.draw_branch_tree(412, 228, 130, "wood_dk", "leaf_aut", seed=41, spread=1.08)
    c.draw_branch_tree(24, 228, 114, "wood_dk", "leaf_aut", seed=9, spread=0.92)

    # Wet perspective cobblestone pavement
    c.rect(0, 222, VW - 1, 227, "metal", 0.56)
    c.persp_floor(228, 269, 240, 178, "asph", "wall_ind", scale_u=42, row_k=540, tone_base=0.62, seam_mat="line", checker=True)
    for ry, span in ((232, 118), (239, 130), (247, 102), (256, 78)):
        for rx in range(240 - span // 2, 240 + span // 2, 6):
            if ((rx + ry) & 7) != 0:
                c.rect(rx, ry, rx + 3, ry + 1, "glow_w", 0.35 if ry < 244 else 0.14)


def paint_streets() -> None:
    s = MaterialCanvas(seed=201)
    _build_street(s, False)
    s.save("utca_plaza")

    t = MaterialCanvas(seed=202)
    _build_street(t, True)
    t.save("title_street")

    # Doorframe-only FG overlay
    fg = Image.new("RGBA", (VW, VH), (0, 0, 0, 0))
    from PIL import ImageDraw
    dr = ImageDraw.Draw(fg)
    dr.rectangle((168, 146, 222, 226), fill=hx("#262038ff"))
    dr.rectangle((258, 146, 312, 226), fill=hx("#262038ff"))
    dr.rectangle((222, 146, 258, 152), fill=hx("#262038ff"))
    dr.rectangle((176, 152, 216, 220), fill=hx("#f4c47278"))
    dr.rectangle((264, 152, 304, 220), fill=hx("#f4c47278"))
    fg.save(os.path.join(OUT, "utca_plaza_fg.png"), optimize=True)
    print("  utca_plaza_fg        480x270   OK")

    # FLIDA echo overlay (138x78 RGBA)
    ec = MaterialCanvas(138, 78, seed=203)
    register_room_mats(ec)
    ec.ambient = 0.85
    ec.rect(0, 0, 137, 16, "teal", 0.72)
    ec.sign(44, 5, "FLIDA", "white_f", 0.9, 1)
    ec.rect(0, 16, 137, 77, "wall_cream", 0.78)
    for sy in (30, 44, 58):
        ec.rect(10, sy, 128, sy + 2, "wood", 0.60)
        for bx in range(14, 124, 10):
            ec.rect(bx, sy - 6, bx + 5, sy - 1, ("red", "gold", "teal")[(bx // 10) % 3], 0.82)
    im = ec.render().convert("RGBA")
    im.putalpha(210)
    im.save(os.path.join(OUT, "utca_flida_echo.png"), optimize=True)
    print("  utca_flida_echo      138x78    OK")


# =========================================================================
# 7 & 8. Bleibe Iroda + desk FG
# =========================================================================
def paint_iroda() -> None:
    c = MaterialCanvas(seed=301)
    register_room_mats(c)
    c.ambient = 0.36
    c.point_light(426, 124, 185, 165, 0.92)
    c.point_light(198, 96, 120, 110, 0.42)
    c.point_light(88, 90, 92, 92, 0.40)

    c.draw_room(214, 30, 26, "wall_blue", "wall_ind", "ceil_ind", "metal")
    c.persp_floor(214, 269, 240, 148, "floor_b", "wall_ind", scale_u=44, row_k=820, tone_base=0.62, seam_mat="line", checker=True)

    # Ceiling recessed strips
    for lx in (96, 224, 336):
        c.rect(lx, 12, lx + 56, 15, "glow_b", 0.85)
        c.frame(lx - 1, 11, lx + 57, 16, "metal", 0.40)

    # Left elevator (hotspot x=26)
    c.bevel_box(12, 98, 46, 222, "metal", 0.62)
    c.rect(29, 98, 30, 222, "line")
    c.bevel_box(24, 83, 34, 91, "glow_o", 0.72)

    # Crisp Orange BLEIBE VERBUNDEN poster with white 'b' logo (x: 56..126, y: 58..118)
    c.bevel_box(56, 58, 126, 118, "glow_o", 0.36)
    c.rect(60, 62, 122, 86, "glow_o", 0.50)
    c.ellipse(91, 74, 8, 8, "white_f", 0.95)
    c.sign(87, 69, "b", "glow_o", 0.34, 2)
    c.sign(73, 92, "BLEIBE", "white_f", 0.98, 1)
    c.sign(64, 104, "VERBUNDEN", "white_f", 0.95, 1)

    # Glass-walled BLEIBE KIND foosball booth (dark default; lights up in scenes.js!)
    c.bevel_box(160, 102, 240, 176, "metal", 0.48)
    c.rect(164, 106, 236, 172, "curt_ind", 0.14)
    c.bevel_box(182, 152, 218, 166, "teal", 0.42)
    c.rect(185, 154, 215, 162, "leaf_grn", 0.28)
    c.bevel_box(166, 89, 234, 100, "wall_ind", 0.52)
    c.sign(172, 92, "BLEIBE KIND", "glow_b", 0.82, 1)
    for mx in (163, 200, 236):
        c.rect(mx, 106, mx + 1, 172, "metal", 0.55)

    # Whiteboard right of booth
    c.bevel_box(274, 72, 354, 120, "white_f", 0.68, edge_mat="metal")
    c.line(284, 86, 342, 86, "blue", 0.72)
    c.line(284, 96, 326, 96, "red", 0.78)
    c.line(284, 106, 336, 106, "teal", 0.75)

    # Ficus plant (hotspot x=252)
    c.bevel_box(246, 198, 258, 215, "red", 0.58)
    with c.clip(222, 134, 282, 198):
        c.draw_branch_tree(252, 197, 46, "wood_dk", "leaf_grn", seed=7, spread=0.62)

    # Strictly clipped panoramic right window (x: 376..476, y: 46..204)
    c.bevel_box(372, 42, 479, 208, "metal", 0.50)
    with c.clip(376, 46, 476, 204):
        c.grad_v(376, 46, 476, 204, "glass_d", 0.14, 0.72)
        c.draw_clouds(376, 476, 52, 114, "glass_d", (0.48, 0.72, 0.88), seed=31)
        for bx, bw, bh in ((378, 22, 74), (402, 26, 98), (430, 18, 62), (450, 26, 86)):
            c.rect(bx, 204 - bh, bx + bw, 204, "wall_blue", 0.36)
            for wy in range(204 - bh + 8, 198, 9):
                for wx in range(bx + 3, bx + bw - 4, 6):
                    c.rect(wx, wy, wx + 2, wy + 4, "glow_w" if ((wx * 3 + wy) % 5) == 0 else "glass_d", 0.45)
    c.rect(424, 46, 427, 204, "metal", 0.42)
    c.rect(376, 124, 476, 127, "metal", 0.42)

    # Office chairs behind 4 desks
    for dx in (116, 206, 296, 386):
        c.bevel_box(dx - 11, 186, dx + 11, 212, "curt_ind", 0.46)

    c.save("iroda")

    # Crisp RGBA desk overlay (iroda_fg.png)
    from PIL import ImageDraw
    fg = Image.new("RGBA", (VW, VH), (0, 0, 0, 0))
    dr = ImageDraw.Draw(fg)
    glows = ("#58c4d8ff", "#e8a258ff", "#e87886ff", "#78e8c8ff")
    for idx, dx in enumerate((116, 206, 296, 386)):
        dr.rectangle((dx - 34, 210, dx + 34, 215), fill=hx("#6e5656ff"))
        dr.rectangle((dx - 34, 210, dx + 34, 211), fill=hx("#9c8076ff"))
        dr.rectangle((dx - 32, 215, dx + 32, 238), fill=hx("#26243eff"))
        dr.rectangle((dx - 28, 218, dx + 28, 234), fill=hx("#1a1a32ff"))
        dr.rectangle((dx - 34, 210, dx + 34, 239), outline=hx("#121024ff"))
        dr.rectangle((dx + 4, 192, dx + 28, 208), fill=hx("#161a2eff"))
        dr.rectangle((dx + 6, 194, dx + 26, 206), fill=hx(glows[idx]))
        dr.rectangle((dx + 14, 208, dx + 18, 211), fill=hx("#2c324eff"))
        dr.rectangle((dx - 24, 203, dx - 18, 210), fill=hx("#e4dcc8ff"))
        if idx == 1:
            dr.rectangle((dx - 13, 207, dx - 2, 210), fill=hx("#e47a32ff"))
    fg.save(os.path.join(OUT, "iroda_fg.png"), optimize=True)
    print("  iroda_fg             480x270   OK")


# =========================================================================
# 9 & 10. Bleibe Kantin (BLEIBE SATT counter cleanly INSIDE left wall!)
# =========================================================================
def paint_kantin() -> None:
    c = MaterialCanvas(seed=401)
    register_room_mats(c)
    c.ambient = 0.34
    c.point_light(295, 114, 220, 145, 0.95)
    c.cone_light(230, 80, 26, 130, 128, 0.65)
    c.cone_light(372, 80, 26, 130, 128, 0.65)

    c.rect(0, 0, VW - 1, 44, "ceil_ind", 0.58)
    c.rect(0, 44, VW - 1, 198, "wall_blue", 0.58)
    c.mottle(0, 44, 166, 198, "wall_blue", 0.06, 8, 24)
    c.persp_floor(194, 269, 240, 136, "floor_b", "wall_ind", scale_u=44, row_k=800, tone_base=0.66, seam_mat="line", checker=True)

    # Strictly clipped panoramic window right of the BLEIBE SATT wall (x: 168..456, y: 46..186)
    c.bevel_box(164, 42, 460, 190, "metal", 0.48)
    with c.clip(168, 46, 456, 186):
        c.grad_v(168, 46, 456, 186, "sky_day", 0.14, 0.72)
        c.draw_clouds(168, 456, 52, 102, "sky_day", (0.45, 0.72, 0.88), seed=55)
        c.rect(168, 152, 456, 186, "wall_sage", 0.38)
        for tx, th, sd in ((212, 112, 1), (318, 104, 2), (412, 122, 3)):
            c.draw_branch_tree(tx, 178, th, "wood_dk", "leaf_aut", seed=sd)
    for mx in (264, 360):
        c.rect(mx - 2, 46, mx + 2, 186, "metal", 0.44)

    # BLEIBE SATT turquoise-tiled counter cleanly ON LEFT SOLID WALL (zero overlap with trees!)
    c.bevel_box(16, 134, 152, 206, "tile_g", 0.78)
    for ty in range(142, 204, 8):
        c.line(18, ty, 150, ty, "line", 0.5)
    for tx in range(28, 150, 16):
        c.line(tx, 136, tx, 204, "line", 0.5)
    c.bevel_box(12, 128, 156, 135, "cream", 0.72)
    c.bevel_box(20, 86, 146, 106, "glow_o", 0.38)
    c.rect(24, 90, 38, 102, "white_f", 0.96)
    c.sign(29, 93, "b", "glow_o", 0.34, 1)
    c.sign(45, 93, "BLEIBE SATT", "white_f", 0.98, 1)

    # Two warm copper pendant lamps
    for lx in (230, 372):
        c.rect(lx, 0, lx + 1, 66, "line")
        c.poly([(lx - 14, 78), (lx + 15, 78), (lx + 6, 66), (lx - 5, 66)], "gold", 0.72)
        c.rect(lx - 10, 78, lx + 11, 80, "glow_w", 0.95)
    c.save("kantin")

    # Foreground marble tabletop overlay (y >= 205, cucumber bowl x=204..248, water glass x=270..290)
    from PIL import ImageDraw
    fg = Image.new("RGBA", (VW, VH), (0, 0, 0, 0))
    dr = ImageDraw.Draw(fg)
    dr.rectangle((0, 205, VW - 1, 269), fill=hx("#cfd4d8ff"))
    dr.rectangle((0, 205, VW - 1, 207), fill=hx("#eef0efff"))
    for vx, vy, vl in ((34, 224, 52), (112, 240, 64), (318, 220, 72), (390, 248, 56)):
        dr.line((vx, vy, vx + vl, vy - 10), fill=hx("#98a6b8ff"), width=2)
    dr.rectangle((0, 258, VW - 1, 269), fill=hx("#22263eff"))
    dr.ellipse((204, 208, 248, 228), fill=hx("#98ced6ff"), outline=hx("#4c7482ff"))
    dr.ellipse((208, 209, 244, 223), fill=hx("#286e50ff"))
    for cx, cy in ((216, 215), (226, 213), (234, 216), (222, 218), (230, 219)):
        dr.ellipse((cx - 5, cy - 2, cx + 5, cy + 2), fill=hx("#86d8a2ff"))
        dr.ellipse((cx - 3, cy - 1, cx + 3, cy + 1), fill=hx("#d6f6d8ff"))
    dr.rectangle((271, 202, 289, 225), fill=hx("#b8dce4dd"), outline=hx("#608694ff"))
    dr.rectangle((273, 208, 287, 223), fill=hx("#78b8c8cc"))
    fg.save(os.path.join(OUT, "kantin_asztal.png"), optimize=True)
    print("  kantin_asztal        480x270   OK")


# =========================================================================
# 11..13. Dacia 1300 BELÜL (új fő belső tér!) + auto_taj + dacia_1300
# =========================================================================
def paint_border() -> None:
    # A. NEW INTERIOR: dacia_belul.png (backseat looking through rainy windshield!)
    b = MaterialCanvas(seed=501)
    register_room_mats(b)
    b.ambient = 0.44
    b.point_light(315, 92, 185, 130, 1.05)
    b.point_light(240, 148, 190, 95, 0.70)
    b.point_light(158, 178, 105, 65, 0.60)

    # Outer car roof/pillar shell
    b.rect(0, 0, VW - 1, VH - 1, "curt_ind", 0.34)

    # Large clipped windshield view of rainy night border checkpoint (x: 48..432, y: 26..166)
    with b.clip(48, 26, 432, 166):
        b.grad_v(48, 26, 432, 118, "sky_ngt", 0.14, 0.68)
        b.draw_clouds(48, 432, 30, 82, "sky_ngt", (0.34, 0.52, 0.68), seed=61)
        b.poly([(48, 118), (120, 92), (210, 108), (300, 88), (432, 104), (432, 134), (48, 134)], "wall_ind", 0.30)
        for px, ph, sd in ((72, 52, 1), (112, 66, 2), (166, 56, 3), (222, 68, 4), (274, 54, 5), (402, 66, 6)):
            b.draw_ragged_pine(px, 132, ph, "wall_ind", seed=sd)
        # Sodium lamp overhang & border guard booth visible ahead!
        b.rect(288, 62, 382, 70, "metal", 0.52)
        b.rect(288, 62, 382, 65, "red", 0.66)
        b.bevel_box(300, 70, 356, 132, "wall_ind", 0.58)
        b.rect(306, 78, 330, 102, "glow_w", 0.78)
        # Traffic signal housing visible through windshield (x: 332..346, y: 84..114)
        b.rect(334, 84, 346, 114, "line")
        # Wet asphalt lit softly ahead by Dacia headlights
        b.persp_floor(132, 166, 240, 118, "asph", "wall_ind", scale_u=52, row_k=460, tone_base=0.62, seam_mat="line", checker=False)
        b.poly([(148, 166), (206, 136), (274, 136), (332, 166)], "asph", 0.98)
        for ry in range(138, 164, 6):
            b.rect(237, ry, 243, ry + 3, "metal", 0.72)
        # Barrier pivot post right side (x: 358, y: 120)
        b.rect(356, 114, 362, 136, "metal", 0.62)

    # Windshield rubber frame & left/right B-pillar side windows
    b.frame(47, 25, 433, 167, "line")
    b.poly([(0, 0), (48, 26), (48, 166), (0, 206)], "curt_ind", 0.24)
    b.poly([(479, 0), (432, 26), (432, 166), (479, 206)], "curt_ind", 0.24)
    # Right side window opening where or_arny demon-guard leans in!
    with b.clip(440, 36, 479, 178):
        b.grad_v(440, 36, 479, 178, "sky_ngt", 0.16, 0.58)
    b.rect(0, 0, VW - 1, 24, "curt_ind", 0.28)
    # Rearview mirror hanging top-center
    b.rect(238, 22, 242, 34, "line")
    b.bevel_box(212, 34, 268, 48, "metal", 0.52)
    b.rect(215, 37, 265, 45, "glass_d", 0.42)

    # Dashboard (y: 166..204) with Dacia gauges & radio dial peeking between seats
    b.bevel_box(40, 166, 440, 206, "wood_dk", 0.44)
    b.rect(214, 176, 266, 190, "metal", 0.44)
    b.rect(220, 180, 254, 184, "glow_o", 0.56)
    # Steering wheel upper rim peeking AHEAD of Grandpa's seat (behind his shoulder!)
    b.ellipse(160, 168, 18, 18, "metal", 0.58)
    b.ellipse(160, 168, 14, 14, "wood_dk", 0.44)

    # Grandpa (front-left driver seat — rear view: rounded shoulders, back of head hair, flat cap)
    b.bevel_box(92, 182, 186, 240, "wall_ind", 0.48)
    b.ellipse(139, 174, 34, 16, "wall_blue", 0.46)  # jacket shoulders
    b.ellipse(139, 148, 15, 16, "metal", 0.34)      # graying back of hair
    b.rect(126, 158, 152, 164, "cream", 0.28)       # nape neck edge
    b.ellipse(139, 134, 20, 7, "wall_sage", 0.44)   # flat cap crown
    b.rect(118, 135, 160, 139, "wall_sage", 0.32)

    # Grandma (front-right passenger seat — rear view: floral cardigan shoulders, dark hair bun)
    b.bevel_box(294, 182, 388, 240, "wall_ind", 0.48)
    b.ellipse(341, 174, 32, 16, "red", 0.34)        # cardigan shoulders
    b.ellipse(341, 149, 15, 16, "wood_dk", 0.42)    # back of hair
    b.ellipse(341, 132, 9, 8, "wood_dk", 0.32)      # bun on back of head
    b.rect(329, 158, 353, 164, "cream", 0.28)       # nape neck edge

    # Backseat cushion foreground bottom (y: 222..270) + cucumber sandwich wrapped in wax paper
    b.bevel_box(0, 224, VW - 1, VH - 1, "wall_ind", 0.42, edge_mat="line")
    b.mottle(0, 226, VW - 1, VH - 1, "wall_ind", 0.05, 10, 24)
    b.poly([(208, 244), (242, 234), (272, 242), (260, 254), (218, 254)], "cream", 0.56)
    b.rect(224, 238, 252, 245, "gold", 0.60)
    b.rect(226, 241, 250, 243, "leaf_grn", 0.72)
    b.save("dacia_belul")

    # B. Exterior auto_taj & dacia_1300 kept crisp too
    s = MaterialCanvas(seed=502)
    register_room_mats(s)
    s.ambient = 0.22
    s.point_light(356, 118, 165, 145, 1.0)
    s.cone_light(356, 114, 18, 132, 118, 0.78)
    s.cone_light(108, 114, 18, 116, 118, 0.50)
    s.grad_v(0, 0, VW - 1, 148, "sky_ngt", 0.06, 0.62)
    s.draw_clouds(0, VW - 1, 18, 106, "sky_ngt", (0.28, 0.48, 0.64), seed=67)
    for px, ph, sd in ((24, 68, 1), (62, 82, 2), (154, 72, 4), (212, 88, 5), (274, 70, 6), (452, 84, 8)):
        s.draw_ragged_pine(px, 198, ph, "wall_ind", seed=sd)
    for lx in (108, 356):
        s.rect(lx - 1, 106, lx + 2, 210, "metal", 0.45)
        s.rect(lx - 8, 110, lx + 10, 113, "glow_w", 0.90)
    s.bevel_box(348, 128, 424, 214, "wall_ind", 0.54)
    s.rect(356, 138, 390, 172, "glow_w", 0.72)
    s.rect(397, 144, 410, 175, "line")
    s.persp_floor(212, 269, 240, 160, "asph", "wall_ind", scale_u=42, row_k=540, tone_base=0.58, seam_mat=None, checker=False)
    for rx in range(12, VW, 42):
        s.rect(rx, 244, rx + 22, 246, "metal", 0.55)
    s.save("auto_taj")

    from PIL import ImageDraw
    d = Image.new("RGBA", (152, 58), (0, 0, 0, 0))
    dr = ImageDraw.Draw(d)
    dr.polygon([(36, 18), (52, 4), (96, 4), (112, 18)], fill=hx("#cca050ff"))
    dr.polygon([(41, 18), (54, 7), (75, 7), (75, 18)], fill=hx("#1e2a48ff"))
    dr.polygon([(78, 7), (94, 7), (107, 18), (78, 18)], fill=hx("#1e2a48ff"))
    dr.rectangle((10, 18, 142, 39), fill=hx("#cca050ff"), outline=hx("#382820ff"))
    dr.rectangle((12, 28, 140, 29), fill=hx("#cfd6dcff"))
    dr.rectangle((7, 24, 11, 35), fill=hx("#e04448ff"))
    dr.rectangle((143, 24, 148, 30), fill=hx("#fff2beff"))
    for wx in (34, 116):
        dr.ellipse((wx - 11, 30, wx + 11, 52), fill=hx("#121222ff"))
        dr.ellipse((wx - 6, 35, wx + 6, 47), fill=hx("#8a909eff"))
    d.save(os.path.join(OUT, "dacia_1300.png"), optimize=True)
    print("  dacia_1300           152x58    OK")


# =========================================================================
# 14. FLIDA, 1988
# =========================================================================
def paint_flida() -> Image.Image:
    c = MaterialCanvas(seed=601)
    register_room_mats(c)
    c.ambient = 0.34
    c.point_light(378, 128, 225, 175, 1.15)
    c.cone_light(378, 108, 32, 178, 148, 0.56)
    c.point_light(62, 120, 110, 130, 0.45)

    # Strictly clipped rainy left Austrian street window (x: 6..114, y: 20..218)
    c.rect(0, 0, 120, 226, "wall_ind", 0.42)
    with c.clip(6, 20, 114, 218):
        c.grad_v(6, 20, 114, 186, "sky_ngt", 0.14, 0.70)
        c.draw_clouds(6, 114, 28, 76, "sky_ngt", (0.34, 0.56, 0.74), seed=77)
        c.rect(6, 112, 54, 186, "wall_blue", 0.35)
        c.rect(56, 102, 114, 186, "wall_ind", 0.28)
        for wx in (18, 34, 68, 88):
            c.rect(wx, 124, wx + 10, 146, "glow_w" if wx in (18, 88) else "glass_d", 0.48)
        c.rect(6, 186, 114, 218, "asph", 0.52)
    c.rect(59, 20, 61, 218, "line")
    c.bevel_box(4, 218, 116, 224, "wood_dk", 0.62)

    # Warm cream interior wall fading naturally toward cool left window
    c.rect(116, 0, VW - 1, 214, "wall_cream", 0.74)
    c.mottle(116, 0, VW - 1, 214, "wall_cream", 0.08, 10, 48)
    # FLIDA sign
    c.bevel_box(144, 24, 362, 56, "teal", 0.78)
    sw = c.sign_w("FLIDA", 3)
    c.sign(253 - sw // 2, 32, "FLIDA", "white_f", 0.96, 3)

    # Product shelves with varied pastel/amber colors!
    bottle_mats = ("red", "gold", "teal", "blue", "glow_o", "leaf_grn")
    for s_idx, sx in enumerate((172, 222, 274)):
        c.bevel_box(sx, 86, sx + 48, 208, "wood_dk", 0.64)
        c.rect(sx + 2, 88, sx + 46, 204, "wood", 0.52)
        for r_idx, sy in enumerate((110, 134, 158, 182)):
            c.rect(sx + 2, sy, sx + 46, sy + 2, "cream", 0.76)
            for b_idx, bx in enumerate(range(sx + 5, sx + 42, 8)):
                bm = bottle_mats[(s_idx * 2 + r_idx * 3 + b_idx) % len(bottle_mats)]
                c.bevel_box(bx, sy - 10, bx + 5, sy - 1, bm, 0.84, edge_mat="line")

    # Checkout counter right (x: 346..456)
    c.bevel_box(346, 172, 456, 218, "wood", 0.68)
    c.bevel_box(342, 167, 460, 173, "cream", 0.78)
    c.bevel_box(352, 150, 376, 166, "metal", 0.52)
    c.rect(355, 153, 368, 158, "glow_c", 0.85)
    # Single pendant lamp over counter
    c.rect(378, 0, 380, 94, "line")
    c.poly([(364, 108), (394, 108), (384, 92), (374, 92)], "gold", 0.76)
    c.rect(368, 108, 390, 110, "glow_w", 0.96)

    c.persp_floor(214, 269, 240, 148, "tile_w", "curt_ind", scale_u=40, row_k=780, tone_base=0.68, seam_mat="line", checker=True)
    return c.save("flida")


# =========================================================================
# 15. Panelovi udvar (ovi_kint — balanced glowing windows!)
# =========================================================================
def paint_ovi_kint() -> Image.Image:
    c = MaterialCanvas(seed=701)
    register_room_mats(c)
    c.ambient = 0.28
    c.point_light(322, 180, 140, 128, 0.95)
    c.point_light(370, 188, 72, 82, 0.65)
    c.point_light(132, 160, 62, 115, 0.48)

    c.grad_v(0, 0, VW - 1, 148, "sky_dsk", 0.08, 0.68)
    c.draw_clouds(0, VW - 1, 16, 104, "sky_dsk", (0.28, 0.48, 0.64), seed=88)
    c.rect(42, 74, 52, 162, "wall_ind", 0.34)
    c.rect(58, 86, 66, 162, "wall_ind", 0.34)
    c.draw_clouds(44, 138, 56, 76, "sky_dsk", (0.48, 0.60), seed=89)

    for bx, bw, bh in ((0, 82, 118), (82, 74, 102), (168, 92, 110)):
        c.rect(bx, 188 - bh, bx + bw, 206, "wall_blue", 0.38)
        for wy in range(188 - bh + 8, 178, 14):
            for wx in range(bx + 6, bx + bw - 8, 14):
                lit = ((wx * 3 + wy * 5) % 11) == 0
                c.rect(wx, wy, wx + 8, wy + 8, "glow_w" if lit else "glass_d", 0.56 if lit else 0.24)

    c.draw_branch_tree(72, 218, 126, "wood_dk", None, seed=19, bare=True, spread=1.12)

    # Panel kindergarten right
    c.bevel_box(274, 112, 479, 218, "wall_ind", 0.64)
    for wx in (296, 352, 408, 452):
        c.bevel_box(wx, 124, wx + 32, 146, "glass_d", 0.24)
    # Warm ground window (lonely window child x: 304..338, y: 162..198)
    c.bevel_box(304, 162, 338, 198, "glow_w", 0.72)
    c.rect(320, 162, 322, 198, "wood_dk", 0.45)
    c.bevel_box(410, 162, 440, 198, "glow_w", 0.48)
    c.bevel_box(352, 140, 390, 154, "wall_blue", 0.52)
    c.sign(357, 144, "ÓVODA", "white_f", 0.92, 1)
    c.bevel_box(356, 156, 386, 220, "wood", 0.68)
    c.rect(360, 162, 382, 194, "glow_w", 0.54)

    c.persp_floor(204, 269, 240, 156, "asph", "wall_ind", scale_u=42, row_k=620, tone_base=0.60, seam_mat=None, checker=False)
    # Sandbox
    c.bevel_box(180, 206, 232, 220, "wood", 0.62)
    c.rect(184, 203, 228, 210, "gold", 0.62)

    # Tall RED Hungarian climbing rocket (x: 114..150, y: 82..224)
    c.poly([(114, 192), (122, 168), (122, 220), (110, 222)], "red", 0.76)
    c.poly([(150, 192), (142, 168), (142, 220), (154, 222)], "red", 0.54)
    c.bevel_box(120, 118, 144, 222, "red", 0.80)
    c.rect(120, 140, 144, 147, "white_f", 0.82)
    c.ellipse(132, 128, 4, 4, "glass_d", 0.60)
    for ry in range(156, 220, 10):
        c.rect(124, ry, 140, ry + 2, "white_f", 0.78)
    c.poly([(118, 118), (132, 82), (146, 118)], "red", 0.86)
    return c.save("ovi_kint")


# =========================================================================
# 16. Óvoda belső (ovi.png — strictly clipped windows!)
# =========================================================================
def paint_ovi() -> Image.Image:
    c = MaterialCanvas(seed=801)
    register_room_mats(c)
    c.ambient = 0.42
    c.point_light(136, 92, 145, 145, 0.85)
    c.point_light(340, 92, 145, 145, 0.85)
    c.cone_light(136, 134, 62, 136, 124, 0.48)
    c.cone_light(340, 134, 62, 136, 124, 0.48)

    c.draw_room(206, 28, 28, "wall_sage", "wall_blue", "ceil_ind", "wood")
    c.rect(28, 152, 452, 202, "teal", 0.58)
    c.rect(28, 150, 452, 153, "wood", 0.72)
    c.persp_floor(206, 269, 240, 142, "floor_a", "floor_b", scale_u=38, row_k=780, tone_base=0.72, seam_mat="line", checker=False)

    # Two strictly clipped tall windows (left window peeks the red rocket tip!)
    for wx0, wx1, sd in ((102, 170, 5), (306, 374, 8)):
        c.bevel_box(wx0 - 4, 42, wx1 + 4, 138, "wood_dk", 0.62)
        with c.clip(wx0, 46, wx1, 134):
            c.grad_v(wx0, 46, wx1, 134, "sky_day", 0.16, 0.72)
            c.draw_clouds(wx0, wx1, 50, 86, "sky_day", (0.48, 0.74), seed=sd)
            c.draw_branch_tree((wx0 + wx1) // 2 + (8 if sd == 5 else -8), 144, 78, "wood_dk", "leaf_aut", seed=sd)
            if sd == 5:
                c.poly([(106, 134), (114, 102), (122, 134)], "red", 0.85)
        mid = (wx0 + wx1) // 2
        c.rect(mid - 1, 46, mid + 1, 134, "wood_dk", 0.52)
        c.rect(wx0, 90, wx1, 93, "wood_dk", 0.52)

    # Oval woven rug
    c.ellipse(240, 236, 128, 22, "curt_ind", 0.54)
    c.ellipse(240, 236, 114, 18, "red", 0.62)
    c.ellipse(240, 236, 94, 14, "gold", 0.68)
    c.ellipse(240, 236, 70, 10, "teal", 0.64)

    # Sailboat cubbies (hotspot x=210)
    c.bevel_box(182, 116, 294, 204, "wood_dk", 0.60)
    for i, cx in enumerate((186, 214, 242, 270)):
        c.bevel_box(cx, 122, cx + 22, 198, "wood", 0.72)
        c.bevel_box(cx + 5, 130, cx + 17, 144, "white_f", 0.75, edge_mat="line")
        if i == 1:
            c.poly([(cx + 10, 133), (cx + 10, 140), (cx + 15, 140)], "blue", 0.85)
            c.rect(cx + 7, 140, cx + 15, 142, "red", 0.82)
        elif i == 0:
            c.ellipse(cx + 11, 137, 3, 3, "red", 0.85)
        elif i == 2:
            c.ellipse(cx + 11, 137, 3, 3, "gold", 0.85)
        else:
            c.rect(cx + 8, 135, cx + 14, 141, "leaf_grn", 0.80)

    # Cast-iron radiator (hotspot x=344)
    c.rect(316, 158, 374, 161, "enam", 0.74)
    for rx in range(320, 370, 6):
        c.bevel_box(rx, 162, rx + 4, 202, "enam", 0.72, edge_mat="line")

    # Wooden block shelf right (hotspot x=416)
    c.bevel_box(402, 146, 446, 206, "wood_dk", 0.62)
    for sy in (164, 182, 200):
        c.rect(404, sy, 444, sy + 2, "wood", 0.72)
    for bx, by, m in ((408, 156, "red"), (418, 156, "blue"), (430, 156, "gold"), (412, 174, "leaf_grn"), (424, 174, "glow_o")):
        c.bevel_box(bx, by, bx + 7, by + 7, m, 0.84, edge_mat="line")
    return c.save("ovi")


# =========================================================================
# 17. Konyha, 1988 este (Cats & Other Lives centerpiece!)
# =========================================================================
def paint_konyha() -> Image.Image:
    c = MaterialCanvas(seed=901)
    register_room_mats(c)
    c.ambient = 0.20
    # Single warm amber hanging ceiling lamp at x=248 -> rich smooth indigo falloff!
    c.point_light(248, 86, 232, 198, 1.24)
    c.cone_light(248, 65, 42, 260, 178, 0.56)
    c.point_light(78, 92, 72, 72, 0.28)

    c.draw_room(210, 32, 30, "wall_warm", "wall_ind", "ceil_ind", "wood_dk")
    # Classic Hungarian tiled lower dado behind stove & cabinets
    c.rect(30, 122, 450, 206, "tile_w", 0.72)
    for ty in range(122, 206, 11):
        c.line(30, ty, 450, ty, "line", 0.5)
    for tx in range(30, 450, 13):
        c.line(tx, 122, tx, 206, "line", 0.5)
    c.mottle(30, 32, 450, 122, "wall_warm", 0.08, 10, 36)

    c.persp_floor(210, 269, 240, 146, "floor_a", "curt_ind", scale_u=40, row_k=820, tone_base=0.68, seam_mat="line", checker=True)

    # Strictly clipped rainy night window (x: 34..122, y: 46..138) + checkered curtains
    c.bevel_box(30, 42, 126, 142, "enam", 0.55)
    with c.clip(34, 46, 122, 138):
        c.grad_v(34, 46, 122, 138, "sky_ngt", 0.08, 0.56)
        c.draw_clouds(34, 122, 54, 88, "sky_ngt", (0.28, 0.46), seed=38)
        c.rect(34, 104, 62, 138, "curt_ind", 0.16)
        c.rect(82, 96, 122, 138, "curt_ind", 0.18)
        c.rect(42, 114, 48, 122, "glow_w", 0.45)
        c.rect(96, 112, 102, 120, "glow_w", 0.35)
    c.rect(76, 46, 79, 138, "enam", 0.48)
    c.rect(34, 92, 122, 95, "enam", 0.48)
    for cx0, cx1 in ((28, 46), (110, 128)):
        for y in range(44, 144, 4):
            for x in range(cx0, cx1, 4):
                c.rect(x, y, x + 3, y + 3, "red" if ((x + y) // 4) % 2 == 0 else "cream", 0.72)

    # Blue painted kitchen cabinets + sink/faucet (hotspot x=78)
    c.bevel_box(42, 152, 154, 212, "teal", 0.68)
    c.bevel_box(40, 149, 156, 154, "cream", 0.72)
    c.rect(68, 146, 88, 151, "metal", 0.50)
    c.rect(77, 135, 80, 147, "metal", 0.80)
    c.rect(77, 135, 84, 138, "metal", 0.85)

    # Paprika garland + small shelf radio
    for i in range(6):
        c.rect(162 + i * 4, 84 + (i % 2) * 3, 165 + i * 4, 94 + (i % 2) * 3, "red", 0.78)
    c.bevel_box(152, 118, 194, 122, "wood", 0.66)
    c.bevel_box(158, 104, 184, 118, "wood_dk", 0.72)
    c.rect(162, 108, 172, 114, "glow_w", 0.42)

    # Vintage gas stove + red polka-dot pot (hotspot x=224)
    c.bevel_box(192, 156, 252, 214, "enam", 0.76)
    c.bevel_box(200, 174, 244, 206, "metal", 0.34)
    for kx in (202, 214, 226, 238):
        c.ellipse(kx, 164, 2, 2, "line")
    c.bevel_box(213, 143, 235, 156, "red", 0.84)
    for px, py in ((217, 147), (224, 151), (230, 146), (221, 154), (229, 154)):
        c.px(px, py, "white_f", 0.92)
    c.rect(215, 140, 233, 142, "enam", 0.82)

    # Radiator (hotspot x=278)
    for rx in range(264, 294, 5):
        c.bevel_box(rx, 166, rx + 4, 206, "enam", 0.68, edge_mat="line")

    # October 1988 wall calendar (hotspot x=318)
    c.bevel_box(306, 108, 330, 138, "white_f", 0.75, edge_mat="line")
    c.rect(306, 108, 330, 116, "red", 0.78)
    for gy in range(120, 136, 4):
        for gx in range(309, 328, 4):
            c.rect(gx, gy, gx + 1, gy + 1, "line")

    # Checkered tablecloth table right + cucumber bowl (hotspot x=388)
    for y in range(166, 196, 4):
        for x in range(356, 428, 4):
            c.rect(x, y, x + 3, y + 3, "red" if ((x + y) // 4) % 2 == 0 else "cream", 0.76)
    c.frame(355, 165, 429, 197, "line")
    c.rect(360, 196, 365, 232, "wood_dk", 0.56)
    c.rect(419, 196, 424, 232, "wood_dk", 0.56)
    c.ellipse(390, 166, 12, 5, "glow_c", 0.62)
    c.ellipse(390, 164, 9, 3, "leaf_grn", 0.82)

    # Single hanging amber lamp shade (x=248, y=56)
    c.rect(247, 0, 249, 44, "line")
    c.poly([(226, 62), (270, 62), (256, 44), (240, 44)], "gold", 0.78)
    c.rect(232, 62, 264, 65, "glow_w", 0.96)

    # Dark indigo foreground chair backs
    c.bevel_box(0, 196, 26, 269, "wood_dk", 0.16)
    c.bevel_box(450, 192, 479, 269, "wood_dk", 0.16)
    return c.save("konyha")


# =========================================================================
# 18. NEW INTERIOR: bomido_belul.png (Ma esti BOMIDO drogéria belül!)
# =========================================================================
def paint_bomido_belul() -> Image.Image:
    c = MaterialCanvas(seed=951)
    register_room_mats(c)
    c.ambient = 0.34
    c.point_light(238, 118, 225, 165, 1.05)
    c.point_light(392, 134, 120, 130, 0.75)
    c.cone_light(228, 36, 42, 175, 175, 0.52)

    c.draw_room(212, 28, 24, "wall_cream", "wall_ind", "ceil_ind", "metal")
    c.persp_floor(212, 269, 240, 146, "tile_w", "wall_blue", scale_u=42, row_k=800, tone_base=0.72, seam_mat="line", checker=True)

    # Overhead coral-gold BOMIDO fascia band inside store
    c.bevel_box(128, 34, 330, 56, "glow_o", 0.65)
    sw = c.sign_w("BOMIDO", 2)
    c.sign(229 - sw // 2, 40, "BOMIDO", "white_f", 0.96, 2)

    # Left glass entrance door showing rainy indigo street outside
    with c.clip(18, 72, 92, 212):
        c.grad_v(18, 72, 92, 180, "sky_dsk", 0.12, 0.58)
        c.draw_clouds(18, 92, 80, 124, "sky_dsk", (0.34, 0.52), seed=95)
        c.rect(18, 180, 92, 212, "asph", 0.52)
    c.frame(17, 71, 93, 213, "metal", 0.52)
    # Anti-theft gate pillars flanking entrance (x: 52..58 & x: 88..94, LEDs animate in scenes.js!)
    for gx in (52, 92):
        c.bevel_box(gx, 124, gx + 6, 220, "metal", 0.66)
        c.rect(gx + 2, 130, gx + 4, 134, "glow_r", 0.35)

    # Warm cream & coral perfume/cream shelves center-back (x: 132..326, y: 78..208)
    mats = ("red", "glow_c", "gold", "glow_o", "blue", "white_f")
    for s_idx, sx in enumerate((132, 198, 264)):
        c.bevel_box(sx, 78, sx + 60, 206, "wood_dk", 0.60)
        c.rect(sx + 3, 82, sx + 57, 202, "wall_cream", 0.78)
        for r_idx, sy in enumerate((104, 128, 152, 176)):
            c.rect(sx + 3, sy, sx + 57, sy + 2, "cream", 0.85)
            for b_idx, bx in enumerate(range(sx + 6, sx + 52, 9)):
                bm = mats[(s_idx * 2 + r_idx + b_idx) % len(mats)]
                c.bevel_box(bx, sy - 11, bx + 5, sy - 1, bm, 0.88, edge_mat="line")
    # Highlighted TESTER strip on center shelf
    c.bevel_box(199, 155, 257, 169, "glow_c", 0.62)
    c.sign(207, 159, "TESTER", "line", 0.5, 1)

    # Modern checkout counter right (x: 344..448, y: 170..216)
    c.bevel_box(344, 172, 452, 218, "wood_dk", 0.60)
    c.bevel_box(340, 167, 456, 173, "glow_o", 0.72)
    c.bevel_box(352, 150, 382, 166, "metal", 0.52)
    c.rect(356, 153, 376, 158, "glow_c", 0.85)
    # Ceiling spot lamps
    for lx in (160, 232, 304, 392):
        c.rect(lx - 10, 14, lx + 10, 18, "glow_w", 0.90)
    return c.save("bomido_belul")


# =========================================================================
# 19. Lift
# =========================================================================
def paint_lift() -> Image.Image:
    c = MaterialCanvas(seed=1001)
    register_room_mats(c)
    c.ambient = 0.24
    c.point_light(240, 196, 128, 108, 0.95)
    c.point_light(240, 46, 95, 58, 0.60)
    c.rect(0, 0, 139, VH - 1, "line")
    c.rect(341, 0, VW - 1, VH - 1, "line")
    c.bevel_box(140, 20, 340, 244, "metal", 0.60)
    c.rect(239, 20, 241, 244, "line")
    c.rect(180, 22, 300, 27, "glow_b", 0.88)
    c.bevel_box(224, 34, 256, 46, "line")
    c.rect(227, 36, 237, 44, "glow_o", 0.78)
    c.sign(230, 38, "b", "white_f", 0.95, 1)
    c.sign(243, 38, "4", "glow_w", 0.92, 1)
    c.rect(140, 244, 340, 269, "floor_b", 0.42)
    return c.save("lift")


# =========================================================================
# 20. Badacsony, 1987 (Virág's #1 benchmark: backlit coral-gold HAL pier!)
# =========================================================================
def paint_badacsony() -> Image.Image:
    c = MaterialCanvas(seed=1101)
    register_room_mats(c)
    c.ambient = 0.42
    c.point_light(330, 108, 220, 165, 1.05)

    c.add_mat("bada_sky", "#4e345e #7e4462 #b85c5c #e68858 #f6b66a #ffdc8e #fff4c6", fixed=True)
    c.add_mat("bada_wat", "#163848 #205868 #347a88 #5c98a4 #94b6b8", fixed=True)
    c.grad_v(0, 0, VW - 1, 126, "bada_sky", 0.08, 0.86)
    c.draw_clouds(0, VW - 1, 12, 92, "bada_sky", (0.34, 0.56, 0.76, 0.90), seed=87)
    # Soft circular sunset halo (NO hard edges!)
    for r, t_v in ((66, 0.72), (50, 0.86), (34, 1.0)):
        c.ellipse(330, 104, r * 1.15, r * 0.95, "bada_sky", t_v)

    # Distant lavender Badacsony hill
    c.poly([
        (0, 128), (52, 104), (112, 92), (168, 92), (214, 112), (264, 122),
        (338, 126), (412, 112), (479, 102), (479, 128),
    ], "wall_ind", 0.72)

    # Turquoise Balaton water + ORGANIC rippling sun shimmer (NOT a rigid triangle!)
    c.grad_v(0, 124, VW - 1, 212, "bada_wat", 0.92, 0.14)
    rng = random.Random(1987)
    for y in range(127, 206, 2):
        spread = int(20 + math.sin((y - 127) * 0.09) * 14 + (y - 127) * 0.42)
        for _ in range(rng.randint(4, 7)):
            rx = 330 + rng.randint(-spread, spread)
            rw = rng.randint(4, 14)
            c.rect(rx, y, rx + rw, y, "glow_w", 0.85 if y < 162 else 0.45)

    # Dark timber HAL fish shack left
    c.bevel_box(18, 94, 134, 214, "wood_dk", 0.48)
    for wx in range(24, 132, 8):
        c.line(wx, 96, wx, 212, "line")
    c.bevel_box(46, 136, 114, 174, "glow_w", 0.56)
    c.bevel_box(42, 74, 110, 96, "white_f", 0.86)
    sw = c.sign_w("HAL", 2)
    c.sign(76 - sw // 2, 80, "HAL", "red", 0.65, 2)
    for i in range(10):
        ax = 24 + i * 11
        c.poly([(ax, 116), (ax + 11, 116), (ax + 14, 136), (ax + 3, 136)], "red" if i % 2 == 0 else "white_f", 0.82)

    # Wooden pier deck + water patch under right corner
    c.rect(0, 206, VW - 1, 218, "wood", 0.62)
    c.rect(0, 206, VW - 1, 208, "wood", 0.82)
    c.persp_floor(218, 269, 240, 148, "wood_dk", "floor_b", scale_u=38, row_k=700, tone_base=0.58, seam_mat="line", checker=False)
    c.rect(348, 224, VW - 1, VH - 1, "bada_wat", 0.08)
    for px in (352, 412, 466):
        c.bevel_box(px, 208, px + 8, 248, "wood_dk", 0.34)

    # Picnic table (hotspot x=184) + golden sand patch for solo sandcastle (x=284)
    c.bevel_box(156, 193, 212, 199, "wood", 0.72)
    c.rect(162, 200, 166, 226, "wood_dk", 0.48)
    c.rect(202, 200, 206, 226, "wood_dk", 0.48)
    c.rect(176, 189, 190, 193, "white_f", 0.82)
    c.ellipse(284, 225, 20, 7, "gold", 0.70)

    # Backlit Grandpa silhouette right
    c.ellipse(392, 152, 6, 6, "line")
    c.rect(384, 148, 400, 151, "line")
    c.rect(384, 158, 400, 192, "line")
    c.line(399, 159, 399, 191, "glow_w", 0.78)
    c.rect(387, 192, 392, 222, "line")
    c.rect(394, 192, 399, 222, "line")
    c.line(382, 178, 378, 222, "wood_dk", 0.55, thick=2)
    return c.save("badacsony")


# =========================================================================
# 21. NEW INTERIOR: nappali_1994.png (1994 kisvárosi nappali vendégekkel!)
# =========================================================================
def paint_nappali_1994() -> Image.Image:
    c = MaterialCanvas(seed=1201)
    register_room_mats(c)
    c.ambient = 0.28
    c.point_light(316, 134, 178, 152, 1.10)
    c.point_light(82, 108, 112, 110, 0.52)

    c.draw_room(212, 30, 32, "wall_warm", "wall_ind", "ceil_ind", "wood_dk")
    # Classic subtle vertical 1994 striped wallpaper
    for wx in range(36, 444, 14):
        c.line(wx, 34, wx, 206, "wall_warm", 0.60)
    c.persp_floor(212, 269, 240, 142, "floor_a", "floor_b", scale_u=38, row_k=780, tone_base=0.68, seam_mat="line", checker=False)
    # Persian rug centered under coffee table
    c.ellipse(268, 242, 114, 18, "red", 0.58)
    c.ellipse(268, 242, 92, 14, "gold", 0.62)
    c.ellipse(268, 242, 66, 9, "curt_ind", 0.58)

    # Strictly clipped shuttered window left (x: 38..126, y: 56..158 — aunt walks past outside!)
    c.bevel_box(34, 52, 130, 162, "wood_dk", 0.60)
    with c.clip(38, 56, 126, 158):
        c.grad_v(38, 56, 126, 126, "sky_dsk", 0.12, 0.68)
        c.draw_clouds(38, 126, 62, 98, "sky_dsk", (0.36, 0.56), seed=94)
        c.rect(38, 118, 126, 158, "wall_ind", 0.34)
        c.rect(58, 128, 74, 146, "glow_w", 0.44)
    c.rect(81, 56, 83, 158, "wood_dk", 0.48)
    # Sheer lace side curtains
    for cx0, cx1 in ((36, 52), (112, 128)):
        c.bevel_box(cx0, 54, cx1, 174, "cream", 0.72)

    # Classic Hungarian walnut wall unit (szekrénysor) w/ porcelain & old CRT TV (x: 146..292, y: 74..204)
    c.bevel_box(146, 74, 292, 206, "wood_dk", 0.64)
    for px0 in (148, 198, 244):
        c.bevel_box(px0, 78, px0 + 44, 122, "wood", 0.66)
    c.rect(198, 126, 244, 162, "line")  # TV bay
    c.bevel_box(204, 132, 238, 158, "metal", 0.56)
    c.rect(207, 135, 229, 154, "glass_d", 0.42)
    # Porcelain vase & trinket
    c.bevel_box(164, 140, 172, 156, "white_f", 0.80, edge_mat="line")
    c.bevel_box(262, 142, 274, 156, "blue", 0.76, edge_mat="line")

    # Warm floor lamp (x=316)
    c.rect(314, 140, 317, 212, "wood_dk", 0.56)
    c.poly([(304, 118), (328, 118), (334, 140), (298, 140)], "glow_w", 0.74)

    # Seated guest uncle in plush winged armchair right (x: 342..412, y: 146..226)
    c.ellipse(376, 178, 30, 26, "curt_ind", 0.56)
    c.bevel_box(340, 186, 412, 224, "curt_ind", 0.54)
    c.bevel_box(340, 178, 354, 212, "curt_ind", 0.64)  # left armrest
    c.bevel_box(398, 178, 412, 212, "curt_ind", 0.64)  # right armrest
    # Uncle rounded shoulders, ears, glasses
    c.ellipse(376, 186, 20, 14, "wall_blue", 0.72)
    c.ellipse(376, 158, 9, 11, "cream", 0.70)
    c.ellipse(376, 150, 9, 5, "metal", 0.56)
    c.rect(369, 157, 374, 159, "line")
    c.rect(378, 157, 383, 159, "line")
    c.rect(374, 158, 378, 158, "line")

    # Lace-cloth coffee table foreground center (hotspot x=282 for drawing!)
    c.bevel_box(234, 198, 330, 206, "wood", 0.76)
    c.rect(244, 198, 320, 203, "white_f", 0.86)  # doily runner
    c.rect(240, 206, 244, 232, "wood_dk", 0.52)
    c.rect(320, 206, 324, 232, "wood_dk", 0.52)
    # Porcelain coffee cups + sketchpad waiting
    c.rect(254, 192, 260, 198, "white_f", 0.85)
    c.bevel_box(274, 194, 298, 199, "white_f", 0.90, edge_mat="line")  # sketchpad!
    c.rect(308, 192, 314, 198, "white_f", 0.85)
    return c.save("nappali_1994")


# =========================================================================
# 22. Kisváros, 1994 (fallback exterior kept crisp!)
# =========================================================================
def paint_kisvaros() -> Image.Image:
    c = MaterialCanvas(seed=1251)
    register_room_mats(c)
    c.ambient = 0.28
    c.point_light(192, 128, 155, 138, 0.95)
    c.grad_v(0, 0, VW - 1, 118, "sky_dsk", 0.08, 0.68)
    c.draw_clouds(0, VW - 1, 14, 86, "sky_dsk", (0.28, 0.48, 0.66), seed=94)
    c.poly([(0, 108), (18, 82), (170, 82), (184, 108)], "red", 0.44)
    c.poly([(174, 114), (194, 88), (398, 88), (479, 108), (479, 114)], "red", 0.38)
    c.bevel_box(0, 108, 178, 222, "wall_warm", 0.56, edge_mat=None)
    c.bevel_box(178, 114, 479, 222, "wall_warm", 0.50, edge_mat=None)
    for wx in (113, 238, 342):
        c.bevel_box(wx - 28, 150, wx - 19, 189, "teal", 0.54)
        c.bevel_box(wx + 19, 150, wx + 28, 189, "teal", 0.54)
        c.bevel_box(wx - 19, 150, wx + 19, 189, "wall_ind", 0.48)
    c.bevel_box(392, 146, 424, 222, "wood", 0.60)
    c.rect(191, 128, 194, 224, "line")
    c.rect(188, 122, 197, 127, "glow_w", 0.92)
    c.draw_branch_tree(34, 224, 134, "wood_dk", "leaf_aut", seed=91)
    c.draw_branch_tree(458, 224, 120, "wood_dk", "leaf_aut", seed=92)
    c.persp_floor(218, 269, 240, 172, "asph", "wall_ind", scale_u=44, row_k=540, tone_base=0.60, seam_mat="line", checker=True)
    return c.save("kisvaros_1994")


# =========================================================================
# 23. Táncstúdió Pest (mirror EXACTLY x: 152..433, y: 66..202, barre y: 163!)
# =========================================================================
def paint_tancstudio() -> Image.Image:
    c = MaterialCanvas(seed=1301)
    register_room_mats(c)
    c.ambient = 0.30
    c.point_light(74, 118, 138, 148, 0.85)
    c.point_light(292, 132, 185, 145, 0.62)

    c.draw_room(204, 26, 138, "wall_ind", "wall_ind", "ceil_ind", "wood_dk")
    c.persp_floor(204, 269, 240, 138, "floor_a", "floor_b", scale_u=38, row_k=780, tone_base=0.72, seam_mat="line", checker=False)

    # Two strictly clipped tall twilight arched windows left
    for wx0, wx1 in ((20, 64), (76, 120)):
        c.bevel_box(wx0 - 2, 42, wx1 + 2, 188, "wood_dk", 0.56)
        with c.clip(wx0, 46, wx1, 184):
            c.grad_v(wx0, 46, wx1, 184, "glass_d", 0.14, 0.70)
            c.draw_ragged_pine((wx0 + wx1) // 2, 182, 62, "wall_ind", seed=wx0)
        c.rect((wx0 + wx1) // 2, 46, (wx0 + wx1) // 2 + 1, 184, "wood_dk", 0.48)
        c.rect(wx0, 112, wx1, 115, "wood_dk", 0.48)

    # Large framed wall mirror EXACTLY x: 152..433, y: 66..202
    c.bevel_box(150, 64, 435, 203, "wood_dk", 0.62)
    c.grad_v(152, 66, 433, 202, "glass_d", 0.18, 0.56)
    c.poly([(174, 66), (206, 66), (156, 202), (152, 202)], "glass_d", 0.68)
    c.rect(152, 163, 433, 166, "wood", 0.78)
    c.rect(152, 163, 433, 163, "cream", 0.85)
    for bx in (186, 292, 398):
        c.rect(bx, 166, bx + 3, 174, "wood_dk", 0.48)

    # Crimson curtain edge left + star garland
    c.poly([(0, 0), (14, 0), (10, 210), (0, 210)], "red", 0.54)
    c.line(138, 42, 444, 42, "metal", 0.42)
    for sx in range(160, 440, 34):
        c.rect(sx, 42, sx + 1, 51, "metal", 0.42)
        c.rect(sx - 2, 51, sx + 3, 55, "glow_w", 0.84)
        c.rect(sx, 49, sx + 1, 57, "glow_w", 0.84)

    # Bench & boombox right (hotspot x=452)
    c.bevel_box(442, 198, 476, 204, "wood", 0.68)
    c.rect(444, 204, 448, 228, "wood_dk", 0.52)
    c.bevel_box(446, 184, 472, 198, "metal", 0.50)
    c.ellipse(453, 191, 4, 4, "line")
    c.ellipse(465, 191, 4, 4, "line")
    return c.save("tancstudio")


# =========================================================================
# 24 & 25. Másik város (Ending A) & Fehér szoba (Ending C) — smooth light!
# =========================================================================
def paint_masik_varos() -> Image.Image:
    c = MaterialCanvas(seed=1401)
    register_room_mats(c)
    c.ambient = 0.72
    c.add_mat("stucco_a", "#787096 #a698aa #d4bc9e #ebd2b2", fixed=False)
    c.add_mat("stucco_b", "#70688e #9e90a4 #ccb2a0 #e8d8c2", fixed=False)
    c.grad_v(0, 0, VW - 1, 134, "sky_day", 0.12, 0.88)
    c.draw_clouds(0, VW - 1, 14, 88, "sky_day", (0.58, 0.82, 0.96), seed=101)
    for bx, bw, bh, m in ((0, 114, 118, "stucco_a"), (114, 128, 132, "stucco_b"), (242, 120, 108, "stucco_a"), (362, 118, 124, "stucco_b")):
        c.rect(bx, 200 - bh, bx + bw, 200, m, 0.92)
        c.rect(bx, 200 - bh, bx + 18, 200, m, 0.25)  # cool lavender cast shadow!
        c.rect(bx, 200 - bh - 10, bx + bw, 200 - bh, "red", 0.62)
        for wx in range(bx + 26, bx + bw - 16, 28):
            for wy in range(200 - bh + 18, 168, 30):
                c.bevel_box(wx, wy, wx + 14, wy + 20, "glass_d", 0.66)
    c.bevel_box(24, 152, 92, 200, "teal", 0.64)
    c.bevel_box(20, 146, 96, 156, "red", 0.78)
    c.sign(40, 149, "CAFE", "white_f", 0.96, 1)
    c.draw_branch_tree(104, 204, 116, "wood", "leaf_aut", seed=105)
    c.draw_branch_tree(376, 204, 128, "wood", "leaf_aut", seed=106)
    c.rect(0, 200, VW - 1, 224, "cream", 0.86)
    c.rect(0, 200, VW - 1, 211, "curt_ind", 0.68)  # cool cast shadow on sidewalk
    c.rect(0, 224, VW - 1, 269, "asph", 0.90)
    c.rect(132, 228, 350, 231, "white_f", 0.94)
    c.rect(132, 228, 136, 262, "white_f", 0.94)
    c.rect(346, 228, 350, 262, "white_f", 0.94)
    return c.save("masik_varos")


def paint_feher_szoba() -> Image.Image:
    c = MaterialCanvas(seed=1501)
    c.add_mat("w_soft", "#9aaec4 #b6c6d6 #d2dde6 #eaeef0 #f6f4ee", fixed=False)
    c.add_mat("w_side", "#889cb4 #a4b6c8 #c2d0dc #dbe2e6", fixed=False)
    c.add_mat("f_soft", "#8e9ab2 #adb6c4 #cdd2d8 #e8e6e0", fixed=False)
    c.add_mat("sky_w", "#b2d0e4 #d6e6f0 #f6f4ec", fixed=True)
    c.add_mat("iron", "#343c54 #4c5670 #6c7890", fixed=False)
    c.add_mat("bed_bl", "#9eb4c8 #c0d2e2 #dce6ee", fixed=False)
    c.add_mat("tea", "#b87442 #e8b074 #f8f2e8", fixed=True)
    c.ambient = 0.68
    c.point_light(304, 108, 220, 175, 0.72)
    c.cone_light(304, 160, 84, 240, 108, 0.44)

    c.draw_room(206, 30, 38, "w_soft", "w_side", "w_side", "w_side")
    c.persp_floor(206, 269, 240, 138, "f_soft", None, scale_u=42, row_k=780, tone_base=0.78, seam_mat="w_side", checker=False)
    c.bevel_box(256, 48, 352, 166, "w_side", 0.68, edge_mat="w_side")
    with c.clip(262, 54, 346, 160):
        c.grad_v(262, 54, 346, 160, "sky_w", 0.08, 0.94)
    c.rect(303, 54, 305, 160, "w_side", 0.72)
    c.rect(262, 106, 346, 109, "w_side", 0.72)

    # Iron bed left + crisp white pillow
    c.rect(58, 128, 62, 226, "iron", 0.55)
    c.rect(144, 162, 148, 226, "iron", 0.55)
    c.rect(62, 176, 144, 214, "w_soft", 0.92)
    c.rect(62, 171, 92, 184, "white_f", 0.96)
    c.rect(74, 184, 144, 214, "bed_bl", 0.85)

    # Nightstand + steaming tea mug EXACTLY x=175, y=156
    c.bevel_box(162, 162, 192, 214, "w_side", 0.72, edge_mat="iron")
    c.rect(171, 150, 180, 160, "tea", 0.95)
    c.rect(173, 151, 178, 152, "tea", 0.05)

    # Half-open door right
    c.bevel_box(392, 92, 434, 218, "w_side", 0.55, edge_mat="iron")
    c.rect(396, 96, 422, 218, "sky_w", 0.65)
    c.poly([(422, 96), (438, 104), (438, 224), (422, 218)], "w_soft", 0.78)
    return c.save("feher_szoba")


def save_contact_sheets(prefix: str, names: list[str]) -> None:
    os.makedirs(os.path.dirname(prefix), exist_ok=True)
    tw, th = 320, 180
    chunks = [names[:9], names[9:]]
    for idx, ch in enumerate(chunks, 1):
        if not ch:
            continue
        cols = 3
        rows = (len(ch) + cols - 1) // cols
        board = Image.new("RGBA", (cols * (tw + 8) + 8, rows * (th + 8) + 8), (12, 12, 26, 255))
        for i, nm in enumerate(ch):
            im = Image.open(os.path.join(OUT, f"{nm}.png")).resize((tw, th), Image.Resampling.NEAREST)
            r, cc = divmod(i, cols)
            board.paste(im, (8 + cc * (tw + 8), 8 + r * (th + 8)))
        out_p = f"{prefix}_{idx}.png"
        board.save(out_p)
        print(f"Saved scene contact sheet: {out_p}")


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    print("Painting 25 unified MaterialCanvas 480x270 indie pixel-art scenes...")
    paint_lakas(False)
    paint_lakas(True)
    paint_streets()
    paint_iroda()
    paint_kantin()
    paint_border()
    paint_flida()
    paint_ovi_kint()
    paint_ovi()
    paint_konyha()
    paint_bomido_belul()
    paint_lift()
    paint_badacsony()
    paint_nappali_1994()
    paint_kisvaros()
    paint_tancstudio()
    paint_masik_varos()
    paint_feher_szoba()

    if len(sys.argv) > 1:
        names = [
            "lakas", "lakas_este", "utca_plaza",
            "iroda", "kantin", "dacia_belul",
            "flida", "ovi_kint", "ovi",
            "konyha", "bomido_belul", "lift",
            "badacsony", "nappali_1994", "tancstudio",
            "masik_varos", "feher_szoba", "auto_taj",
        ]
        save_contact_sheets(sys.argv[1].removesuffix(".png"), names)


if __name__ == "__main__":
    main()
