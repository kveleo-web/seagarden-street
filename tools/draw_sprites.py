#!/usr/bin/env python3
"""Hand-crafted indie pixel-art sprite generator for Sea Garden v6.

Pure Python + Pillow (zero AI downsampling), calibrated to origin/claude/jegyzet-dontesek-naplo
(ae78df3) pixel-art rules:
  - Adults:   36x64 frame (foot_y = 61, ~55-57 px visual height)
  - Children: 28x44 frame (foot_y = 42, ~37-38 px visual height)
  - Seated meal: 36x38 frame (flush bottom edge behind canteen marble table)
  - Colored-edge shading (material's own shadow hue, NO harsh black sticker outlines)
  - Neck always flows seamlessly into garment collar; soft 1 px nose curve (no stick nose)
  - Asserts connected_components(frame) == 1 on EVERY single frame!

Outputs all 9 PNG sheets into art/sprites/ and a 3x contact sheet to optional argv[1].
"""
from __future__ import annotations

import math
import os
import sys
from collections import deque
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "art", "sprites")


def hx(s: str) -> tuple[int, int, int]:
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16))


def ramp(c0: str, c1: str, c2: str, c3: str) -> list[tuple[int, int, int]]:
    """[edge/deep, shadow, mid, highlight]"""
    return [hx(c0), hx(c1), hx(c2), hx(c3)]


# Shared natural skin & material ramps (cool-plum shadow shift, warm top-left light)
SKIN_W = ramp("7e4c40", "b4765e", "d69c7e", "eab896")
SKIN_B = ramp("5c3a32", "8a5846", "ad745c", "c99072")  # warm deeper tone for Terrence
EYE_COL = hx("221a22")
EYE_BLINK = hx("7e4c40")
MOUTH_COL = hx("96524e")
CREAM_MUG = ramp("6a6258", "a89e90", "d6ccbc", "efe6d6")
COFFEE = hx("4a2e20")
PHONE_DARK = ramp("12161e", "242c38", "3a4658", "6ae0ea")
PHONE_GLOW = hx("76f0ee")
PHONE_WARM = hx("f4d482")

# Character ramps
BLUEM_HAIR = ramp("4a1c14", "762a1c", "9e3e28", "c05c38")   # rich copper-auburn
BLUEM_COAT = ramp("2c3426", "44503a", "5e6d4e", "7e8e68")   # olive-green flared coat (NO purple!)
BLUEM_TOP = ramp("1e2432", "303a4e", "44506a", "5c6c88")
BLUEM_JEAN = ramp("1c2434", "2c3850", "405070", "5c6e90")
DARK_BOOT = ramp("14121a", "221e2a", "363042", "50485c")

KIDS_HAIR_B = ramp("664e2e", "947444", "be9a5c", "dec082")  # child Bluem blonde
KIDS_RED = ramp("5e1c24", "922c38", "c44650", "de6e74")     # vivid crimson sweater-tunic

TERR_DREAD = ramp("161214", "261f22", "3a3034", "52444a")
TERR_BEARD = ramp("181416", "261e20", "382e30", "4a3e40")
TERR_KNIT = ramp("222826", "343e3a", "4a5850", "64746a")
TERR_JEAN = ramp("181e28", "262e3c", "384456", "4c5a70")

ANYU_HAIR = ramp("6c5838", "9a8052", "c0a470", "dcbe8e")
ANYU_COAT = ramp("243242", "3a4e64", "526c86", "7490aa")
ANYU_PANT = ramp("181e2e", "263046", "364460", "4c5c7c")
WHITE_SHOE = ramp("4e5258", "848a92", "b8bec4", "dce2e6")

OR_CAP = ramp("141820", "222834", "343e4e", "4e5c70")
OR_JACKET = ramp("1a1e24", "2e343c", "464e56", "626c74")
OR_PANT = ramp("14161c", "20242c", "303640", "444c58")
OR_MUST = hx("2c201c")
OR_BADGE = hx("c8a454")

OVO_HAIR = ramp("2a1e18", "463228", "664a3c", "866654")
OVO_COAT = ramp("485450", "70807a", "9aa8a0", "bcc8c0")
OVO_PANT = ramp("221822", "342434", "4a3448", "644860")

KIDA_HAIR = ramp("2a2018", "463426", "68503a", "886c52")
KIDA_TOP = ramp("1e3226", "30503c", "467054", "649272")
KIDB_HAIR = ramp("6e5430", "9e7c48", "c6a264", "e2c288")
KIDB_TOP = ramp("5a3e1c", "8a622e", "b88842", "d8ae62")
KIDC_HAIR = ramp("1e1820", "322836", "4a3c50", "66546c")
KIDC_TOP = ramp("301e32", "4a304e", "6a466e", "8a628e")

MARCI_HAIR = ramp("281e18", "423228", "624a3c", "826654")
MARCI_HOOD = ramp("1e222a", "303642", "464e5e", "606a7c")
NORA_HAIR = ramp("6c5636", "9a7e50", "c0a26c", "dcc08c")
NORA_BLAZ = ramp("584434", "866a50", "b49270", "d2b28e")
KLARA_HAIR = ramp("2e1e1c", "4a302c", "6c4842", "8e645c")
KLARA_TOP = ramp("3c1e26", "5e303c", "864856", "a86472")
ZSOFI_HAIR = ramp("34221a", "54382c", "7a5444", "9e725e")
ZSOFI_CARD = ramp("143a40", "205862", "307a86", "4ca0aa")
CLERK_HAIR = ramp("16161c", "262630", "3a3a48", "525264")
CLERK_VEST = ramp("12141a", "20242e", "323844", "4a5260")


class Canvas:
    """Pixel-art buffer storing (pid, extra_shade) per coordinate for colored-edge shading."""

    def __init__(self, w: int, h: int):
        self.w = w
        self.h = h
        self.buf: dict[tuple[int, int], int] = {}
        self.parts: list[tuple[list[tuple[int, int, int]], bool, int]] = []
        # extra fixed overrides (e.g. eye, nose highlight, badge)
        self.fixed: dict[tuple[int, int], tuple[int, int, int]] = {}

    def part(self, r: list[tuple[int, int, int]], back: bool = False, z_bias: int = 0) -> int:
        self.parts.append((r, back, z_bias))
        return len(self.parts) - 1

    def px(self, x: float, y: float, pid: int):
        ix, iy = int(round(x)), int(round(y))
        if 0 <= ix < self.w and 0 <= iy < self.h:
            self.buf[(ix, iy)] = pid

    def fix(self, x: float, y: float, col: tuple[int, int, int]):
        ix, iy = int(round(x)), int(round(y))
        if 0 <= ix < self.w and 0 <= iy < self.h:
            self.fixed[(ix, iy)] = col

    def rect(self, x0: int, y0: int, x1: int, y1: int, pid: int):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                if 0 <= x < self.w and 0 <= y < self.h:
                    self.buf[(x, y)] = pid

    def capsule(self, a: tuple[float, float], b: tuple[float, float], rad: float, pid: int):
        x0 = max(0, int(math.floor(min(a[0], b[0]) - rad - 1)))
        x1 = min(self.w - 1, int(math.ceil(max(a[0], b[0]) + rad + 1)))
        y0 = max(0, int(math.floor(min(a[1], b[1]) - rad - 1)))
        y1 = min(self.h - 1, int(math.ceil(max(a[1], b[1]) + rad + 1)))
        dx, dy = b[0] - a[0], b[1] - a[1]
        l2 = dx * dx + dy * dy or 1e-6
        r2 = rad * rad
        for y in range(y0, y1 + 1):
            py = y + 0.5
            for x in range(x0, x1 + 1):
                px = x + 0.5
                t = max(0.0, min(1.0, ((px - a[0]) * dx + (py - a[1]) * dy) / l2))
                cx = a[0] + t * dx
                cy = a[1] + t * dy
                if (px - cx) ** 2 + (py - cy) ** 2 <= r2:
                    self.buf[(x, y)] = pid

    def poly(self, pts: list[tuple[float, float]], pid: int):
        xs = [p[0] for p in pts]
        ys = [p[1] for p in pts]
        x0 = max(0, int(math.floor(min(xs))))
        x1 = min(self.w - 1, int(math.ceil(max(xs))))
        y0 = max(0, int(math.floor(min(ys))))
        y1 = min(self.h - 1, int(math.ceil(max(ys))))
        n = len(pts)
        for y in range(y0, y1 + 1):
            py = y + 0.5
            for x in range(x0, x1 + 1):
                px = x + 0.5
                inside = False
                j = n - 1
                for i in range(n):
                    xi, yi = pts[i]
                    xj, yj = pts[j]
                    if (yi > py) != (yj > py) and px < (xj - xi) * (py - yi) / (yj - yi + 1e-9) + xi:
                        inside = not inside
                    j = i
                if inside:
                    self.buf[(x, y)] = pid

    def render(self) -> Image.Image:
        """Render with material colored-edge shading (NO black sticker outline!)."""
        im = Image.new("RGBA", (self.w, self.h), (0, 0, 0, 0))
        opx = im.load()
        for (x, y), pid in self.buf.items():
            if (x, y) in self.fixed:
                opx[x, y] = self.fixed[(x, y)] + (255,)
                continue
            r, back, _ = self.parts[pid]
            same_l = self.buf.get((x - 1, y)) == pid
            same_r = self.buf.get((x + 1, y)) == pid
            same_u = self.buf.get((x, y - 1)) == pid
            same_d = self.buf.get((x, y + 1)) == pid
            out_l = (x - 1, y) not in self.buf
            out_r = (x + 1, y) not in self.buf
            out_u = (x, y - 1) not in self.buf
            out_d = (x, y + 1) not in self.buf

            idx = 2  # midtone
            if not same_l or not same_u:
                idx = 3  # top-left highlight
            if not same_r or not same_d:
                idx = 1  # bottom-right shadow
            if back:
                idx = max(0, idx - 1)
            # Soft colored-edge rim on outer silhouette pixels (right/bottom deeper than top/left)
            if out_r or out_d:
                idx = 0
            elif out_l or out_u:
                idx = 1 if back else min(idx, 2)
            # Gentle internal overlap separation between foreground & background parts
            for qx, qy in ((x - 1, y), (x + 1, y), (x, y + 1)):
                oid = self.buf.get((qx, qy))
                if oid is not None and oid != pid:
                    o_r, o_back, _ = self.parts[oid]
                    if not back and o_back and o_r is r:
                        idx = min(idx, 1)
                        break
            opx[x, y] = r[max(0, min(3, idx))] + (255,)
        return im


def connected_components(im: Image.Image) -> int:
    w, h = im.size
    px = im.load()
    rem = {(x, y) for y in range(h) for x in range(w) if px[x, y][3] > 0}
    n = 0
    while rem:
        n += 1
        q = deque([rem.pop()])
        while q:
            cx, cy = q.popleft()
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    if dx == 0 and dy == 0:
                        continue
                    p = (cx + dx, cy + dy)
                    if p in rem:
                        rem.discard(p)
                        q.append(p)
    return n


def draw_head_right(
    cv: Canvas,
    hx_c: float,
    hy_c: float,
    skin_pid: int,
    hair_pid: int,
    hair_back_pid: int,
    style: str,
    blink: bool = False,
    beard_pid: int | None = None,
    cap_pid: int | None = None,
    mustache: bool = False,
    neck_bot_y: float = 20.0,
    collar_pid: int | None = None,
    child: bool = False,
    sway: float = 0.0,
    glasses: bool = False,
):
    """Draw a slender side-3/4 head facing right with soft 1px nose curve and solid neck-to-collar join."""
    hr = 4.3 if child else 4.7
    # Narrower, subtly forward-leaning neck solid bridge into collar + chin shadow
    nr = 1.65 if child else 1.95
    cv.capsule((hx_c - 0.8, hy_c + hr * 0.65), (hx_c - 0.2, neck_bot_y + 1.5), nr, skin_pid)
    cv.fix(hx_c + 0.5, hy_c + hr * 0.92, SKIN_B[0] if beard_pid is not None else SKIN_W[0])
    if collar_pid is not None:
        cv.capsule((hx_c - 2.6, neck_bot_y + 1.8), (hx_c + 2.2, neck_bot_y + 1.8), 1.9, collar_pid)

    # Rear hair silhouettes (behind face)
    if style == "long_copper":
        cv.poly([
            (hx_c - 4.8, hy_c - 2.0),
            (hx_c + 1.8, hy_c - 4.8),
            (hx_c + 1.2, hy_c + 3.0),
            (hx_c - 2.4, hy_c + 15.5),
            (hx_c - 6.6 + sway * 1.4, hy_c + 14.5),
            (hx_c - 6.0 + sway * 0.7, hy_c + 3.5),
        ], hair_back_pid)
    elif style == "dreads":
        # Shoulder-length dreadlocks hanging back and down past collar!
        for off_x, length in ((-4.8, 16.5), (-3.0, 17.5), (-1.2, 16.0), (-6.2, 15.0)):
            sx = hx_c + off_x
            cv.capsule((sx + 1.0, hy_c - 1.5), (sx + sway * 0.8, hy_c + length), 1.55, hair_back_pid)
    elif style == "ponytail":
        cv.capsule((hx_c - 3.6, hy_c - 1.5), (hx_c - 6.6 + sway, hy_c + 4.8), 1.9, hair_back_pid)
        cv.capsule((hx_c - 6.6 + sway, hy_c + 4.8), (hx_c - 7.0 + sway * 1.4, hy_c + 7.2), 1.5, hair_back_pid)
        # Crimson hair tie
        cv.fix(hx_c - 4.2, hy_c - 0.6, hx("c63844"))
        cv.fix(hx_c - 4.2, hy_c + 0.4, hx("942632"))
    elif style == "bob":
        cv.poly([
            (hx_c - 4.8, hy_c - 1.0),
            (hx_c + 1.6, hy_c - 4.8),
            (hx_c + 0.8, hy_c + 4.8),
            (hx_c - 5.2 + sway * 0.5, hy_c + 6.2),
        ], hair_back_pid)
    elif style == "bun":
        cv.capsule((hx_c - 4.6, hy_c - 1.2), (hx_c - 6.1, hy_c - 0.2), 2.1, hair_back_pid)
    elif style == "wavy":
        cv.poly([
            (hx_c - 5.0, hy_c - 1.6),
            (hx_c + 1.5, hy_c - 4.8),
            (hx_c + 1.0, hy_c + 4.5),
            (hx_c - 3.2, hy_c + 11.2),
            (hx_c - 6.2 + sway, hy_c + 9.2),
        ], hair_back_pid)

    # Rounded head/face mass
    cv.capsule((hx_c - 0.3, hy_c - 0.7), (hx_c + 0.0, hy_c + 1.0), hr, skin_pid)
    # Soft 1 px nose curve flush on face profile (NOT a pointy stick!)
    nose_y = int(round(hy_c + 0.5))
    if not child:
        cv.px(hx_c + hr - 0.05, nose_y, skin_pid)
        # Keep brow/forehead slightly rounded (no forehead spike)
        cv.fix(hx_c + hr - 0.5, nose_y + 1, SKIN_B[1] if beard_pid is not None else SKIN_W[1])
    else:
        cv.px(hx_c + hr - 0.25, nose_y, skin_pid)

    # Subtle jaw beard for Terrence
    if beard_pid is not None:
        cv.capsule((hx_c - 1.5, hy_c + 2.5), (hx_c + 2.5, hy_c + 3.0), 1.9, beard_pid)
        cv.capsule((hx_c + 0.0, hy_c + 3.9), (hx_c + 2.6, hy_c + 3.8), 1.35, beard_pid)

    # Crown hair on top & side temple
    if cap_pid is not None:
        cv.capsule((hx_c - 3.6, hy_c - 1.6), (hx_c - 3.2, hy_c + 1.8), 1.8, hair_back_pid)
        cv.capsule((hx_c - 3.2, hy_c - 3.5), (hx_c + 2.4, hy_c - 3.8), 2.1, cap_pid)
        # Short visor brim
        cv.capsule((hx_c + 1.6, hy_c - 3.1), (hx_c + 5.2, hy_c - 2.6), 0.95, cap_pid)
    else:
        cv.capsule((hx_c - 3.0, hy_c - 2.8), (hx_c + 2.4, hy_c - 3.3), 2.4 if child else 2.6, hair_pid)
        if style == "long_copper":
            cv.capsule((hx_c - 2.2, hy_c - 2.2), (hx_c - 1.5, hy_c + 5.8), 1.7, hair_pid)
        elif style == "dreads":
            # Distinct shoulder-length dread ridges draping past collar
            for off_x, length, tone in ((-2.4, 15.0, TERR_DREAD[3]), (-0.8, 13.5, TERR_DREAD[2]), (-4.1, 14.2, TERR_DREAD[1])):
                cv.capsule((hx_c + off_x, hy_c - 1.8), (hx_c + off_x - 0.5 + sway * 0.5, hy_c + length), 1.25, hair_pid)
                for ry in range(int(hy_c + 2), int(hy_c + length - 1), 3):
                    cv.fix(hx_c + off_x, ry, tone)
            cv.capsule((hx_c + 0.0, hy_c - 3.8), (hx_c + 2.8, hy_c - 2.1), 1.5, hair_pid)
        elif style in ("bob", "wavy"):
            cv.capsule((hx_c - 2.6, hy_c - 1.8), (hx_c - 2.0, hy_c + 4.2), 1.7, hair_pid)
        elif style == "short":
            cv.capsule((hx_c - 3.6, hy_c - 2.2), (hx_c - 3.0, hy_c + 1.8), 1.8, hair_pid)
            cv.capsule((hx_c - 1.6, hy_c - 4.0), (hx_c + 2.5, hy_c - 3.4), 1.8, hair_pid)
        elif style == "messy":
            cv.capsule((hx_c - 3.8, hy_c - 2.4), (hx_c - 3.0, hy_c + 2.2), 1.8, hair_pid)
            cv.capsule((hx_c - 1.2, hy_c - 4.5), (hx_c + 3.0, hy_c - 3.3), 2.0, hair_pid)
            cv.px(hx_c + 3.4, hy_c - 4.3, hair_pid)
        elif style == "ponytail":
            cv.capsule((hx_c - 2.6, hy_c - 2.5), (hx_c + 1.8, hy_c - 3.5), 2.1, hair_pid)
        elif style == "bun":
            cv.capsule((hx_c - 3.0, hy_c - 2.4), (hx_c + 2.6, hy_c - 3.0), 2.2, hair_pid)
            cv.capsule((hx_c - 3.4, hy_c - 1.6), (hx_c - 2.2, hy_c + 2.0), 1.7, hair_pid)

    # Eye & calm mouth
    ex = int(round(hx_c + 2.3))
    ey = int(round(hy_c - 0.5))
    cv.fix(ex, ey, EYE_BLINK if blink else EYE_COL)
    if not child and not blink:
        cv.fix(ex, ey + 1, EYE_COL if style != "ponytail" else SKIN_W[2])
    if glasses:
        rim = hx("96a8b8")
        glint = hx("dcecf4")
        cv.fix(ex - 1, ey - 1, rim)
        cv.fix(ex, ey - 1, rim)
        cv.fix(ex + 1, ey - 1, rim)
        cv.fix(ex + 1, ey, glint)
        cv.fix(ex - 1, ey + 1, rim)
        cv.fix(ex, ey + 1, rim)
        cv.fix(ex - 2, ey, rim)
    if mustache:
        cv.fix(hx_c + 2.4, hy_c + 2.0, OR_MUST)
        cv.fix(hx_c + 3.6, hy_c + 2.0, OR_MUST)
    elif beard_pid is None and not child:
        cv.fix(hx_c + 2.2, hy_c + 2.4, MOUTH_COL)


def draw_standing_adult(
    cfg: dict,
    phase: float | None = None,
    breath: int = 0,
    reach: float = 0.0,
    blink: bool = False,
    tense: bool = False,
    mug: int = 0,  # 0 none, 1 holding low, 2 raising, 3 sipping
    halt_hand: bool = False,
) -> Image.Image:
    cv = Canvas(36, 64)
    foot_y = 61
    cx = 17.5

    # Part order: back arm, back leg, coat tail/hair back, torso, front leg, neck+head, front arm
    skin_r = cfg.get("skin", SKIN_W)
    p_arm_b = cv.part(cfg["top"], back=True)
    p_hand_b = cv.part(skin_r, back=True)
    p_leg_b = cv.part(cfg["pant"], back=True)
    p_shoe_b = cv.part(cfg["shoe"], back=True)
    p_hair_b = cv.part(cfg["hair"], back=True)
    p_leg_f = cv.part(cfg["pant"])
    p_shoe_f = cv.part(cfg["shoe"])
    p_torso = cv.part(cfg["top"])
    p_inner = cv.part(cfg["inner"]) if cfg.get("inner") else p_torso
    p_skin = cv.part(skin_r)
    p_hair = cv.part(cfg["hair"])
    p_beard = cv.part(cfg["beard"]) if cfg.get("beard") else None
    p_cap = cv.part(cfg["cap"]) if cfg.get("cap") else None
    p_arm_f = cv.part(cfg["top"])
    p_hand_f = cv.part(skin_r)
    p_mug = cv.part(CREAM_MUG)

    Lc, Ls = 12.0, 12.5
    stride = 23.0 if phase is not None else 0.0

    def leg_angles(f: float) -> tuple[float, float]:
        if phase is None:
            return math.radians(3.0 if f == 0 else -1.5), math.radians(-2.5 if f == 0 else -1.0)
        s = math.sin(f)
        # Only bend knee during the forward-lifting swing half (s < 0 -> leg trailing/lifting)
        swing = max(0.0, -math.cos(f))
        th = math.radians(stride) * s
        kb = math.radians(3 + 28 * (swing ** 1.4))
        return th, th - kb

    th_f, sh_f = leg_angles(phase or 0.0)
    th_b, sh_b = leg_angles((phase or math.pi) + math.pi)

    # Plant supporting ankle squarely at foot_y - 1.5
    drop_f = Lc * math.cos(th_f) + Ls * math.cos(sh_f)
    drop_b = Lc * math.cos(th_b) + Ls * math.cos(sh_b)
    hip_y = (foot_y - 2.0) - max(drop_f, drop_b) + breath * 0.6
    if tense:
        hip_y += 0.8

    sh_y = hip_y - 17.5 + (1.0 if tense else 0.0)
    torso_lean = 0.6 if phase is not None else (0.7 if tense else 0.0)
    hx_c = cx + torso_lean * 1.2
    hy_c = sh_y - 7.0 + breath * 0.4 + (0.8 if tense else 0.0)

    def draw_leg(th: float, sh: float, pid_l: int, pid_s: int):
        kx = cx + Lc * math.sin(th)
        ky = hip_y + Lc * math.cos(th)
        ax = kx + Ls * math.sin(sh)
        ay = ky + Ls * math.cos(sh)
        cv.capsule((cx, hip_y), (kx, ky), 2.75, pid_l)
        # Subtle back calf curve
        cmx = kx * 0.65 + ax * 0.35 - 0.65
        cmy = ky * 0.65 + ay * 0.35
        cv.capsule((kx, ky), (cmx, cmy), 2.45, pid_l)
        cv.capsule((cmx, cmy), (ax, ay), 2.05, pid_l)
        cv.capsule((ax - 0.8, ay + 0.8), (ax + 3.0, ay + 1.0), 1.9, pid_s)

    def draw_arm(ang: float, elb_bend: float, pid_a: int, pid_h: int, ext: float = 1.0):
        ua, fa = 8.2 * ext, 7.8 * ext
        sx = cx + torso_lean * 0.6 + (1.2 if tense else 0.0)
        sy = sh_y + 1.6
        ex = sx + ua * math.sin(ang)
        ey = sy + ua * math.cos(ang)
        wx = ex + fa * math.sin(ang + elb_bend)
        wy = ey + fa * math.cos(ang + elb_bend)
        cv.capsule((sx, sy), (ex, ey), 2.1, pid_a)
        cv.capsule((ex, ey), (wx, wy), 1.85, pid_a)
        # Solid tapered hand block (no sausage fingers)
        cv.capsule((wx, wy), (wx + 0.9, wy + 0.6), 1.35, pid_h)
        return (wx, wy)

    sway = math.sin((phase or 0.0) - 0.7) * (1.2 if phase is not None else 0.0)

    # 1. Back arm
    arm_ang = -math.radians(22) * math.sin(phase) if phase is not None else math.radians(4)
    if mug == 0 and reach == 0 and not halt_hand:
        draw_arm(arm_ang, math.radians(10), p_arm_b, p_hand_b)

    # 2. Back leg
    draw_leg(th_b, sh_b, p_leg_b, p_shoe_b)

    # 3. Torso / Coat silhouette (chest under chin, subtle waist tuck, gentle hip flare)
    coat_flare = cfg.get("flare", 0.0)
    coat_len = cfg.get("coat_len", 19.0)
    cv.poly([
        (cx - 4.2 + torso_lean, sh_y - 0.2),
        (cx + 3.9 + torso_lean, sh_y - 0.2),
        (cx + 3.3 + torso_lean * 0.5, sh_y + 9.2),
        (cx + 5.1 + coat_flare, sh_y + coat_len),
        (cx - 5.1 - coat_flare - sway * 0.4, sh_y + coat_len),
        (cx - 3.6 + torso_lean * 0.4, sh_y + 9.2),
    ], p_torso)
    # Soft chest/collar shape
    cv.capsule((cx - 1.5 + torso_lean, sh_y + 0.8), (cx + 2.0 + torso_lean, sh_y + 0.8), 3.0, p_torso)
    if cfg.get("inner"):
        cv.rect(int(cx + 1), int(sh_y + 1), int(cx + 3), int(sh_y + 12), p_inner)
    if cfg.get("badge"):
        cv.fix(cx + 2, sh_y + 5, OR_BADGE)
        cv.fix(cx + 2, sh_y + 8, hx("6c747e"))
        cv.fix(cx + 2, sh_y + 11, hx("6c747e"))

    # 4. Front leg
    draw_leg(th_f, sh_f, p_leg_f, p_shoe_f)

    # 5. Head & Neck connected seamlessly to collar
    draw_head_right(
        cv, hx_c, hy_c,
        skin_pid=p_skin,
        hair_pid=p_hair,
        hair_back_pid=p_hair_b,
        style=cfg["hair_style"],
        blink=blink,
        beard_pid=p_beard,
        cap_pid=p_cap,
        mustache=cfg.get("mustache", False),
        neck_bot_y=sh_y + 1.0,
        collar_pid=p_torso,
        child=False,
        sway=sway,
    )

    # 6. Front arm (reach, guarded/tense hunch, mug sip, halt hand, or walk swing)
    if reach > 0.0:
        ang_r = math.radians(52 + reach * 34)
        draw_arm(ang_r, math.radians(-8 + reach * 12), p_arm_f, p_hand_f, ext=1.06)
    elif halt_hand:
        wx, wy = draw_arm(math.radians(78), math.radians(48), p_arm_f, p_hand_f)
        cv.capsule((wx, wy), (wx, wy - 2.6), 1.4, p_hand_f)
    elif mug > 0:
        if mug == 1:
            wx, wy = draw_arm(math.radians(22), math.radians(66), p_arm_f, p_hand_f)
        elif mug == 2:
            wx, wy = draw_arm(math.radians(38), math.radians(82), p_arm_f, p_hand_f)
        else:
            wx, wy = draw_arm(math.radians(54), math.radians(96), p_arm_f, p_hand_f)
        # Cream coffee mug held firmly in hand
        cv.rect(int(round(wx)) - 1, int(round(wy)) - 3, int(round(wx)) + 3, int(round(wy)) + 1, p_mug)
        cv.fix(round(wx) + 1, round(wy) - 3, COFFEE)
    elif tense:
        # Guarded hunched arm tucked tight across torso
        draw_arm(math.radians(6), math.radians(48), p_arm_f, p_hand_f)
    else:
        f_ang = math.radians(22) * math.sin(phase) if phase is not None else -math.radians(3)
        draw_arm(f_ang, math.radians(12), p_arm_f, p_hand_f)

    return cv.render()


def draw_standing_child(cfg: dict, phase: float | None = None, breath: int = 0, blink: bool = False) -> Image.Image:
    cv = Canvas(28, 44)
    foot_y = 42
    cx = 13.5

    p_arm_b = cv.part(cfg["top"], back=True)
    p_hand_b = cv.part(SKIN_W, back=True)
    p_leg_b = cv.part(cfg["pant"], back=True)
    p_shoe_b = cv.part(cfg["shoe"], back=True)
    p_hair_b = cv.part(cfg["hair"], back=True)
    p_leg_f = cv.part(cfg["pant"])
    p_shoe_f = cv.part(cfg["shoe"])
    p_torso = cv.part(cfg["top"])
    p_skin = cv.part(SKIN_W)
    p_hair = cv.part(cfg["hair"])
    p_arm_f = cv.part(cfg["top"])
    p_hand_f = cv.part(SKIN_W)

    Lc, Ls = 6.8, 7.0
    stride = 28.0 if phase is not None else 0.0

    def leg_angles(f: float) -> tuple[float, float]:
        if phase is None:
            return math.radians(1.5 if f == 0 else -1.5), math.radians(1.5)
        swing = max(0.0, -math.cos(f))
        th = math.radians(stride) * math.sin(f)
        kb = math.radians(3 + 26 * (swing ** 1.35))
        return th, th - kb

    th_f, sh_f = leg_angles(phase or 0.0)
    th_b, sh_b = leg_angles((phase or math.pi) + math.pi)
    hip_y = (foot_y - 1.8) - max(
        Lc * math.cos(th_f) + Ls * math.cos(sh_f),
        Lc * math.cos(th_b) + Ls * math.cos(sh_b),
    ) + breath * 0.5
    sh_y = hip_y - 11.2
    hx_c = cx + (0.6 if phase is not None else 0.0)
    hy_c = sh_y - 5.6 + breath * 0.3
    sway = math.sin((phase or 0.0) - 0.8) * (1.2 if phase is not None else 0.0)

    def draw_leg(th: float, sh: float, pid_l: int, pid_s: int):
        kx = cx + Lc * math.sin(th)
        ky = hip_y + Lc * math.cos(th)
        ax = kx + Ls * math.sin(sh)
        ay = ky + Ls * math.cos(sh)
        cv.capsule((cx, hip_y), (kx, ky), 2.0, pid_l)
        cv.capsule((kx, ky), (ax, ay), 1.75, pid_l)
        cv.capsule((ax - 0.6, ay + 0.6), (ax + 2.3, ay + 0.8), 1.55, pid_s)

    def draw_arm(ang: float, elb_bend: float, pid_a: int, pid_h: int):
        sx, sy = cx, sh_y + 1.5
        ex = sx + 5.6 * math.sin(ang)
        ey = sy + 5.6 * math.cos(ang)
        wx = ex + 5.2 * math.sin(ang + elb_bend)
        wy = ey + 5.2 * math.cos(ang + elb_bend)
        cv.capsule((sx, sy), (ex, ey), 1.65, pid_a)
        cv.capsule((ex, ey), (wx, wy), 1.5, pid_a)
        cv.capsule((wx, wy), (wx + 0.6, wy + 0.4), 1.25, pid_h)

    draw_arm(-math.radians(24) * math.sin(phase) if phase is not None else math.radians(4), math.radians(8), p_arm_b, p_hand_b)
    draw_leg(th_b, sh_b, p_leg_b, p_shoe_b)

    cv.poly([
        (cx - 3.0, sh_y),
        (cx + 3.0, sh_y),
        (cx + 4.3, sh_y + 7.4),  # toddler tummy
        (cx + 4.0, sh_y + 12.2),
        (cx - 4.2, sh_y + 12.2),
        (cx - 2.9, sh_y + 6.4),  # subtle concave lower back
    ], p_torso)
    cv.capsule((cx - 0.8, sh_y + 0.6), (cx + 1.2, sh_y + 0.6), 2.4, p_torso)

    draw_leg(th_f, sh_f, p_leg_f, p_shoe_f)

    draw_head_right(
        cv, hx_c, hy_c,
        skin_pid=p_skin,
        hair_pid=p_hair,
        hair_back_pid=p_hair_b,
        style=cfg["hair_style"],
        blink=blink,
        neck_bot_y=sh_y + 0.8,
        collar_pid=p_torso,
        child=True,
        sway=sway,
    )

    draw_arm(math.radians(24) * math.sin(phase) if phase is not None else -math.radians(2), math.radians(10), p_arm_f, p_hand_f)
    return cv.render()


def draw_climbing_child(step: int = 0) -> Image.Image:
    """Rear-view climbing frame (28x44 cell, foot_y=42) for Bluem climbing the red rocket ladder."""
    cv = Canvas(28, 44)
    cx = 13.5
    p_hair = cv.part(KIDS_HAIR_B)
    p_top = cv.part(KIDS_RED)
    p_pant = cv.part(BLUEM_JEAN)
    p_shoe = cv.part(DARK_BOOT)
    p_skin = cv.part(SKIN_W)

    la = (-1.0 if step in (0, 1) else 1.0)
    ra = -la
    l_hand_y = 12.0 + (0.0 if step == 0 else (3.5 if step == 1 else (5.5 if step == 2 else 2.5)))
    r_hand_y = 12.0 + (5.5 if step == 0 else (2.5 if step == 1 else (0.0 if step == 2 else 3.5)))
    l_foot_y = 39.0 - (3.5 if step in (2, 3) else 0.0)
    r_foot_y = 39.0 - (3.5 if step in (0, 1) else 0.0)

    # Legs bent onto rungs
    cv.capsule((cx - 2.6, 29.0), (cx - 4.0, l_foot_y - 4.5), 2.0, p_pant)
    cv.capsule((cx - 4.0, l_foot_y - 4.5), (cx - 3.2, l_foot_y), 1.8, p_pant)
    cv.capsule((cx - 3.8, l_foot_y + 0.6), (cx - 2.0, l_foot_y + 0.6), 1.5, p_shoe)
    cv.capsule((cx + 2.6, 29.0), (cx + 4.0, r_foot_y - 4.5), 2.0, p_pant)
    cv.capsule((cx + 4.0, r_foot_y - 4.5), (cx + 3.2, r_foot_y), 1.8, p_pant)
    cv.capsule((cx + 2.0, r_foot_y + 0.6), (cx + 3.8, r_foot_y + 0.6), 1.5, p_shoe)

    # Arms reaching up along rungs
    cv.capsule((cx - 3.4, 19.0), (cx - 5.2, l_hand_y + 3.5), 1.65, p_top)
    cv.capsule((cx - 5.2, l_hand_y + 3.5), (cx - 3.6, l_hand_y), 1.45, p_top)
    cv.capsule((cx - 3.6, l_hand_y), (cx - 3.4, l_hand_y - 1.0), 1.25, p_skin)
    cv.capsule((cx + 3.4, 19.0), (cx + 5.2, r_hand_y + 3.5), 1.65, p_top)
    cv.capsule((cx + 5.2, r_hand_y + 3.5), (cx + 3.6, r_hand_y), 1.45, p_top)
    cv.capsule((cx + 3.6, r_hand_y), (cx + 3.4, r_hand_y - 1.0), 1.25, p_skin)

    # Back of crimson tunic
    cv.poly([(cx - 3.8, 17.5), (cx + 3.8, 17.5), (cx + 4.8, 29.5), (cx - 4.8, 29.5)], p_top)
    # Neck + rear blonde head + ponytail & crimson tie
    cv.capsule((cx, 15.2), (cx, 18.0), 1.6, p_skin)
    cv.capsule((cx, 10.6), (cx, 12.2), 4.2, p_hair)
    cv.capsule((cx + 0.4 * la, 12.6), (cx + 0.8 * la, 16.4), 1.8, p_hair)
    cv.fix(cx + 0.2 * la, 12.6, hx("c63844"))
    cv.fix(cx + 0.2 * la, 13.6, hx("942632"))
    return cv.render()


KAMASZ_HAIR = ramp("3a241a", "5c3a28", "7e5238", "9e6e4c")   # chestnut shoulder-length hair
KAMASZ_TOP = ramp("182834", "243c4c", "325268", "46708a")    # muted petrol-navy sweater
KAMASZ_JEAN = ramp("181e2c", "242e44", "344260", "4a5c80")   # dark jeans


def draw_standing_teen(phase: float | None = None, breath: int = 0, hop: bool = False, blink: bool = False) -> Image.Image:
    """~10-12yo Bluem (36x54 cell, foot_y=52, ~46px visual height) with thin glasses glint."""
    cv = Canvas(36, 54)
    foot_y = 52
    cx = 17.5

    p_arm_b = cv.part(KAMASZ_TOP, back=True)
    p_hand_b = cv.part(SKIN_W, back=True)
    p_leg_b = cv.part(KAMASZ_JEAN, back=True)
    p_shoe_b = cv.part(DARK_BOOT, back=True)
    p_hair_b = cv.part(KAMASZ_HAIR, back=True)
    p_leg_f = cv.part(KAMASZ_JEAN)
    p_shoe_f = cv.part(DARK_BOOT)
    p_torso = cv.part(KAMASZ_TOP)
    p_skin = cv.part(SKIN_W)
    p_hair = cv.part(KAMASZ_HAIR)
    p_arm_f = cv.part(KAMASZ_TOP)
    p_hand_f = cv.part(SKIN_W)

    Lc, Ls = 9.0, 9.2
    stride = 26.0 if phase is not None else 0.0

    def leg_angles(f: float) -> tuple[float, float]:
        if hop:
            return math.radians(18 if f == 0 else -16), math.radians(-16 if f == 0 else -34)
        if phase is None:
            return math.radians(3.0 if f == 0 else -1.5), math.radians(-2.2 if f == 0 else -1.0)
        swing = max(0.0, -math.cos(f))
        th = math.radians(stride) * math.sin(f)
        kb = math.radians(3 + 28 * (swing ** 1.35))
        return th, th - kb

    th_f, sh_f = leg_angles(phase or 0.0)
    th_b, sh_b = leg_angles((phase or math.pi) + math.pi)
    hip_y = (foot_y - 2.0) - max(
        Lc * math.cos(th_f) + Ls * math.cos(sh_f),
        Lc * math.cos(th_b) + Ls * math.cos(sh_b),
    ) + breath * 0.5
    sh_y = hip_y - 14.5
    hx_c = cx + (0.7 if (phase is not None or hop) else 0.0)
    hy_c = sh_y - 6.6 + breath * 0.3
    sway = math.sin((phase or 0.0) - 0.7) * (1.2 if phase is not None else 0.0)

    def draw_leg(th: float, sh: float, pid_l: int, pid_s: int):
        kx = cx + Lc * math.sin(th)
        ky = hip_y + Lc * math.cos(th)
        ax = kx + Ls * math.sin(sh)
        ay = ky + Ls * math.cos(sh)
        cv.capsule((cx, hip_y), (kx, ky), 2.35, pid_l)
        cmx = kx * 0.65 + ax * 0.35 - 0.5
        cmy = ky * 0.65 + ay * 0.35
        cv.capsule((kx, ky), (cmx, cmy), 2.1, pid_l)
        cv.capsule((cmx, cmy), (ax, ay), 1.85, pid_l)
        cv.capsule((ax - 0.7, ay + 0.7), (ax + 2.6, ay + 0.9), 1.75, pid_s)

    def draw_arm(ang: float, elb_bend: float, pid_a: int, pid_h: int):
        sx, sy = cx, sh_y + 1.6
        ex = sx + 6.9 * math.sin(ang)
        ey = sy + 6.9 * math.cos(ang)
        wx = ex + 6.4 * math.sin(ang + elb_bend)
        wy = ey + 6.4 * math.cos(ang + elb_bend)
        cv.capsule((sx, sy), (ex, ey), 1.9, pid_a)
        cv.capsule((ex, ey), (wx, wy), 1.7, pid_a)
        cv.capsule((wx, wy), (wx + 0.7, wy + 0.4), 1.25, pid_h)

    if hop:
        draw_arm(math.radians(-38), math.radians(-18), p_arm_b, p_hand_b)
    else:
        draw_arm(-math.radians(22) * math.sin(phase) if phase is not None else math.radians(4), math.radians(9), p_arm_b, p_hand_b)
    draw_leg(th_b, sh_b, p_leg_b, p_shoe_b)

    cv.poly([
        (cx - 3.6, sh_y),
        (cx + 3.5, sh_y),
        (cx + 3.1, sh_y + 7.5),
        (cx + 4.3, hip_y + 1.4),
        (cx - 4.3, hip_y + 1.4),
        (cx - 3.3, sh_y + 7.5),
    ], p_torso)
    cv.capsule((cx - 1.2, sh_y + 0.7), (cx + 1.5, sh_y + 0.7), 2.6, p_torso)

    draw_leg(th_f, sh_f, p_leg_f, p_shoe_f)

    draw_head_right(
        cv, hx_c, hy_c,
        skin_pid=p_skin,
        hair_pid=p_hair,
        hair_back_pid=p_hair_b,
        style="wavy",
        blink=blink,
        neck_bot_y=sh_y + 0.9,
        collar_pid=p_torso,
        child=False,
        sway=sway,
        glasses=True,
    )

    if hop:
        draw_arm(math.radians(52), math.radians(-14), p_arm_f, p_hand_f)
    else:
        draw_arm(math.radians(22) * math.sin(phase) if phase is not None else -math.radians(2), math.radians(10), p_arm_f, p_hand_f)
    return cv.render()


def draw_seated_desk(cfg: dict, pose: int = 0) -> Image.Image:
    """Crisp seated office colleague facing slightly right in a 36x64 cell.

    Torso sits between y=25..47 so desk top (y=212 when actor.y=234) hides lower lap cleanly!
    pose: 0 typing low, 1 typing shifted, 2 glancing at phone/turning
    """
    cv = Canvas(36, 64)
    cx = 16.5
    sh_y = 26.5 + (0.6 if pose == 1 else 0.0)
    hy_c = 19.2 + (0.6 if pose == 1 else 0.0)
    hx_c = cx + (1.0 if pose == 2 else 0.6)

    p_hair_b = cv.part(cfg["hair"], back=True)
    p_leg_b = cv.part(cfg["pant"], back=True)
    p_arm_b = cv.part(cfg["top"], back=True)
    p_torso = cv.part(cfg["top"])
    p_leg_f = cv.part(cfg["pant"])
    p_skin = cv.part(SKIN_W)
    p_hair = cv.part(cfg["hair"])
    p_arm_f = cv.part(cfg["top"])
    p_hand = cv.part(SKIN_W)
    p_phone = cv.part(PHONE_DARK)

    # Seated thigh tucked behind desk edge
    cv.capsule((cx, 45.5), (cx + 10.5, 45.5), 3.0, p_leg_b)
    cv.capsule((cx - 0.5, 46.5), (cx + 10.5, 46.5), 3.1, p_leg_f)
    cv.capsule((cx + 10.0, 46.5), (cx + 10.2, 57.5), 2.4, p_leg_f)

    # Back arm reaching forward toward keyboard
    cv.capsule((cx + 0.5, sh_y + 2.0), (cx + 6.5, sh_y + 10.0), 2.0, p_arm_b)
    cv.capsule((cx + 6.5, sh_y + 10.0), (cx + 12.2, sh_y + 12.0 + (pose == 1)), 1.7, p_arm_b)

    # Torso slightly leaned forward at workstation
    cv.poly([
        (cx - 4.0, sh_y),
        (cx + 3.8, sh_y),
        (cx + 4.4, 46.5),
        (cx - 4.6, 46.5),
    ], p_torso)
    cv.capsule((cx - 1.2, sh_y + 0.8), (cx + 1.8, sh_y + 0.8), 2.9, p_torso)

    draw_head_right(
        cv, hx_c, hy_c,
        skin_pid=p_skin,
        hair_pid=p_hair,
        hair_back_pid=p_hair_b,
        style=cfg["hair_style"],
        blink=False,
        neck_bot_y=sh_y + 0.8,
        collar_pid=p_torso,
        child=False,
        sway=0.0,
    )

    # Front arm + personal prop gesture
    if pose == 2 and cfg.get("prop") == "phone":
        cv.capsule((cx, sh_y + 2.0), (cx + 5.2, sh_y + 9.2), 2.05, p_arm_f)
        cv.capsule((cx + 5.2, sh_y + 9.2), (cx + 9.8, sh_y + 4.5), 1.8, p_arm_f)
        cv.capsule((cx + 9.8, sh_y + 4.5), (cx + 10.8, sh_y + 3.6), 1.4, p_hand)
        cv.rect(int(cx + 10), int(sh_y), int(cx + 13), int(sh_y + 5), p_phone)
        cv.fix(cx + 11, sh_y + 2, PHONE_GLOW if cfg.get("cyan") else PHONE_WARM)
        cv.fix(cx + 12, sh_y + 2, PHONE_GLOW if cfg.get("cyan") else PHONE_WARM)
    elif pose == 2 and cfg.get("prop") == "earbud":
        cv.capsule((cx, sh_y + 2.0), (cx + 5.0, sh_y + 8.0), 2.05, p_arm_f)
        cv.capsule((cx + 5.0, sh_y + 8.0), (cx + 1.8, hy_c + 2.0), 1.75, p_arm_f)
        cv.capsule((cx + 1.8, hy_c + 2.0), (cx + 1.8, hy_c + 1.0), 1.4, p_hand)
    else:
        dy = -1.0 if pose == 1 else 0.0
        cv.capsule((cx, sh_y + 2.0), (cx + 5.8, sh_y + 10.5), 2.05, p_arm_f)
        cv.capsule((cx + 5.8, sh_y + 10.5), (cx + 12.0, sh_y + 12.5 + dy), 1.8, p_arm_f)
        cv.capsule((cx + 12.0, sh_y + 12.5 + dy), (cx + 13.0, sh_y + 12.6 + dy), 1.45, p_hand)

    return cv.render()


def draw_seated_bluem_canteen(pose: int = 0) -> Image.Image:
    """Crisp seated Bluem facing right in 36x38 cell, flush bottom edge behind canteen marble table."""
    cv = Canvas(36, 38)
    cx = 16.0
    sh_y = 15.8 + (0.6 if pose == 2 else 0.0)
    hy_c = 8.4 + (0.8 if pose == 2 else 0.0)
    hx_c = cx + (1.2 if pose == 2 else 0.4)

    p_hair_b = cv.part(BLUEM_HAIR, back=True)
    p_arm_b = cv.part(BLUEM_COAT, back=True)
    p_torso = cv.part(BLUEM_COAT)
    p_inner = cv.part(BLUEM_TOP)
    p_skin = cv.part(SKIN_W)
    p_hair = cv.part(BLUEM_HAIR)
    p_arm_f = cv.part(BLUEM_COAT)
    p_hand = cv.part(SKIN_W)
    p_fork = cv.part(WHITE_SHOE)

    # Back arm resting along table
    cv.capsule((cx + 0.5, sh_y + 2.0), (cx + 6.5, sh_y + 10.0), 2.0, p_arm_b)
    cv.capsule((cx + 6.5, sh_y + 10.0), (cx + 12.0, 35.5), 1.8, p_arm_b)

    # Olive coat torso flush to bottom edge (y=37)
    cv.poly([
        (cx - 4.2, sh_y),
        (cx + 3.8, sh_y),
        (cx + 5.2, 37),
        (cx - 5.2, 37),
    ], p_torso)
    cv.capsule((cx - 1.0, sh_y + 0.8), (cx + 1.8, sh_y + 0.8), 2.8, p_torso)
    cv.rect(int(cx + 1), int(sh_y + 1), int(cx + 3), 30, p_inner)

    draw_head_right(
        cv, hx_c, hy_c,
        skin_pid=p_skin,
        hair_pid=p_hair,
        hair_back_pid=p_hair_b,
        style="long_copper",
        blink=False,
        neck_bot_y=sh_y + 0.8,
        collar_pid=p_torso,
        child=False,
    )

    if pose == 0:
        wx, wy = cx + 10.5, 33.5
        cv.capsule((cx, sh_y + 2.0), (cx + 5.5, sh_y + 11.0), 2.05, p_arm_f)
        cv.capsule((cx + 5.5, sh_y + 11.0), (wx, wy), 1.8, p_arm_f)
        cv.capsule((wx, wy), (wx + 1.2, wy), 1.4, p_hand)
    elif pose == 1:
        wx, wy = cx + 10.5, sh_y + 4.5
        cv.capsule((cx, sh_y + 2.0), (cx + 5.5, sh_y + 10.5), 2.05, p_arm_f)
        cv.capsule((cx + 5.5, sh_y + 10.5), (wx, wy), 1.8, p_arm_f)
        cv.capsule((wx, wy), (wx + 0.8, wy - 0.6), 1.4, p_hand)
        cv.capsule((wx + 1.0, wy - 1.0), (wx + 3.0, wy - 5.0), 0.7, p_fork)
    else:
        wx, wy = cx + 7.2, hy_c + 3.0
        cv.capsule((cx, sh_y + 2.0), (cx + 6.5, sh_y + 9.0), 2.05, p_arm_f)
        cv.capsule((cx + 6.5, sh_y + 9.0), (wx, wy), 1.8, p_arm_f)
        cv.capsule((wx, wy), (wx - 0.5, wy - 0.4), 1.4, p_hand)
        cv.capsule((wx - 0.5, wy - 0.5), (hx_c + 3.2, hy_c + 2.4), 0.7, p_fork)

    return cv.render()


def _mix_ramp(r0: list[tuple[int, int, int]], r1: list[tuple[int, int, int]], t: float) -> list[tuple[int, int, int]]:
    return [
        (
            int(a[0] + (b[0] - a[0]) * t),
            int(a[1] + (b[1] - a[1]) * t),
            int(a[2] + (b[2] - a[2]) * t),
        )
        for a, b in zip(r0, r1)
    ]


OR_DEMON_RAMP = ramp("0d0e22", "181a38", "282c54", "404474")


def draw_or_arny(k: float) -> Image.Image:
    """Morphing demon-to-human border guard (64x96 cell, foot_y=92).

    k=0.0: towering ~84px horned deep-indigo demon silhouette
    k=1.0: ordinary ~54px flat-capped human border guard
    """
    cv = Canvas(64, 96)
    cx = 32.0
    foot_y = 92.0
    d_amt = 1.0 - max(0.0, min(1.0, k))  # 1=demon, 0=human
    body_h = 54.0 + 30.0 * d_amt
    head_r = 4.9 + 2.2 * d_amt
    sh_w = 5.4 + 6.8 * d_amt
    cape_flare = 1.5 + 8.5 * d_amt

    p_coat = cv.part(_mix_ramp(OR_DEMON_RAMP, OR_JACKET, k))
    p_pant = cv.part(_mix_ramp(OR_DEMON_RAMP, OR_PANT, k))
    p_cap = cv.part(_mix_ramp(OR_DEMON_RAMP, OR_CAP, k))
    p_skin = cv.part(_mix_ramp(OR_DEMON_RAMP, SKIN_W, k))
    p_horn = cv.part(OR_DEMON_RAMP)

    leg_h = body_h * 0.43
    torso_h = body_h * 0.34
    hip_y = foot_y - leg_h
    sh_y = hip_y - torso_h
    hy_c = sh_y - head_r * 1.15

    # Legs / towering shadow base
    cv.capsule((cx - 2.6 - d_amt * 2.0, hip_y), (cx - 3.2 - d_amt * 2.2, foot_y - 1.5), 2.8 + d_amt * 1.8, p_pant)
    cv.capsule((cx + 2.6 + d_amt * 2.0, hip_y), (cx + 3.2 + d_amt * 2.2, foot_y - 1.5), 2.8 + d_amt * 1.8, p_pant)

    # Torso / wide billowing demon shoulders -> crisp uniform jacket
    cv.poly([
        (cx - sh_w, sh_y),
        (cx + sh_w, sh_y),
        (cx + sh_w * 0.72 + cape_flare, hip_y + 4.0 + d_amt * 6.0),
        (cx - sh_w * 0.72 - cape_flare, hip_y + 4.0 + d_amt * 6.0),
    ], p_coat)
    cv.capsule((cx - sh_w * 0.65, sh_y + 1.0), (cx + sh_w * 0.65, sh_y + 1.0), 2.8 + d_amt * 2.0, p_coat)

    # Arms + elongated shadow claws fading into uniform sleeves
    arm_len = 15.0 + 14.0 * d_amt
    for side in (-1.0, 1.0):
        ax0, ay0 = cx + side * (sh_w - 0.6), sh_y + 2.0
        ax1 = ax0 + side * (1.5 + d_amt * 5.0)
        ay1 = ay0 + arm_len
        cv.capsule((ax0, ay0), (ax1, ay1), 2.2 + d_amt * 0.9, p_coat)
        if d_amt > 0.25:
            claw_l = 4.0 + 9.0 * d_amt
            cv.capsule((ax1, ay1), (ax1 + side * 2.0, ay1 + claw_l * 0.7), 1.3, p_horn)
        else:
            cv.capsule((ax1, ay1), (ax1 + side * 0.5, ay1 + 1.4), 1.4, p_skin)

    # Neck + Head + Flat Cap / Horns
    cv.capsule((cx, hy_c + head_r * 0.5), (cx, sh_y + 1.5), 2.1 + d_amt * 1.4, p_skin)
    cv.capsule((cx, hy_c - 0.6), (cx, hy_c + 1.0), head_r, p_skin)
    # Flat guard cap
    cv.capsule((cx - head_r * 0.78, hy_c - head_r * 0.65), (cx + head_r * 0.78, hy_c - head_r * 0.65), 2.2 + d_amt * 0.8, p_cap)
    if k > 0.3:
        cv.capsule((cx + 0.5, hy_c - head_r * 0.45), (cx + head_r * 1.05, hy_c - head_r * 0.35), 1.0, p_cap)
    # Curved demon horns shrinking smoothly into the cap as k -> 1!
    if d_amt > 0.08:
        hl = 14.0 * d_amt
        for side in (-1.0, 1.0):
            hx0 = cx + side * (head_r * 0.6)
            hy0 = hy_c - head_r * 0.7
            hx1 = hx0 + side * (hl * 0.78)
            hy1 = hy0 - hl * 0.45
            hx2 = hx0 + side * (hl * 0.38)
            hy2 = hy0 - hl * 1.15
            cv.capsule((hx0, hy0), (hx1, hy1), 1.8 * d_amt + 0.6, p_horn)
            cv.capsule((hx1, hy1), (hx2, hy2), 1.2 * d_amt + 0.5, p_horn)
    # Glowing eyes fading -> ordinary mustache + brass badge!
    if d_amt > 0.35:
        cv.fix(cx - 2.0, hy_c - 0.8, hx("d8e6f8"))
        cv.fix(cx + 2.0, hy_c - 0.8, hx("d8e6f8"))
    else:
        cv.fix(cx - 1.6, hy_c - 0.6, EYE_COL)
        cv.fix(cx + 1.8, hy_c - 0.6, EYE_COL)
        cv.fix(cx - 0.8, hy_c + 1.8, OR_MUST)
        cv.fix(cx + 1.0, hy_c + 1.8, OR_MUST)
        cv.fix(cx + 2.0, sh_y + 5.5, OR_BADGE)
    return cv.render()


def assemble_sheet(name: str, frames: list[Image.Image], fw: int, fh: int) -> Image.Image:
    sheet = Image.new("RGBA", (fw * len(frames), fh), (0, 0, 0, 0))
    for i, fr in enumerate(frames):
        cc = connected_components(fr)
        if cc != 1:
            raise AssertionError(f"{name} frame {i} has {cc} connected components (expected 1)!")
        sheet.paste(fr, (i * fw, 0))
    path = os.path.join(OUT, f"{name}.png")
    sheet.save(path, optimize=True)
    print(f"  {name:20s} {sheet.size[0]:3d}x{sheet.size[1]:2d} ({len(frames):2d} frames) OK [1 component/frame]")
    return sheet


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    all_sheets: list[tuple[str, Image.Image, int, int]] = []

    walk_phases = [i * (2.0 * math.pi / 6.0) for i in range(6)]

    # 1. bluem_felnott (12 frames: idle, exhale, 6 walk, 2 reach, blink, tense/guarded!)
    bluem_cfg = {"hair": BLUEM_HAIR, "top": BLUEM_COAT, "inner": BLUEM_TOP, "pant": BLUEM_JEAN, "shoe": DARK_BOOT, "hair_style": "long_copper", "flare": 1.4, "coat_len": 19.5}
    bluem_f = [
        draw_standing_adult(bluem_cfg, breath=0),
        draw_standing_adult(bluem_cfg, breath=1),
        *[draw_standing_adult(bluem_cfg, phase=p) for p in walk_phases],
        draw_standing_adult(bluem_cfg, reach=0.55),
        draw_standing_adult(bluem_cfg, reach=1.0),
        draw_standing_adult(bluem_cfg, blink=True),
        draw_standing_adult(bluem_cfg, tense=True),
    ]
    all_sheets.append(("bluem_felnott", assemble_sheet("bluem_felnott", bluem_f, 36, 64), 36, 64))

    # 2. bluem_ovis (13 frames: idle, exhale, 6 walk, blink, 4 rear climbing!)
    bovis_cfg = {"hair": KIDS_HAIR_B, "top": KIDS_RED, "pant": BLUEM_JEAN, "shoe": DARK_BOOT, "hair_style": "ponytail"}
    bovis_f = [
        draw_standing_child(bovis_cfg, breath=0),
        draw_standing_child(bovis_cfg, breath=1),
        *[draw_standing_child(bovis_cfg, phase=p) for p in walk_phases],
        draw_standing_child(bovis_cfg, blink=True),
        draw_climbing_child(0),
        draw_climbing_child(1),
        draw_climbing_child(2),
        draw_climbing_child(3),
    ]
    all_sheets.append(("bluem_ovis", assemble_sheet("bluem_ovis", bovis_f, 28, 44), 28, 44))

    # 3. terrence (5 frames: shoulder-length dreadlocks + beard + coffee mug sip + blink!)
    terr_cfg = {"hair": TERR_DREAD, "beard": TERR_BEARD, "skin": SKIN_B, "top": TERR_KNIT, "pant": TERR_JEAN, "shoe": DARK_BOOT, "hair_style": "dreads", "coat_len": 18.0}
    terr_f = [
        draw_standing_adult(terr_cfg, breath=0, mug=1),
        draw_standing_adult(terr_cfg, breath=1, mug=1),
        draw_standing_adult(terr_cfg, mug=2),
        draw_standing_adult(terr_cfg, mug=3),
        draw_standing_adult(terr_cfg, blink=True, mug=1),
    ]
    all_sheets.append(("terrence", assemble_sheet("terrence", terr_f, 36, 64), 36, 64))

    # 4. anyu (6 frames: idle, exhale, 3 walk, reach)
    anyu_cfg = {"hair": ANYU_HAIR, "top": ANYU_COAT, "pant": ANYU_PANT, "shoe": WHITE_SHOE, "hair_style": "bob", "coat_len": 18.5}
    anyu_f = [
        draw_standing_adult(anyu_cfg, breath=0),
        draw_standing_adult(anyu_cfg, breath=1),
        draw_standing_adult(anyu_cfg, phase=0.0),
        draw_standing_adult(anyu_cfg, phase=1.7),
        draw_standing_adult(anyu_cfg, phase=3.4),
        draw_standing_adult(anyu_cfg, reach=0.9),
    ]
    all_sheets.append(("anyu", assemble_sheet("anyu", anyu_f, 36, 64), 36, 64))

    # 5. or (6 frames: idle, exhale, 3 walk, halt hand)
    or_cfg = {"hair": OVO_HAIR, "cap": OR_CAP, "mustache": True, "badge": True, "top": OR_JACKET, "pant": OR_PANT, "shoe": DARK_BOOT, "hair_style": "short", "coat_len": 18.5}
    or_f = [
        draw_standing_adult(or_cfg, breath=0),
        draw_standing_adult(or_cfg, breath=1),
        draw_standing_adult(or_cfg, phase=0.0),
        draw_standing_adult(or_cfg, phase=1.7),
        draw_standing_adult(or_cfg, phase=3.4),
        draw_standing_adult(or_cfg, halt_hand=True),
    ]
    all_sheets.append(("or", assemble_sheet("or", or_f, 36, 64), 36, 64))

    # 6. ovono (3 frames: idle, exhale, blink)
    ovo_cfg = {"hair": OVO_HAIR, "top": OVO_COAT, "pant": OVO_PANT, "shoe": DARK_BOOT, "hair_style": "bun", "flare": 1.6, "coat_len": 23.0}
    ovo_f = [
        draw_standing_adult(ovo_cfg, breath=0),
        draw_standing_adult(ovo_cfg, breath=1),
        draw_standing_adult(ovo_cfg, blink=True),
    ]
    all_sheets.append(("ovono", assemble_sheet("ovono", ovo_f, 36, 64), 36, 64))

    # 7. ovisok (6 frames: 3 kids x 2 idle)
    ka = {"hair": KIDA_HAIR, "top": KIDA_TOP, "pant": BLUEM_JEAN, "shoe": DARK_BOOT, "hair_style": "short"}
    kb = {"hair": KIDB_HAIR, "top": KIDB_TOP, "pant": BLUEM_JEAN, "shoe": DARK_BOOT, "hair_style": "bob"}
    kc = {"hair": KIDC_HAIR, "top": KIDC_TOP, "pant": BLUEM_JEAN, "shoe": DARK_BOOT, "hair_style": "bob"}
    ov_f = [
        draw_standing_child(ka, breath=0), draw_standing_child(ka, breath=1),
        draw_standing_child(kb, breath=0), draw_standing_child(kb, breath=1),
        draw_standing_child(kc, breath=0), draw_standing_child(kc, breath=1),
    ]
    all_sheets.append(("ovisok", assemble_sheet("ovisok", ov_f, 28, 44), 28, 44))

    # 8. bluem_ul (3 frames: seated canteen)
    ul_f = [draw_seated_bluem_canteen(0), draw_seated_bluem_canteen(1), draw_seated_bluem_canteen(2)]
    all_sheets.append(("bluem_ul", assemble_sheet("bluem_ul", ul_f, 36, 38), 36, 38))

    # 9. kollegak (15 frames: Marci/Nora/Klara seated, Clerk standing, Zsofi seated!)
    marci_cfg = {"hair": MARCI_HAIR, "top": MARCI_HOOD, "pant": TERR_JEAN, "hair_style": "messy"}
    nora_cfg = {"hair": NORA_HAIR, "top": NORA_BLAZ, "pant": ANYU_PANT, "hair_style": "bob", "prop": "earbud"}
    klara_cfg = {"hair": KLARA_HAIR, "top": KLARA_TOP, "pant": ANYU_PANT, "hair_style": "wavy", "prop": "phone"}
    clerk_cfg = {"hair": CLERK_HAIR, "top": CLERK_VEST, "pant": OR_PANT, "shoe": DARK_BOOT, "hair_style": "bun", "coat_len": 19.0}
    zsofi_cfg = {"hair": ZSOFI_HAIR, "top": ZSOFI_CARD, "pant": ANYU_PANT, "hair_style": "bob", "prop": "phone", "cyan": True}
    koll_f = [
        draw_seated_desk(marci_cfg, 0), draw_seated_desk(marci_cfg, 1), draw_seated_desk(marci_cfg, 2),
        draw_seated_desk(nora_cfg, 0), draw_seated_desk(nora_cfg, 1), draw_seated_desk(nora_cfg, 2),
        draw_seated_desk(klara_cfg, 0), draw_seated_desk(klara_cfg, 2), draw_seated_desk(klara_cfg, 1),
        draw_standing_adult(clerk_cfg, breath=0), draw_standing_adult(clerk_cfg, breath=1), draw_standing_adult(clerk_cfg, reach=0.6),
        draw_seated_desk(zsofi_cfg, 0), draw_seated_desk(zsofi_cfg, 2), draw_seated_desk(zsofi_cfg, 1),
    ]
    all_sheets.append(("kollegak", assemble_sheet("kollegak", koll_f, 36, 64), 36, 64))

    # 10. bluem_kamasz (10 frames: idle, exhale, 6 walk/run, hop, blink)
    kamasz_f = [
        draw_standing_teen(breath=0),
        draw_standing_teen(breath=1),
        *[draw_standing_teen(phase=p) for p in walk_phases],
        draw_standing_teen(hop=True),
        draw_standing_teen(blink=True),
    ]
    all_sheets.append(("bluem_kamasz", assemble_sheet("bluem_kamasz", kamasz_f, 36, 54), 36, 54))

    # 11. or_arny (10 frames: 64x96 demon-to-human border guard morph!)
    arny_f = [draw_or_arny(i / 9.0) for i in range(10)]
    all_sheets.append(("or_arny", assemble_sheet("or_arny", arny_f, 64, 96), 64, 96))

    # Optional 3x zoomed contact sheet for visual QA
    if len(sys.argv) > 1:
        preview_path = sys.argv[1]
        os.makedirs(os.path.dirname(preview_path), exist_ok=True)
        scale = 2
        max_w = max(sh.size[0] for _, sh, _, _ in all_sheets) * scale
        total_h = sum(sh.size[1] * scale + 14 for _, sh, _, _ in all_sheets) + 12
        board = Image.new("RGBA", (max_w + 24, total_h), (18, 18, 34, 255))
        y = 12
        for _nm, sh, _fw, _fh in all_sheets:
            zoom = sh.resize((sh.size[0] * scale, sh.size[1] * scale), Image.Resampling.NEAREST)
            board.paste(zoom, (12, y), zoom)
            y += zoom.size[1] + 14
        board.save(preview_path)
        print(f"Saved sprite contact sheet: {preview_path}")


if __name__ == "__main__":
    main()
